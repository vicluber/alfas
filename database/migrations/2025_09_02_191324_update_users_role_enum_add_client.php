<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // PostgreSQL syntax - add the new value to the enum type
        \DB::statement("ALTER TYPE user_role_enum ADD VALUE IF NOT EXISTS 'client'");
        
        // Then convert existing tourist and external_user roles to client
        \DB::table('users')
            ->whereIn('role', ['tourist', 'external_user'])
            ->update(['role' => 'client']);
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        // Convert all client users back to external_user (one-way conversion)
        \DB::table('users')
            ->where('role', 'client')
            ->update(['role' => 'external_user']);
            
        // Note: PostgreSQL doesn't allow removing enum values easily
        // so we'll leave the enum as-is in the down migration
    }
};