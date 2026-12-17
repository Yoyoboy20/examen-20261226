<?php
declare(strict_types=1);

class AppController
{
    private static function validDate(string $value): bool
    {
        $date = DateTime::createFromFormat('!Y-m-d', $value);
        return $date !== false && $date->format('Y-m-d') === $value;
    }

    public static function journal(): void
    {
        $query = Flight::request()->query;
        $date = isset($query['date']) ? (string) $query['date'] : '';
        $erreur = null;
        $journalier = [];
        if ($date !== '' && !self::validDate($date)) {
            $erreur = 'La date sélectionnée est invalide.';
            $date = '';
        } else {
            $journalier = Repository::journalier($date !== '' ? $date : null);
        }

        page('journal', [
            'date' => $date,
            'journalier' => $journalier,
            'beneficesTracteurs' => Repository::beneficesTracteurs(),
            'beneficesJours' => Repository::beneficesJours(),
            'erreur' => $erreur,
        ], 'Activité journalière');
    }
}
