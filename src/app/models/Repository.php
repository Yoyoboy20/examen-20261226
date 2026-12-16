<?php
declare(strict_types=1);

class Repository
{
    public static function journalier(?string $date = null): array
    {
        $sql = 'SELECT a.date_jour, t.immatriculation, c.nom AS chauffeur,
                       COALESCE(SUM(p.surface_ha), 0) AS hectares_travailles,
                       COALESCE(SUM(i.recette), 0) AS montant_recette,
                       COALESCE(SUM(i.gasoil), 0) AS montant_gasoil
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
}
