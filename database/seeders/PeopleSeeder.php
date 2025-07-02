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
            ['first_name' => 'Victor', 'last_name' => 'Willhuber', 'address' => 'Windeckstrasse 6', 'agency_id' => null, 'business_id' => null, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Alice', 'last_name' => 'Smith', 'address' => '456 Elm St', 'agency_id' => 1, 'business_id' => $businesses[1]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Bob', 'last_name' => 'Johnson', 'address' => '789 Oak St', 'agency_id' => 2, 'business_id' => $businesses[2]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Emily', 'last_name' => 'Davis', 'address' => '321 Birch St', 'agency_id' => 3, 'business_id' => $businesses[3]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Michael', 'last_name' => 'Brown', 'address' => '654 Pine St', 'agency_id' => 4, 'business_id' => $businesses[4]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Sarah', 'last_name' => 'Wilson', 'address' => '987 Cedar St', 'agency_id' => 5, 'business_id' => $businesses[5]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'David', 'last_name' => 'Martinez', 'address' => '741 Maple St', 'agency_id' => 6, 'business_id' => $businesses[6]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Emma', 'last_name' => 'Taylor', 'address' => '852 Walnut St', 'agency_id' => 7, 'business_id' => $businesses[7]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Daniel', 'last_name' => 'Anderson', 'address' => '963 Spruce St', 'agency_id' => 8, 'business_id' => $businesses[8]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Olivia', 'last_name' => 'Thomas', 'address' => '159 Chestnut St', 'agency_id' => 9, 'business_id' => $businesses[9]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Ethan', 'last_name' => 'Clark', 'address' => '753 Fir St', 'agency_id' => 10, 'business_id' => $businesses[10]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Sophia', 'last_name' => 'Rodriguez', 'address' => '852 Palm St', 'agency_id' => 3, 'business_id' => $businesses[11]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'James', 'last_name' => 'Lee', 'address' => '951 Willow St', 'agency_id' => 10, 'business_id' => $businesses[12]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Isabella', 'last_name' => 'Walker', 'address' => '357 Sycamore St', 'agency_id' => 5, 'business_id' => $businesses[13]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Benjamin', 'last_name' => 'Lopez', 'address' => '468 Redwood St', 'agency_id' => 14, 'business_id' => $businesses[14]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Mia', 'last_name' => 'Hernandez', 'address' => '279 Magnolia St', 'agency_id' => 4, 'business_id' => $businesses[15]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Alexander', 'last_name' => 'King', 'address' => '184 Aspen St', 'agency_id' => 2, 'business_id' => $businesses[16]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Charlotte', 'last_name' => 'Garcia', 'address' => '963 Poplar St', 'agency_id' => 1, 'business_id' => $businesses[17]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'William', 'last_name' => 'Scott', 'address' => '357 Beech St', 'agency_id' => 8, 'business_id' => $businesses[18]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Amelia', 'last_name' => 'Adams', 'address' => '468 Dogwood St', 'agency_id' => 7, 'business_id' => $businesses[19]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Henry', 'last_name' => 'Miller', 'address' => '279 Cypress St', 'agency_id' => 2, 'business_id' => $businesses[20]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Evelyn', 'last_name' => 'White', 'address' => '184 Olive St', 'agency_id' => 9, 'business_id' => $businesses[21]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Lucas', 'last_name' => 'Harris', 'address' => '963 Plum St', 'agency_id' => 9, 'business_id' => $businesses[22]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Harper', 'last_name' => 'Nelson', 'address' => '357 Juniper St', 'agency_id' => 7, 'business_id' => $businesses[23]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Sebastian', 'last_name' => 'Mitchell', 'address' => '468 Hickory St', 'agency_id' => 7, 'business_id' => $businesses[24]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Avery', 'last_name' => 'Perez', 'address' => '279 Elmwood St', 'agency_id' => 1, 'business_id' => $businesses[25]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Jack', 'last_name' => 'Robinson', 'address' => '184 Hawthorn St', 'agency_id' => 6, 'business_id' => $businesses[26]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Luna', 'last_name' => 'Carter', 'address' => '963 Bay St', 'agency_id' => 2, 'business_id' => $businesses[27]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Leo', 'last_name' => 'Gonzalez', 'address' => '357 Cedarwood St', 'agency_id' => 5, 'business_id' => $businesses[28]->id, 'city_id' => 1, 'state_id' => 13],
            ['first_name' => 'Scarlett', 'last_name' => 'Hall', 'address' => '468 Sequoia St', 'agency_id' => 4, 'business_id' => $businesses[29]->id, 'city_id' => 1, 'state_id' => 13],
        ];
        
        

        foreach ($people as $person) {
            Person::create($person);
        }
    }
}
