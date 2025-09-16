<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Product;
use App\Models\Business;
use App\Models\File;

class ProductsSeeder extends Seeder
{
    public function run()
    {
        $businesses = Business::all(); // Get seeded businesses

        // Ensure we have enough businesses
        if ($businesses->count() < 30) {
            throw new \Exception("Not enough businesses seeded. Run BusinessesSeeder first.");
        }

        foreach ($businesses as $business) {
            for ($i = 1; $i <= 7; $i++) {
                $file = File::create([
                    'file_path' => 'logo.png',
                    'file_name' => 'logo.png',
                    'mime_type' => 'image/png',
                ]);

                Product::create([
                    'name' => "Product {$i} of {$business->name}",
                    'description' => "Sample product {$i} for {$business->name}",
                    'price' => rand(5, 30),
                    'discount' => rand(1, 5),
                    'business_id' => $business->id,
                    'file_id' => $file->id,
                    'alfa_module_id' => $business->alfa_module_id, // Inherit from business
                ]);
            }
        }
    }
}
