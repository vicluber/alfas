<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Invoice;

class InvoiceSeeder extends Seeder
{
    public function run(): void
    {
        $invoices = [
            ['agency_id' => 1, 'person_id' => 1, 'total_price' => 150.00, 'invoice_id' => 'INV-001'],
            ['agency_id' => 2, 'person_id' => 2, 'total_price' => 230.50, 'invoice_id' => 'INV-002'],
            ['agency_id' => 1, 'person_id' => 3, 'total_price' => 99.99, 'invoice_id' => 'INV-003'],
            ['agency_id' => 3, 'person_id' => 4, 'total_price' => 320.00, 'invoice_id' => 'INV-004'],
            ['agency_id' => 2, 'person_id' => 5, 'total_price' => 180.25, 'invoice_id' => 'INV-005'],
        ];

        foreach ($invoices as $invoice) {
            Invoice::create($invoice);
        }
    }
}
