<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;
use App\Models\{State, City, Agency, Business, Person, User, Product, Purchase, Invoice};
use App\Services\MercadoPagoService;
use Laravel\Sanctum\Sanctum;

class MercadoPagoPurchaseTest extends TestCase
{
    use RefreshDatabase;

    public function test_purchase_creates_preference_and_returns_url(): void
    {
        $this->instance(MercadoPagoService::class, new class extends MercadoPagoService {
            public function __construct() {}
            public function createPreference($purchase, $product)
            {
                return (object) ['init_point' => 'https://example.com/pay'];
            }
        });
        $state = State::create(['name' => 'Test', 'iso31662_code' => 'TST']);
        $city = City::create(['name' => 'TestCity', 'state_id' => $state->id, 'postal_code' => 12345, 'alfa_zone' => false, 'nomenclature' => 1]);
        $agency = Agency::create([
            'name' => 'Agency',
            'street' => 'Street',
            'postal_code' => '1000',
            'city_id' => $city->id,
            'state_id' => $state->id,
            'company_email' => 'agency@example.com',
            'owner_id' => null,
        ]);
        $business = Business::create([
            'name' => 'Biz',
            'location' => 'Loc',
            'role' => 'host',
            'city_id' => $city->id,
        ]);
        $person = Person::create([
            'first_name' => 'John',
            'last_name' => 'Doe',
            'address' => 'Addr',
            'city_id' => $city->id,
            'state_id' => $state->id,
            'tax_number' => null,
        ]);
        $person->business()->associate($business);
        $person->agency()->associate($agency);
        $person->save();
        $user = User::create([
            'username' => 'tour@example.com',
            'email' => 'tour@example.com',
            'password' => bcrypt('password'),
            'role' => 'tourist',
            'email_verified_at' => now(),
            'person_id' => $person->id,
        ]);
        $user->markEmailAsVerified();
        $product = Product::create([
            'business_id' => $business->id,
            'name' => 'Prod',
            'description' => 'desc',
            'price' => 10,
            'discount' => 10,
        ]);

        Sanctum::actingAs($user);
        $response = $this->postJson('/api/tourist/purchases/mercadopago', [
            'product_id' => $product->id,
            'quantity' => 1,
            'total_price' => 10,
        ]);

        $response->assertSuccessful();
        $response->assertJsonStructure(['purchase', 'payment_url']);

        $this->assertDatabaseCount('purchases', 1);
        $this->assertDatabaseCount('invoices', 1);
        $purchase = Purchase::first();
        $invoice = Invoice::first();
        $this->assertEquals($invoice->id, $purchase->invoice_id);
    }
}
