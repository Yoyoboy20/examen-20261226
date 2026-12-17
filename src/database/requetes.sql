SELECT a.date_jour,
       t.immatriculation,
       c.nom AS chauffeur,
       COALESCE(SUM(p.surface_ha), 0) AS hectares_travailles,
       COALESCE(SUM(i.recette), 0) AS montant_recette,
       COALESCE(SUM(i.gasoil), 0) AS montant_gasoil
FROM affectation AS a
JOIN tracteur AS t ON t.id = a.id_tracteur
JOIN chauffeur AS c ON c.id = a.id_chauffeur
LEFT JOIN intervention AS i ON i.id_affectation = a.id
LEFT JOIN parcelle AS p ON p.id = i.id_parcelle
GROUP BY a.id, a.date_jour, t.immatriculation, c.nom
ORDER BY a.date_jour, t.immatriculation;

SELECT t.immatriculation,
       COALESCE(SUM(i.recette - i.gasoil), 0) AS benefice_total
FROM tracteur AS t
LEFT JOIN affectation AS a ON a.id_tracteur = t.id
LEFT JOIN intervention AS i ON i.id_affectation = a.id
GROUP BY t.id, t.immatriculation
ORDER BY t.immatriculation;

SELECT a.date_jour,
       COALESCE(SUM(i.recette - i.gasoil), 0) AS benefice_total
FROM affectation AS a
LEFT JOIN intervention AS i ON i.id_affectation = a.id
GROUP BY a.date_jour
ORDER BY a.date_jour;

SELECT t.id, t.immatriculation
FROM tracteur AS t
WHERE NOT EXISTS (
    SELECT 1
    FROM panne AS p
    WHERE p.id_tracteur = t.id
      AND '2026-12-04' BETWEEN p.date_debut AND p.date_fin
)
AND NOT EXISTS (
    SELECT 1
    FROM affectation AS a
    WHERE a.id_tracteur = t.id
      AND a.date_jour = '2026-12-04'
)
ORDER BY t.immatriculation;

WITH recettes_journalieres AS (
    SELECT a.id AS id_affectation,
           a.date_jour,
           a.id_chauffeur,
           a.id_tracteur,
           COALESCE(SUM(i.recette), 0) AS recette_journaliere
    FROM affectation AS a
    LEFT JOIN intervention AS i ON i.id_affectation = a.id
    GROUP BY a.id, a.date_jour, a.id_chauffeur, a.id_tracteur
),
donnees_salaire AS (
    SELECT r.date_jour,
           c.nom AS chauffeur,
           t.immatriculation,
           t.recette_minimum,
           r.recette_journaliere,
           ts.taux_haut,
           ts.taux_bas,
           CASE
               WHEN ts.id IS NULL THEN NULL
               WHEN r.recette_journaliere >= t.recette_minimum THEN ts.taux_haut
               ELSE ts.taux_bas
           END AS taux_applique
    FROM recettes_journalieres AS r
    JOIN chauffeur AS c ON c.id = r.id_chauffeur
    JOIN tracteur AS t ON t.id = r.id_tracteur
    LEFT JOIN taux_salaire AS ts
           ON ts.id = (
               SELECT ts2.id
               FROM taux_salaire AS ts2
               WHERE ts2.date_effet <= r.date_jour
               ORDER BY ts2.date_effet DESC
               LIMIT 1
           )
)
SELECT date_jour,
       chauffeur,
       immatriculation,
       recette_journaliere,
       recette_minimum,
       taux_applique AS taux_pct,
       ROUND(recette_journaliere * taux_applique / 100.0, 2) AS salaire
FROM donnees_salaire
ORDER BY date_jour, chauffeur;

WITH benefices AS (
    SELECT i.id,
           a.date_jour,
           t.immatriculation,
           p.nom AS parcelle,
           i.recette - i.gasoil AS benefice
    FROM intervention AS i
    JOIN affectation AS a ON a.id = i.id_affectation
    JOIN tracteur AS t ON t.id = a.id_tracteur
    JOIN parcelle AS p ON p.id = i.id_parcelle
)
SELECT b.date_jour, b.id AS id_intervention, b.immatriculation,
       b.parcelle, b.benefice
FROM benefices AS b
WHERE b.benefice = (
    SELECT MAX(b2.benefice)
    FROM benefices AS b2
    WHERE b2.date_jour = b.date_jour
)
ORDER BY b.date_jour, b.id;

WITH RECURSIVE toutes_dates(d) AS (
    SELECT date_jour FROM affectation
    UNION ALL
    SELECT date_debut FROM panne
    UNION ALL
    SELECT date_fin FROM panne
),
limites AS (
    SELECT strftime('%Y-%m', MIN(d)) AS premier_mois,
           strftime('%Y-%m', MAX(d)) AS dernier_mois
    FROM toutes_dates
),
mois(ym, dernier_mois) AS (
    SELECT premier_mois, dernier_mois
    FROM limites
    WHERE premier_mois IS NOT NULL
    UNION ALL
    SELECT strftime('%Y-%m', date(ym || '-01', '+1 month')), dernier_mois
    FROM mois
    WHERE ym < dernier_mois
),
pannes_par_mois AS (
    SELECT m.ym,
           p.id_tracteur,
           SUM(
               julianday(MIN(p.date_fin, date(m.ym || '-01', '+1 month', '-1 day')))
               - julianday(MAX(p.date_debut, m.ym || '-01')) + 1
           ) AS jours_panne
    FROM mois AS m
    JOIN panne AS p
      ON p.date_debut <= date(m.ym || '-01', '+1 month', '-1 day')
     AND p.date_fin >= m.ym || '-01'
    GROUP BY m.ym, p.id_tracteur
)
SELECT m.ym AS mois,
       t.immatriculation,
       COALESCE(p.jours_panne, 0) AS jours_panne,
       ROUND(100.0 * COALESCE(p.jours_panne, 0) / 22, 2) AS taux_panne_pct
FROM mois AS m
CROSS JOIN tracteur AS t
LEFT JOIN pannes_par_mois AS p
       ON p.ym = m.ym AND p.id_tracteur = t.id
ORDER BY m.ym, t.immatriculation;
