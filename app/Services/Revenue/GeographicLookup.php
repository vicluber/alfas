<?php

namespace App\Services\Revenue;

use Illuminate\Support\Facades\DB;

/**
 * Finds stakeholder person IDs by geographic location and alfa module.
 */
class GeographicLookup
{
    public function agenciesInCity(int $cityId, ?int $alfaModuleId): array
    {
        $query = DB::table('people')
            ->join('agencies', 'people.agency_id', '=', 'agencies.id')
            ->where('agencies.city_id', $cityId);

        if ($alfaModuleId !== null) {
            $query->where('agencies.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }

    public function businessesInCity(int $cityId, ?int $alfaModuleId): array
    {
        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->join('users', 'users.person_id', '=', 'people.id')
            ->where('users.role', 'business_user')
            ->where('businesses.city_id', $cityId);

        if ($alfaModuleId !== null) {
            $query->where('businesses.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }

    public function hostsInCity(int $cityId, ?int $alfaModuleId): array
    {
        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->join('users', 'users.person_id', '=', 'people.id')
            ->where('users.role', 'host_user')
            ->where('businesses.city_id', $cityId);

        if ($alfaModuleId !== null) {
            $query->where('businesses.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }
}
