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
        // First, modify the enum to include 'client'
        \DB::statement("ALTER TABLE users MODIFY COLUMN role ENUM('admin', 'tourist', 'agency_user', 'host_user', 'business_user', 'external_user', 'client')");
        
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
            
        // Remove 'client' from enum
        \DB::statement("ALTER TABLE users MODIFY COLUMN role ENUM('admin', 'tourist', 'agency_user', 'host_user', 'business_user', 'external_user')");
    }
};