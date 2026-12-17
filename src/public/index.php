<?php
declare(strict_types=1);

require __DIR__ . '/../vendor/autoload.php';
require __DIR__ . '/../app/helpers.php';
require __DIR__ . '/../app/models/Repository.php';
require __DIR__ . '/../app/controllers/AppController.php';

Flight::register('db', PDO::class, ['sqlite:' . __DIR__ . '/../database/database.sqlite'], static function (PDO $pdo): void {
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->exec('PRAGMA foreign_keys = ON');
});
Flight::set('flight.views.path', __DIR__ . '/../app/views');

Flight::route('GET /', [AppController::class, 'journal']);
Flight::route('GET /journal', [AppController::class, 'journal']);
Flight::route('POST /pannes', [AppController::class, 'ajouterPanne']);

Flight::start();
