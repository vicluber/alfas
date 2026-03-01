<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\AlfaModule;
use App\Models\Category;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            'Cosmética' => [
                ['name' => 'Maquillaje',        'color' => '#e91e8c', 'icon' => 'pi pi-star'],
                ['name' => 'Cuidado de la Piel','color' => '#f06292', 'icon' => 'pi pi-heart'],
                ['name' => 'Cabello',           'color' => '#ce93d8', 'icon' => 'pi pi-sparkles'],
                ['name' => 'Perfumes',          'color' => '#ab47bc', 'icon' => 'pi pi-send'],
                ['name' => 'Uñas',              'color' => '#f48fb1', 'icon' => 'pi pi-palette'],
            ],
            'Nutrición' => [
                ['name' => 'Suplementos',        'color' => '#66bb6a', 'icon' => 'pi pi-plus-circle'],
                ['name' => 'Alimentos Naturales','color' => '#81c784', 'icon' => 'pi pi-leaf'],
                ['name' => 'Vitaminas',          'color' => '#a5d6a7', 'icon' => 'pi pi-sun'],
                ['name' => 'Proteínas',          'color' => '#4caf50', 'icon' => 'pi pi-bolt'],
                ['name' => 'Dietas y Planes',    'color' => '#388e3c', 'icon' => 'pi pi-list'],
            ],
            'Hogar' => [
                ['name' => 'Decoración', 'color' => '#ffb74d', 'icon' => 'pi pi-home'],
                ['name' => 'Limpieza',   'color' => '#ffa726', 'icon' => 'pi pi-verified'],
                ['name' => 'Cocina',     'color' => '#ff8f00', 'icon' => 'pi pi-shopping-bag'],
                ['name' => 'Jardín',     'color' => '#ef6c00', 'icon' => 'pi pi-image'],
                ['name' => 'Iluminación','color' => '#ffe082', 'icon' => 'pi pi-lightbulb'],
            ],
            'Turismo' => [
                ['name' => 'Alojamiento', 'color' => '#42a5f5', 'icon' => 'pi pi-building'],
                ['name' => 'Gastronomía', 'color' => '#1e88e5', 'icon' => 'pi pi-star'],
                ['name' => 'Excursiones', 'color' => '#1565c0', 'icon' => 'pi pi-map'],
                ['name' => 'Transporte',  'color' => '#90caf9', 'icon' => 'pi pi-car'],
                ['name' => 'Entretenimiento', 'color' => '#64b5f6', 'icon' => 'pi pi-ticket'],
            ],
        ];

        foreach ($categories as $moduleName => $items) {
            $module = AlfaModule::where('name', $moduleName)->firstOrFail();

            foreach ($items as $item) {
                Category::firstOrCreate(
                    ['name' => $item['name'], 'alfa_module_id' => $module->id],
                    array_merge($item, ['alfa_module_id' => $module->id, 'is_active' => true])
                );
            }
        }
    }
}
