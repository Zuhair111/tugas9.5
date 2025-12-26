<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('username')->unique()->after('name');
            $table->string('bio')->nullable()->after('email');
            $table->string('profession')->nullable()->after('bio');
            $table->string('profile_image')->nullable()->after('profession');
            $table->string('cover_image')->nullable()->after('profile_image');
            $table->string('phone')->nullable()->after('cover_image');
            $table->date('birth_date')->nullable()->after('phone');
            $table->string('location')->nullable()->after('birth_date');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['username', 'bio', 'profession', 'profile_image', 'cover_image', 'phone', 'birth_date', 'location']);
        });
    }
};
