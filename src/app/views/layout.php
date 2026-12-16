<!doctype html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <title><?= h($title) ?> - Coopérative agricole</title>
    <style>
        table, th, td {
            border: 1px solid black;
            border-collapse: collapse;
        }

        th, td {
            padding: 4px;
        }
    </style>
</head>
<body>
    <h1><?= h($title) ?></h1>
    <?= $content ?>
</body>
</html>
