<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $categories = [
            [
                'name' => 'Restaurantes',
                'slug' => 'restaurantes',
                'description' => 'Comida y bebida, restaurantes, cafeterías',
                'color' => '#FF5733',
                'icon' => 'pi-utensils',
                'is_active' => true
            ],
            [
                'name' => 'Hospedaje',
                'slug' => 'hospedaje',
                'description' => 'Hoteles, hostales, alojamientos',
                'color' => '#33A1FF',
                'icon' => 'pi-building',
                'is_active' => true
            ],
            [
                'name' => 'Entretenimiento',
                'slug' => 'entretenimiento',
                'description' => 'Tours, actividades, espectáculos',
                'color' => '#A133FF',
                'icon' => 'pi-star',
                'is_active' => true
            ],
            [
                'name' => 'Transporte',
                'slug' => 'transporte',
                'description' => 'Taxis, buses, alquiler de vehículos',
                'color' => '#33FF57',
                'icon' => 'pi-car',
                'is_active' => true
            ],
            [
                'name' => 'Compras',
                'slug' => 'compras',
                'description' => 'Tiendas, souvenirs, artesanías',
                'color' => '#FF33A1',
                'icon' => 'pi-shopping-bag',
                'is_active' => true
            ],
            [
                'name' => 'Salud y Bienestar',
                'slug' => 'salud-bienestar',
                'description' => 'Spas, gimnasios, servicios de salud',
                'color' => '#33FFA1',
                'icon' => 'pi-heart',
                'is_active' => true
            ],
            [
                'name' => 'Educación',
                'slug' => 'educacion',
                'description' => 'Cursos, talleres, experiencias educativas',
                'color' => '#A1FF33',
                'icon' => 'pi-book',
                'is_active' => true
            ],
            [
                'name' => 'Servicios',
                'slug' => 'servicios',
                'description' => 'Servicios generales y profesionales',
                'color' => '#FF8C33',
                'icon' => 'pi-cog',
                'is_active' => true
            ]
        ];

        foreach ($categories as $categoryData) {
            Category::firstOrCreate(
                ['slug' => $categoryData['slug']],
                $categoryData
            );
        }
    }
}
