<?php

namespace App\Services\Revenue;

use Illuminate\Support\Facades\DB;

/**
 * Finds stakeholder person IDs by zone (derived from a neighborhood) and alfa module.
 */
class GeographicLookup
{
    public function agenciesInZone(int $neighborhoodId, ?int $alfaModuleId): array
    {
        $zoneId = DB::table('neighborhoods')->where('id', $neighborhoodId)->value('alfa_zone_id');

        if ($zoneId === null) {
            return [];
        }

        $query = DB::table('people')
            ->join('agencies', 'people.agency_id', '=', 'agencies.id')
            ->join('neighborhoods', 'agencies.neighborhood_id', '=', 'neighborhoods.id')
            ->where('neighborhoods.alfa_zone_id', $zoneId);

        if ($alfaModuleId !== null) {
            $query->where('agencies.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }

    public function businessesInZone(int $neighborhoodId, ?int $alfaModuleId): array
    {
        $zoneId = DB::table('neighborhoods')->where('id', $neighborhoodId)->value('alfa_zone_id');

        if ($zoneId === null) {
            return [];
        }

        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->join('users', 'users.person_id', '=', 'people.id')
            ->join('neighborhoods', 'businesses.neighborhood_id', '=', 'neighborhoods.id')
            ->where('users.role', 'business_user')
            ->where('neighborhoods.alfa_zone_id', $zoneId);

        if ($alfaModuleId !== null) {
            $query->where('businesses.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }

    public function hostsInZone(int $neighborhoodId, ?int $alfaModuleId): array
    {
        $zoneId = DB::table('neighborhoods')->where('id', $neighborhoodId)->value('alfa_zone_id');

        if ($zoneId === null) {
            return [];
        }

        $query = DB::table('people')
            ->join('businesses', 'people.business_id', '=', 'businesses.id')
            ->join('users', 'users.person_id', '=', 'people.id')
            ->join('neighborhoods', 'businesses.neighborhood_id', '=', 'neighborhoods.id')
            ->where('users.role', 'host_user')
            ->where('neighborhoods.alfa_zone_id', $zoneId);

        if ($alfaModuleId !== null) {
            $query->where('businesses.alfa_module_id', $alfaModuleId);
        }

        return $query->pluck('people.id')->toArray();
    }
}
