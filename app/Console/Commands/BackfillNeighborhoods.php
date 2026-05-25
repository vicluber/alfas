<?php

namespace App\Console\Commands;

use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;

class BackfillNeighborhoods extends Command
{
    protected $signature   = 'neighborhoods:backfill {--dry-run : Show what would be updated without making changes}';
    protected $description = 'Assign a neighborhood to every person, agency, and business that has a city but no neighborhood';

    // Cities with real neighborhoods — use any non-General one
    private const REAL_NEIGHBORHOOD_CITIES = [21415, 12452]; // CORDOBA, SANTA FE

    public function handle(): int
    {
        $dryRun = $this->option('dry-run');

        if ($dryRun) {
            $this->info('[DRY RUN] No changes will be written.');
        }

        $tables = ['people', 'agencies', 'businesses'];
        $total  = 0;

        foreach ($tables as $table) {
            $updated = $this->backfillTable($table, $dryRun);
            $this->info(sprintf('  %s: %d updated', $table, $updated));
            $total += $updated;
        }

        $this->info("Done. Total rows updated: {$total}");
        return 0;
    }

    private function backfillTable(string $table, bool $dryRun): int
    {
        $rows = DB::table($table)
            ->whereNull('neighborhood_id')
            ->whereNotNull('city_id')
            ->select('id', 'city_id')
            ->get();

        $neighborhoodCache = [];
        $count = 0;

        foreach ($rows as $row) {
            $neighborhoodId = $neighborhoodCache[$row->city_id]
                ?? ($neighborhoodCache[$row->city_id] = $this->resolveNeighborhood($row->city_id));

            if ($neighborhoodId === null) {
                $this->warn("  No neighborhood found for city_id={$row->city_id} ({$table} id={$row->id}), skipping.");
                continue;
            }

            if (!$dryRun) {
                DB::table($table)->where('id', $row->id)->update(['neighborhood_id' => $neighborhoodId]);
            } else {
                $this->line("  Would set {$table}.id={$row->id} city_id={$row->city_id} → neighborhood_id={$neighborhoodId}");
            }

            $count++;
        }

        return $count;
    }

    private function resolveNeighborhood(int $cityId): ?int
    {
        if (in_array($cityId, self::REAL_NEIGHBORHOOD_CITIES, true)) {
            return DB::table('neighborhoods')
                ->where('city_id', $cityId)
                ->where('name', '!=', 'General')
                ->value('id');
        }

        return DB::table('neighborhoods')
            ->where('city_id', $cityId)
            ->where('name', 'General')
            ->value('id');
    }
}
