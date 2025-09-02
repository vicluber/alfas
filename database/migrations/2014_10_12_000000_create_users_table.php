<?php
use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    public function up()
    {
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('username');
            $table->unsignedBigInteger('person_id')->unique();
            $table->string('email')->unique();
            $table->string('password');
            $table->boolean('is_new')->default(false);
            $table->timestamp('email_verified_at')->nullable();
            $table->enum('role', ['admin', 'tourist', 'agency_user', 'host_user', 'business_user', 'external_user', 'client']);
            $table->rememberToken();
            $table->timestamps();

            $table->foreign('person_id')->references('id')->on('people')->onDelete('cascade');
        });
    }

    public function down()
    {
        Schema::dropIfExists('users');
    }
};
