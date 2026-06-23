<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Re-introduces the geographic scope for revenue distribution rules.
     *
     * The column was dropped on 2026-05-25 when distribution went zone-only. It comes
     * back with a deliberately reduced set of values: only 'city' and 'zone'.
     *   - 'zone': the relevant neighborhood is mapped to its alfa_zone and the share is
     *             split among everyone (business/agency/host) in that zone.
     *   - 'city': the share is split among everyone located in the relevant city,
     *             regardless of neighborhood/zone (covers city-wide plans).
     *
     * Existing geographic rules (those that carry a location_context) are backfilled to
     * 'city' — the chosen scope for the current rule set, so destination shares are split
     * among everyone in the relevant city regardless of neighborhood (covers city-wide plans).
     */
    public function up(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            $table->string('geographic_scope')->nullable()->after('location_context'); // 'city' | 'zone'
        });

        DB::table('revenue_distribution_rules')
            ->whereNotNull('location_context')
            ->update(['geographic_scope' => 'city']);
    }

    public function down(): void
    {
        Schema::table('revenue_distribution_rules', function (Blueprint $table) {
            $table->dropColumn('geographic_scope');
        });
    }
};
