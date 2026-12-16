# Coopérative agricole — activité journalière

Application PHP Flight + SQLite limitée à la première demande du sujet : afficher,
par jour, le tracteur, le chauffeur, les hectares travaillés, la recette et le gasoil.
La liste peut être filtrée par date.

## Installation et lancement

Prérequis : PHP 8.0 ou supérieur avec `pdo_sqlite`, et Composer.

Depuis le dossier `src/` :

```bash
composer install
php database/init.php
php -S localhost:8000 -t public public/index.php
```

Ouvrir ensuite [http://localhost:8000](http://localhost:8000).
Le script d'initialisation refuse d'écraser une base existante.

## Fichiers SQL

Les scripts `schema.sql`, `donnees_test.sql` et `requetes.sql` sont conservés sans
modification dans `database/`. `database/init.php` utilise le schéma et les données
de test pour créer la base SQLite.
