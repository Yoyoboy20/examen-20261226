<?php
declare(strict_types=1);

$database = __DIR__ . '/database.sqlite';
if (file_exists($database)) {
    fwrite(STDERR, "La base existe déjà : $database\nSupprimez-la manuellement si vous souhaitez la recréer.\n");
    exit(1);
}

try {
    $pdo = new PDO('sqlite:' . $database);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $pdo->exec('PRAGMA foreign_keys = ON');
    $pdo->beginTransaction();
    $pdo->exec(file_get_contents(__DIR__ . '/schema.sql'));
    $pdo->exec(file_get_contents(__DIR__ . '/donnees_test.sql'));
    $pdo->commit();
    echo "Base créée : $database\n";
} catch (Throwable $e) {
    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }
    if (file_exists($database)) {
        unlink($database);
    }
    fwrite(STDERR, "Échec de création de la base : {$e->getMessage()}\n");
    exit(1);
}
