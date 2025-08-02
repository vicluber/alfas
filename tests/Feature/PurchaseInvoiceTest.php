<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;
use App\Models\{State, City, Agency, Business, Person, User, Product, Purchase, Invoice};
use Laravel\Sanctum\Sanctum;

class PurchaseInvoiceTest extends TestCase
{
    use RefreshDatabase;

    public function test_purchase_creates_invoice_and_links_it(): void
    {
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
        $response = $this
            ->postJson('/api/tourist/purchases', [
                'product_id' => $product->id,
                'quantity' => 1,
                'total_price' => 10,
            ]);

        $response->assertSuccessful();

        $this->assertDatabaseCount('purchases', 1);
        $this->assertDatabaseCount('invoices', 1);
        $purchase = Purchase::first();
        $invoice = Invoice::first();
        $this->assertEquals($invoice->id, $purchase->invoice_id);
    }
}
