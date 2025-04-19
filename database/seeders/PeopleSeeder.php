<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\Person;
use App\Models\Business;

class PeopleSeeder extends Seeder
{
    public function run()
    {
        $businesses = Business::all();
        if ($businesses->count() < 30) {
            throw new \Exception("Not enough businesses seeded. Run BusinessesSeeder first.");
        }

        $people = [
            ['first_name' => 'John', 'last_name' => 'Doe', 'address' => '123 Main St', 'tax_number' => 'TAX001', 'agency_id' => 1, 'business_id' => $businesses[0]->id],
            ['first_name' => 'Alice', 'last_name' => 'Smith', 'address' => '456 Elm St', 'tax_number' => 'TAX002', 'agency_id' => 1, 'business_id' => $businesses[1]->id],
            ['first_name' => 'Bob', 'last_name' => 'Johnson', 'address' => '789 Oak St', 'tax_number' => 'TAX003', 'agency_id' => 2, 'business_id' => $businesses[2]->id],
            ['first_name' => 'Emily', 'last_name' => 'Davis', 'address' => '321 Birch St', 'tax_number' => 'TAX004', 'agency_id' => 3, 'business_id' => $businesses[3]->id],
            ['first_name' => 'Michael', 'last_name' => 'Brown', 'address' => '654 Pine St', 'tax_number' => 'TAX005', 'agency_id' => 4, 'business_id' => $businesses[4]->id],
            ['first_name' => 'Sarah', 'last_name' => 'Wilson', 'address' => '987 Cedar St', 'tax_number' => 'TAX006', 'agency_id' => 5, 'business_id' => $businesses[5]->id],
            ['first_name' => 'David', 'last_name' => 'Martinez', 'address' => '741 Maple St', 'tax_number' => 'TAX007', 'agency_id' => 6, 'business_id' => $businesses[6]->id],
            ['first_name' => 'Emma', 'last_name' => 'Taylor', 'address' => '852 Walnut St', 'tax_number' => 'TAX008', 'agency_id' => 7, 'business_id' => $businesses[7]->id],
            ['first_name' => 'Daniel', 'last_name' => 'Anderson', 'address' => '963 Spruce St', 'tax_number' => 'TAX009', 'agency_id' => 8, 'business_id' => $businesses[8]->id],
            ['first_name' => 'Olivia', 'last_name' => 'Thomas', 'address' => '159 Chestnut St', 'tax_number' => 'TAX010', 'agency_id' => 9, 'business_id' => $businesses[9]->id],
            ['first_name' => 'Ethan', 'last_name' => 'Clark', 'address' => '753 Fir St', 'tax_number' => 'TAX011', 'agency_id' => 10, 'business_id' => $businesses[10]->id],
            ['first_name' => 'Sophia', 'last_name' => 'Rodriguez', 'address' => '852 Palm St', 'tax_number' => 'TAX012', 'agency_id' => 3, 'business_id' => $businesses[11]->id],
            ['first_name' => 'James', 'last_name' => 'Lee', 'address' => '951 Willow St', 'tax_number' => 'TAX013', 'agency_id' => 10, 'business_id' => $businesses[12]->id],
            ['first_name' => 'Isabella', 'last_name' => 'Walker', 'address' => '357 Sycamore St', 'tax_number' => 'TAX014', 'agency_id' => 5, 'business_id' => $businesses[13]->id],
            ['first_name' => 'Benjamin', 'last_name' => 'Lopez', 'address' => '468 Redwood St', 'tax_number' => 'TAX015', 'agency_id' => 14, 'business_id' => $businesses[14]->id],
            ['first_name' => 'Mia', 'last_name' => 'Hernandez', 'address' => '279 Magnolia St', 'tax_number' => 'TAX016', 'agency_id' => 4, 'business_id' => $businesses[15]->id],
            ['first_name' => 'Alexander', 'last_name' => 'King', 'address' => '184 Aspen St', 'tax_number' => 'TAX017', 'agency_id' => 2, 'business_id' => $businesses[16]->id],
            ['first_name' => 'Charlotte', 'last_name' => 'Garcia', 'address' => '963 Poplar St', 'tax_number' => 'TAX018', 'agency_id' => 1, 'business_id' => $businesses[17]->id],
            ['first_name' => 'William', 'last_name' => 'Scott', 'address' => '357 Beech St', 'tax_number' => 'TAX019', 'agency_id' => 8, 'business_id' => $businesses[18]->id],
            ['first_name' => 'Amelia', 'last_name' => 'Adams', 'address' => '468 Dogwood St', 'tax_number' => 'TAX020', 'agency_id' => 7, 'business_id' => $businesses[19]->id],
            ['first_name' => 'Henry', 'last_name' => 'Miller', 'address' => '279 Cypress St', 'tax_number' => 'TAX021', 'agency_id' => 2, 'business_id' => $businesses[20]->id],
            ['first_name' => 'Evelyn', 'last_name' => 'White', 'address' => '184 Olive St', 'tax_number' => 'TAX022', 'agency_id' => 9, 'business_id' => $businesses[21]->id],
            ['first_name' => 'Lucas', 'last_name' => 'Harris', 'address' => '963 Plum St', 'tax_number' => 'TAX023', 'agency_id' => 9, 'business_id' => $businesses[22]->id],
            ['first_name' => 'Harper', 'last_name' => 'Nelson', 'address' => '357 Juniper St', 'tax_number' => 'TAX024', 'agency_id' => 7, 'business_id' => $businesses[23]->id],
            ['first_name' => 'Sebastian', 'last_name' => 'Mitchell', 'address' => '468 Hickory St', 'tax_number' => 'TAX025', 'agency_id' => 7, 'business_id' => $businesses[24]->id],
            ['first_name' => 'Avery', 'last_name' => 'Perez', 'address' => '279 Elmwood St', 'tax_number' => 'TAX026', 'agency_id' => 1, 'business_id' => $businesses[25]->id],
            ['first_name' => 'Jack', 'last_name' => 'Robinson', 'address' => '184 Hawthorn St', 'tax_number' => 'TAX027', 'agency_id' => 6, 'business_id' => $businesses[26]->id],
            ['first_name' => 'Luna', 'last_name' => 'Carter', 'address' => '963 Bay St', 'tax_number' => 'TAX028', 'agency_id' => 2, 'business_id' => $businesses[27]->id],
            ['first_name' => 'Leo', 'last_name' => 'Gonzalez', 'address' => '357 Cedarwood St', 'tax_number' => 'TAX029', 'agency_id' => 5, 'business_id' => $businesses[28]->id],
            ['first_name' => 'Scarlett', 'last_name' => 'Hall', 'address' => '468 Sequoia St', 'tax_number' => 'TAX030', 'agency_id' => 4, 'business_id' => $businesses[29]->id],
        ];
        
        

        foreach ($people as $person) {
            Person::create($person);
        }
    }
}
