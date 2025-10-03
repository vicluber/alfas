<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Invoice;

class InvoiceSeeder extends Seeder
{
    public function run(): void
    {
        // Keep invoices table clean - no seeded data
        $this->command->info('InvoiceSeeder: Keeping invoices table clean (no seeded data)');
    }
}
