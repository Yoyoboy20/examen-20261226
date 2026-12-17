PRAGMA foreign_keys = ON;

INSERT INTO tracteur (id, immatriculation, recette_minimum) VALUES
    (1, 'TRACT-001', 500000),
    (2, 'TRACT-002', 600000),
    (3, 'TRACT-003', 450000);

INSERT INTO chauffeur (id, nom) VALUES
    (1, 'Rakoto'),
    (2, 'Rabe'),
    (3, 'Rasoa');

INSERT INTO parcelle (id, nom, surface_ha) VALUES
    (1, 'Parcelle d''Antanety', 2.5),
    (2, 'Parcelle de Vinaninkarena', 1.8),
    (3, 'Parcelle d''Ambohimena', 3.2),
    (4, 'Parcelle d''Andranomanelatra', 2.0),
    (5, 'Parcelle d''Iavoko', 4.1);

INSERT INTO affectation (id, date_jour, id_tracteur, id_chauffeur) VALUES
    (1, '2026-12-01', 1, 1),
    (2, '2026-12-01', 2, 2),
    (3, '2026-12-01', 3, 3),
    (4, '2026-12-02', 1, 2),
    (5, '2026-12-02', 2, 3),
    (6, '2026-12-02', 3, 1),
    (7, '2026-12-03', 1, 3),
    (8, '2026-12-03', 2, 1),
    (9, '2026-12-03', 3, 2);

INSERT INTO intervention
    (id, id_affectation, id_parcelle, date_heure_debut, date_heure_fin, recette, gasoil)
VALUES
    (1, 1, 1, '2026-12-01 08:00:00', '2026-12-01 10:00:00', 300000, 60000),
    (2, 1, 2, '2026-12-01 10:30:00', '2026-12-01 12:00:00', 280000, 55000),
    (3, 2, 3, '2026-12-01 08:00:00', '2026-12-01 11:00:00', 650000, 120000),
    (4, 3, 4, '2026-12-01 08:00:00', '2026-12-01 09:30:00', 400000, 70000),

    (5, 4, 5, '2026-12-02 08:00:00', '2026-12-02 11:00:00', 700000, 130000),
    (6, 5, 1, '2026-12-02 08:00:00', '2026-12-02 10:00:00', 350000, 65000),
    (7, 5, 2, '2026-12-02 10:30:00', '2026-12-02 12:00:00', 320000, 60000),
    (8, 6, 3, '2026-12-02 08:00:00', '2026-12-02 10:30:00', 500000, 95000),

    (9, 7, 4, '2026-12-03 08:00:00', '2026-12-03 10:00:00', 480000, 90000),
    (10, 8, 5, '2026-12-03 08:00:00', '2026-12-03 11:00:00', 800000, 150000),
    (11, 8, 1, '2026-12-03 11:30:00', '2026-12-03 13:00:00', 310000, 58000),
    (12, 9, 2, '2026-12-03 08:00:00', '2026-12-03 10:00:00', 420000, 80000);

INSERT INTO panne (id, id_tracteur, date_debut, date_fin) VALUES
    (1, 3, '2026-12-04', '2026-12-05'),
    (2, 2, '2026-12-10', '2026-12-10');

INSERT INTO taux_salaire (date_effet, taux_haut, taux_bas)
VALUES ('2026-01-01', 20, 6);

INSERT INTO taux_salaire (date_effet, taux_haut, taux_bas)
VALUES ('2026-12-03', 22, 8);
