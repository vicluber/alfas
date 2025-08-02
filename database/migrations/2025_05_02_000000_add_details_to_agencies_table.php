<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up(): void
    {
        Schema::table('agencies', function (Blueprint $table) {
            $table->string('address')->after('name');
            $table->string('postal_code')->after('address');
            $table->unsignedBigInteger('city_id')->nullable()->after('postal_code');
            $table->unsignedTinyInteger('state_id')->nullable()->after('city_id');
            $table->string('company_email');
            $table->unsignedBigInteger('owner_id')->nullable();

            $table->foreign('city_id')->references('id')->on('cities')->onDelete('set null');
            $table->foreign('state_id')->references('id')->on('states')->onDelete('set null');
            $table->foreign('owner_id')->references('id')->on('people')->onDelete('cascade');
        });
    }

    public function down(): void
    {
        Schema::table('agencies', function (Blueprint $table) {
            $table->dropForeign(['city_id']);
            $table->dropForeign(['state_id']);
            $table->dropForeign(['owner_id']);
            $table->dropColumn(['address', 'postal_code', 'city_id', 'state_id', 'company_email', 'owner_id']);
        });
    }
};
