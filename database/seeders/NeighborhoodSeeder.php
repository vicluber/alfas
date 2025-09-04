<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\Neighborhood;

class NeighborhoodSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        // Buenos Aires neighborhoods with city_id 2755
        $neighborhoods = [
            ['name' => 'Agronomía', 'district' => '15', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Almagro', 'district' => '5', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Balvanera', 'district' => '3', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Barracas', 'district' => '4', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Belgrano', 'district' => '13', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Boedo', 'district' => '5', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Caballito', 'district' => '6', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Chacarita', 'district' => '15', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Coghlan', 'district' => '12', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Colegiales', 'district' => '13', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Constitución', 'district' => '1', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Flores', 'district' => '7', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Floresta', 'district' => '10', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'La Boca', 'district' => '4', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'La Paternal', 'district' => '15', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Liniers', 'district' => '9', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Mataderos', 'district' => null, 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Monte Castro', 'district' => '10', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Montserrat', 'district' => '1', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Nueva Pompeya', 'district' => '4', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Nuñez', 'district' => '13', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Palermo', 'district' => '14', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Parque Avellaneda', 'district' => '9', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Parque Chacabuco', 'district' => '7', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Parque Chas', 'district' => '15', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Parque Patricios', 'district' => '4', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Puerto Madero', 'district' => '1', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Recoleta', 'district' => '2', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Retiro', 'district' => '1', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Saavedra', 'district' => '12', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'San Cristóbal', 'district' => '3', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'San Nicolás', 'district' => '1', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'San Telmo', 'district' => '1', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Versalles', 'district' => '10', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Crespo', 'district' => '15', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Devoto', 'district' => '11', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa General Mitre', 'district' => '11', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Lugano', 'district' => '8', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Luro', 'district' => '10', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Ortúzar', 'district' => '15', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Pueyrredón', 'district' => '12', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Real', 'district' => '10', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Riachuelo', 'district' => '8', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Santa Rita', 'district' => '11', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Soldati', 'district' => '8', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa Urquiza', 'district' => '12', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Villa del Parque', 'district' => '11', 'postal_code' => null, 'city_id' => 2755],
            ['name' => 'Vélez Sarsfield', 'district' => '10', 'postal_code' => null, 'city_id' => 2755],
        ];

        foreach ($neighborhoods as $neighborhood) {
            Neighborhood::create($neighborhood);
        }
    }
}