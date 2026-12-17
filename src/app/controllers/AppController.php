<?php
declare(strict_types=1);

class AppController
{
    private static function validDate(string $value): bool
    {
        $date = DateTime::createFromFormat('!Y-m-d', $value);
        return $date !== false && $date->format('Y-m-d') === $value;
    }

    private static function journalPage(?string $erreur = null): void
    {
        $query = Flight::request()->query;
        $date = isset($query['date']) ? (string) $query['date'] : '';
        $journalier = [];
        if ($date !== '' && !self::validDate($date)) {
            $erreur = 'La date sélectionnée est invalide.';
            $date = '';
        } else {
            $journalier = Repository::journalier($date !== '' ? $date : null);
        }

        $dateDisponibilite = $date !== '' ? $date : date('Y-m-d');
        page('journal', [
            'date' => $date,
            'dateDisponibilite' => $dateDisponibilite,
            'journalier' => $journalier,
            'beneficesTracteurs' => Repository::beneficesTracteurs(),
            'beneficesJours' => Repository::beneficesJours(),
            'disponibles' => Repository::disponibles($dateDisponibilite),
            'pannes' => Repository::pannes(),
            'tracteurs' => Repository::tracteurs(),
            'erreur' => $erreur,
        ], 'Activité et disponibilité');
    }

    public static function journal(): void
    {
        self::journalPage();
    }

    public static function ajouterPanne(): void
    {
        $request = Flight::request()->data;
        $idTracteur = filter_var($request->id_tracteur ?? null, FILTER_VALIDATE_INT);
        $debut = (string) ($request->date_debut ?? '');
        $fin = (string) ($request->date_fin ?? '');

        try {
            if (!$idTracteur || !self::validDate($debut) || !self::validDate($fin)) {
                throw new DomainException('Choisissez un tracteur et des dates valides.');
            }
            if ($fin < $debut) {
                throw new DomainException('La date de fin doit être égale ou postérieure à la date de début.');
            }
            Repository::ajouterPanne((int) $idTracteur, $debut, $fin);
            Flight::redirect('/journal?ok=panne');
        } catch (Throwable $e) {
            $message = str_contains($e->getMessage(), 'périodes de panne se chevauchent')
                ? 'Cette période chevauche une panne déjà enregistrée pour ce tracteur.'
                : $e->getMessage();
            self::journalPage($message);
        }
    }
}
