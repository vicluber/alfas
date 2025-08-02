<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;
use App\Models\{State, City, Agency, Business, Person, User, Product, Purchase, Invoice, MercadoPagoInvoice};
use App\Services\MercadoPagoService;
use Laravel\Sanctum\Sanctum;

class MercadoPagoPurchaseTest extends TestCase
{
    use RefreshDatabase;

    public function test_purchase_flow_creates_records_after_callback(): void
    {
        $fakeService = new class extends MercadoPagoService {
            public array $paymentData = [];
            public function __construct() {}
            public function createPreference(array $data, $product)
            {
                $this->paymentData = $data;
                return (object) ['init_point' => 'https://example.com/pay'];
            }
            public function getPayment($id)
            {
                return (object) [
                    'id' => 456,
                    'status' => 'approved',
                    'status_detail' => 'accredited',
                    'payment_type_id' => 'credit_card',
                    'payment_method_id' => 'visa',
                    'order' => (object) ['id' => 'pref_123'],
                    'external_reference' => json_encode($this->paymentData),
                ];
            }
        };
        $this->instance(MercadoPagoService::class, $fakeService);
        $state = State::create(['name' => 'Test', 'iso31662_code' => 'TST']);
        $city = City::create(['name' => 'TestCity', 'state_id' => $state->id, 'postal_code' => 12345, 'alfa_zone' => false, 'nomenclature' => 1]);
        $agency = Agency::create([
            'name' => 'Agency',
            'address' => 'Street',
            'postal_code' => '1000',
            'city_id' => $city->id,
            'state_id' => $state->id,
            'company_email' => 'agency@example.com',
            'owner_id' => null,
        ]);
        $business = Business::create([
            'name' => 'Biz',
            'address' => 'Loc',
            'postal_code' => '1000',
            'city_id' => $city->id,
            'state_id' => $state->id,
            'role' => 'host',
        ]);
        $person = Person::create([
            'first_name' => 'John',
            'last_name' => 'Doe',
            'address' => 'Addr',
            'postal_code' => '1000',
            'city_id' => $city->id,
            'state_id' => $state->id,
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
        $response->assertJsonStructure(['payment_url']);

        $this->assertDatabaseCount('purchases', 0);

        $callback = $this->getJson('/api/mercadopago/callback?payment_id=123');
        $callback->assertSuccessful();

        $this->assertDatabaseCount('purchases', 1);
        $this->assertDatabaseCount('invoices', 1);
        $this->assertDatabaseCount('mercado_pago_invoices', 1);
        $purchase = Purchase::first();
        $invoice = Invoice::first();
        $mpInvoice = MercadoPagoInvoice::first();
        $this->assertEquals($invoice->id, $purchase->invoice_id);
        $this->assertEquals($invoice->id, $mpInvoice->invoice_id);
    }
}
