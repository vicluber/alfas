<?php

namespace Tests\Unit;

use Tests\TestCase;
use App\Models\Invoice;
use App\Models\RevenueDistributionRule;
use App\Services\RevenueDistributionService;
use Illuminate\Foundation\Testing\RefreshDatabase;

class RevenueDistributionGeographicTest extends TestCase
{
    use RefreshDatabase;

    protected $revenueService;

    protected function setUp(): void
    {
        parent::setUp();
        $this->revenueService = new RevenueDistributionService();
    }

    /** @test */
    public function it_applies_geographic_rules_for_direct_plan_purchases()
    {
        // Create geographic distribution rules for plan purchases
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'agent',
            'location_context' => 'client_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 30.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 40.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 30.00,
            'is_global_default' => true,
        ]);

        // Test that rules are retrieved correctly
        $rules = RevenueDistributionRule::getGeographicRulesFor('plan_purchase');
        
        $this->assertCount(3, $rules);
        $this->assertEquals(100, $rules->sum('percentage'));
        
        // Check individual rules
        $agentRule = $rules->where('receiver_role', 'agent')->first();
        $this->assertEquals('client_location', $agentRule->location_context);
        $this->assertEquals(30.00, $agentRule->percentage);
        
        $businessRule = $rules->where('receiver_role', 'business')->first();
        $this->assertEquals('plan_location', $businessRule->location_context);
        $this->assertEquals(40.00, $businessRule->percentage);
        
        $platformRule = $rules->where('receiver_role', 'platform')->first();
        $this->assertNull($platformRule->location_context);
        $this->assertEquals(30.00, $platformRule->percentage);
    }

    /** @test */
    public function it_includes_marketplace_agency_revenue_rules()
    {
        // Create marketplace rules with agency revenue
        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'reseller',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 55.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'business',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 20.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'marketplace_agent',
            'location_context' => 'client_location',
            'geographic_scope' => 'city',
            'requires_geographic_match' => true,
            'percentage' => 15.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'marketplace_sale',
            'alfa_module_id' => null,
            'receiver_role' => 'platform',
            'location_context' => null,
            'geographic_scope' => null,
            'requires_geographic_match' => false,
            'percentage' => 10.00,
            'is_global_default' => true,
        ]);

        $rules = RevenueDistributionRule::getRulesFor('marketplace_sale');
        
        $this->assertCount(4, $rules);
        $this->assertEquals(100, $rules->sum('percentage'));
        
        // Check that marketplace_agent rule exists
        $agentRule = $rules->where('receiver_role', 'marketplace_agent')->first();
        $this->assertNotNull($agentRule);
        $this->assertEquals('client_location', $agentRule->location_context);
        $this->assertEquals(15.00, $agentRule->percentage);
    }

    /** @test */
    public function it_validates_geographic_rule_percentages()
    {
        // Create rules that don't sum to 100%
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1,
            'receiver_role' => 'agent',
            'location_context' => 'client_location',
            'percentage' => 50.00,
            'is_global_default' => false,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => 1,
            'receiver_role' => 'platform',
            'location_context' => null,
            'percentage' => 30.00,
            'is_global_default' => false,
        ]);

        $rules = RevenueDistributionRule::getRulesFor('plan_purchase', 1);
        $this->assertEquals(80, $rules->sum('percentage')); // Should not equal 100
        
        $isValid = RevenueDistributionRule::validatePercentageSum('plan_purchase', 1);
        $this->assertFalse($isValid);
    }

    /** @test */
    public function it_retrieves_rules_with_location_context()
    {
        // Create rules with different location contexts
        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'agent',
            'location_context' => 'client_location',
            'percentage' => 30.00,
            'is_global_default' => true,
        ]);

        RevenueDistributionRule::create([
            'invoice_type' => 'plan_purchase',
            'alfa_module_id' => null,
            'receiver_role' => 'business',
            'location_context' => 'plan_location',
            'percentage' => 40.00,
            'is_global_default' => true,
        ]);

        // Test retrieval by location context
        $clientRules = RevenueDistributionRule::getRulesFor('plan_purchase', null, 'client_location');
        $planRules = RevenueDistributionRule::getRulesFor('plan_purchase', null, 'plan_location');

        $this->assertCount(1, $clientRules);
        $this->assertCount(1, $planRules);
        
        $this->assertEquals('agent', $clientRules->first()->receiver_role);
        $this->assertEquals('business', $planRules->first()->receiver_role);
    }
}