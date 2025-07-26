<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Invoice;

class InvoiceSeeder extends Seeder
{
    public function run(): void
    {
        $invoices = [
            ['total_price' => 150.00, 'invoice_id' => 'INV-001'],
            ['total_price' => 230.50, 'invoice_id' => 'INV-002'],
            ['total_price' => 99.99, 'invoice_id' => 'INV-003'],
            ['total_price' => 320.00, 'invoice_id' => 'INV-004'],
            ['total_price' => 180.25, 'invoice_id' => 'INV-005'],
            ['total_price' => 210.00, 'invoice_id' => 'INV-006'],
            ['total_price' => 175.75, 'invoice_id' => 'INV-007'],
            ['total_price' => 199.99, 'invoice_id' => 'INV-008'],
        ];

        foreach ($invoices as $invoice) {
            Invoice::create($invoice);
        }
    }
}
