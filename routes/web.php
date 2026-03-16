<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes
|--------------------------------------------------------------------------
|
| Here is where you can register web routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "web" middleware group. Make something great!
|
*/

Route::get('/password/reset/{token}', function ($token) {
    return redirect('/reset-password?token=' . $token . '&email=' . request('email'));
})->name('password.reset');

Route::get('/privacy-policy', function () {
    return view('privacy-policy');
});

Route::get('/{any}', function () {
    return view('app'); // or the blade file where Vue is mounted
})->where('any', '.*');
Route::get('/env', function () {
    return env('APP_ENV');
});
