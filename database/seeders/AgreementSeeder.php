<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Agreement;

class AgreementSeeder extends Seeder
{
    public function run(): void
    {
        $agreements = [
            ['business_id' => 1, 'agency_id' => 1, 'start_date' => '2025-01-01', 'end_date' => '2025-12-31', 'profit' => true],
            ['business_id' => 2, 'agency_id' => 2, 'start_date' => '2025-02-01', 'end_date' => '2025-11-30', 'profit' => false],
            ['business_id' => 3, 'agency_id' => 3, 'start_date' => '2025-03-01', 'end_date' => '2025-10-31', 'profit' => true],
            ['business_id' => 4, 'agency_id' => 1, 'start_date' => '2025-04-01', 'end_date' => '2025-09-30', 'profit' => false],
            ['business_id' => 5, 'agency_id' => 2, 'start_date' => '2025-05-01', 'end_date' => '2025-08-31', 'profit' => true],
        ];

        foreach ($agreements as $agreement) {
            Agreement::create($agreement);
        }
    }
}
