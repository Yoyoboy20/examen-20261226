<?php
declare(strict_types=1);

class Repository
{
    public static function journalier(?string $date = null): array
    {
        $sql = 'SELECT a.date_jour, t.immatriculation, c.nom AS chauffeur,
                       COALESCE(SUM(p.surface_ha), 0) AS hectares_travailles,
                       COALESCE(SUM(i.recette), 0) AS montant_recette,
                       COALESCE(SUM(i.gasoil), 0) AS montant_gasoil,
                       COALESCE(SUM(i.recette - i.gasoil), 0) AS benefice
                FROM affectation AS a
                JOIN tracteur AS t ON t.id = a.id_tracteur
                JOIN chauffeur AS c ON c.id = a.id_chauffeur
                LEFT JOIN intervention AS i ON i.id_affectation = a.id
                LEFT JOIN parcelle AS p ON p.id = i.id_parcelle';
        $parameters = [];
        if ($date !== null) {
            $sql .= ' WHERE a.date_jour = ?';
            $parameters[] = $date;
        }
        $sql .= ' GROUP BY a.id, a.date_jour, t.immatriculation, c.nom
                  ORDER BY a.date_jour, t.immatriculation';

        $statement = Flight::db()->prepare($sql);
        $statement->execute($parameters);
        return $statement->fetchAll(PDO::FETCH_ASSOC);
    }

    public static function beneficesTracteurs(): array
    {
        $statement = Flight::db()->prepare(
            'SELECT t.immatriculation,
                    COALESCE(SUM(i.recette - i.gasoil), 0) AS benefice
             FROM tracteur AS t
             LEFT JOIN affectation AS a ON a.id_tracteur = t.id
             LEFT JOIN intervention AS i ON i.id_affectation = a.id
             GROUP BY t.id, t.immatriculation
             ORDER BY t.immatriculation'
        );
        $statement->execute();
        return $statement->fetchAll(PDO::FETCH_ASSOC);
    }

    public static function beneficesJours(): array
    {
        $statement = Flight::db()->prepare(
            'SELECT a.date_jour,
                    COALESCE(SUM(i.recette - i.gasoil), 0) AS benefice
             FROM affectation AS a
             LEFT JOIN intervention AS i ON i.id_affectation = a.id
             GROUP BY a.date_jour
             ORDER BY a.date_jour'
        );
        $statement->execute();
        return $statement->fetchAll(PDO::FETCH_ASSOC);
    }

    public static function tracteurs(): array
    {
        $statement = Flight::db()->prepare('SELECT * FROM tracteur ORDER BY immatriculation');
        $statement->execute();
        return $statement->fetchAll(PDO::FETCH_ASSOC);
    }

    public static function disponibles(string $date): array
    {
        $statement = Flight::db()->prepare(
            'SELECT t.id, t.immatriculation, t.recette_minimum
             FROM tracteur AS t
             WHERE NOT EXISTS (
                 SELECT 1 FROM panne AS p
                 WHERE p.id_tracteur = t.id
                   AND ? BETWEEN p.date_debut AND p.date_fin
             )
             AND NOT EXISTS (
                 SELECT 1 FROM affectation AS a
                 WHERE a.id_tracteur = t.id
                   AND a.date_jour = ?
             )
             ORDER BY t.immatriculation'
        );
        $statement->execute([$date, $date]);
        return $statement->fetchAll(PDO::FETCH_ASSOC);
    }

    public static function ajouterPanne(int $idTracteur, string $debut, string $fin): void
    {
        $statement = Flight::db()->prepare(
            'INSERT INTO panne (id_tracteur, date_debut, date_fin) VALUES (?, ?, ?)'
        );
        $statement->execute([$idTracteur, $debut, $fin]);
    }

    public static function pannes(): array
    {
        $statement = Flight::db()->prepare(
            'SELECT p.*, t.immatriculation
             FROM panne AS p
             JOIN tracteur AS t ON t.id = p.id_tracteur
             ORDER BY p.date_debut DESC, t.immatriculation'
        );
        $statement->execute();
        return $statement->fetchAll(PDO::FETCH_ASSOC);
    }
}
