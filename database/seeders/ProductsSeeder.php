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

        $products = [
            ['name' => 'Espresso', 'description' => 'Strong Italian coffee', 'price' => 2.50, 'discount_price' => 2.00, 'business_id' => $businesses[0]->id],
            ['name' => 'Lasagna', 'description' => 'Traditional lasagna with beef', 'price' => 12.00, 'discount_price' => 10.00, 'business_id' => $businesses[1]->id],
            ['name' => 'Pizza Margherita', 'description' => 'Classic Italian pizza', 'price' => 8.50, 'discount_price' => 7.50, 'business_id' => $businesses[2]->id],
            ['name' => 'Wine Bottle', 'description' => 'Premium red wine', 'price' => 30.00, 'discount_price' => 25.00, 'business_id' => $businesses[3]->id],
            ['name' => 'Tiramisu', 'description' => 'Delicious Italian dessert', 'price' => 6.50, 'discount_price' => 5.50, 'business_id' => $businesses[4]->id],
            ['name' => 'Carbonara', 'description' => 'Traditional pasta with egg & pancetta', 'price' => 10.00, 'discount_price' => 9.00, 'business_id' => $businesses[5]->id],
            ['name' => 'Bruschetta', 'description' => 'Grilled bread with tomatoes & basil', 'price' => 4.00, 'discount_price' => 3.50, 'business_id' => $businesses[6]->id],
            ['name' => 'Risotto', 'description' => 'Creamy rice dish with mushrooms', 'price' => 14.00, 'discount_price' => 12.00, 'business_id' => $businesses[7]->id],
            ['name' => 'Panna Cotta', 'description' => 'Vanilla dessert with berry sauce', 'price' => 5.50, 'discount_price' => 4.50, 'business_id' => $businesses[8]->id],
            ['name' => 'Gelato', 'description' => 'Authentic Italian ice cream', 'price' => 3.50, 'discount_price' => 3.00, 'business_id' => $businesses[9]->id],
            ['name' => 'Cappuccino', 'description' => 'Classic Italian coffee with milk foam', 'price' => 3.00, 'discount_price' => 2.50, 'business_id' => $businesses[10]->id],
            ['name' => 'Prosciutto e Melone', 'description' => 'Parma ham with sweet melon', 'price' => 7.50, 'discount_price' => 6.50, 'business_id' => $businesses[11]->id],
            ['name' => 'Focaccia', 'description' => 'Soft Italian bread with rosemary', 'price' => 5.00, 'discount_price' => 4.50, 'business_id' => $businesses[12]->id],
            ['name' => 'Arancini', 'description' => 'Fried rice balls with meat & cheese', 'price' => 6.00, 'discount_price' => 5.50, 'business_id' => $businesses[13]->id],
            ['name' => 'Spaghetti Bolognese', 'description' => 'Pasta with rich meat sauce', 'price' => 11.00, 'discount_price' => 9.50, 'business_id' => $businesses[14]->id],
            ['name' => 'Grappa', 'description' => 'Traditional Italian grape brandy', 'price' => 8.00, 'discount_price' => 7.00, 'business_id' => $businesses[15]->id],
            ['name' => 'Olive Oil', 'description' => 'Extra virgin olive oil from Tuscany', 'price' => 20.00, 'discount_price' => 18.00, 'business_id' => $businesses[16]->id],
            ['name' => 'Limoncello', 'description' => 'Sweet lemon liquor from Sorrento', 'price' => 10.00, 'discount_price' => 9.00, 'business_id' => $businesses[17]->id],
            ['name' => 'Mozzarella di Bufala', 'description' => 'Fresh buffalo mozzarella cheese', 'price' => 7.00, 'discount_price' => 6.00, 'business_id' => $businesses[18]->id],
            ['name' => 'Chianti Wine', 'description' => 'Famous red wine from Tuscany', 'price' => 25.00, 'discount_price' => 22.00, 'business_id' => $businesses[19]->id],
            ['name' => 'Parmigiano Reggiano', 'description' => 'Aged Italian parmesan cheese', 'price' => 15.00, 'discount_price' => 13.00, 'business_id' => $businesses[20]->id],
            ['name' => 'Panettone', 'description' => 'Traditional Italian Christmas bread', 'price' => 12.00, 'discount_price' => 10.00, 'business_id' => $businesses[21]->id],
            ['name' => 'Balsamic Vinegar', 'description' => 'Aged balsamic from Modena', 'price' => 18.00, 'discount_price' => 16.00, 'business_id' => $businesses[22]->id],
            ['name' => 'Cannoli', 'description' => 'Sicilian pastry with ricotta cream', 'price' => 6.00, 'discount_price' => 5.50, 'business_id' => $businesses[23]->id],
            ['name' => 'Truffle Oil', 'description' => 'Premium oil infused with truffles', 'price' => 22.00, 'discount_price' => 20.00, 'business_id' => $businesses[24]->id],
            ['name' => 'Saltimbocca', 'description' => 'Veal wrapped in prosciutto & sage', 'price' => 14.00, 'discount_price' => 12.50, 'business_id' => $businesses[25]->id],
            ['name' => 'Burrata', 'description' => 'Creamy mozzarella-style cheese', 'price' => 8.00, 'discount_price' => 7.00, 'business_id' => $businesses[26]->id],
            ['name' => 'Pecorino Romano', 'description' => 'Sheep’s milk cheese from Rome', 'price' => 10.00, 'discount_price' => 9.00, 'business_id' => $businesses[27]->id],
            ['name' => 'Minestrone Soup', 'description' => 'Hearty vegetable & bean soup', 'price' => 9.00, 'discount_price' => 8.00, 'business_id' => $businesses[28]->id],
            ['name' => 'Pesto Sauce', 'description' => 'Fresh basil pesto from Genoa', 'price' => 6.50, 'discount_price' => 5.50, 'business_id' => $businesses[29]->id],
        ];

        foreach ($products as $product) {
            $file = File::create([
                'file_path' => 'logo.png',
                'file_name' => 'logo.png',
                'mime_type' => 'image/png',
            ]);

            $product['file_id'] = $file->id;
            Product::create($product);
        }
    }
}
