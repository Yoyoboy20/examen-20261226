PRAGMA foreign_keys = ON;

DROP TRIGGER IF EXISTS intervention_sans_chevauchement_update;
DROP TRIGGER IF EXISTS intervention_sans_chevauchement_insert;
DROP TRIGGER IF EXISTS intervention_date_affectation_update;
DROP TRIGGER IF EXISTS intervention_date_affectation_insert;
DROP TRIGGER IF EXISTS affectation_date_coherente_update;
DROP TRIGGER IF EXISTS panne_sans_chevauchement_update;
DROP TRIGGER IF EXISTS panne_sans_chevauchement_insert;
DROP TABLE IF EXISTS intervention;
DROP TABLE IF EXISTS panne;
DROP TABLE IF EXISTS affectation;
DROP TABLE IF EXISTS taux_salaire;
DROP TABLE IF EXISTS parcelle;
DROP TABLE IF EXISTS chauffeur;
DROP TABLE IF EXISTS tracteur;

CREATE TABLE tracteur (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    immatriculation TEXT NOT NULL UNIQUE,
    recette_minimum REAL NOT NULL CHECK (recette_minimum >= 0)
);

CREATE TABLE chauffeur (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL
);

CREATE TABLE parcelle (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    nom TEXT NOT NULL UNIQUE,
    surface_ha REAL NOT NULL CHECK (surface_ha > 0)
);

CREATE TABLE affectation (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date_jour TEXT NOT NULL CHECK (date(date_jour) = date_jour),
    id_tracteur INTEGER NOT NULL REFERENCES tracteur(id),
    id_chauffeur INTEGER NOT NULL REFERENCES chauffeur(id),
    UNIQUE (date_jour, id_tracteur),
    UNIQUE (date_jour, id_chauffeur)
);

CREATE TABLE intervention (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_affectation INTEGER NOT NULL REFERENCES affectation(id),
    id_parcelle INTEGER NOT NULL REFERENCES parcelle(id),
    date_heure_debut TEXT NOT NULL,
    date_heure_fin TEXT NOT NULL,
    recette REAL NOT NULL CHECK (recette >= 0),
    gasoil REAL NOT NULL CHECK (gasoil >= 0),
    CHECK (datetime(date_heure_debut) IS NOT NULL),
    CHECK (datetime(date_heure_fin) IS NOT NULL),
    CHECK (datetime(date_heure_fin) > datetime(date_heure_debut)),
    CHECK (date(date_heure_debut) = date(date_heure_fin))
);

CREATE TABLE panne (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    id_tracteur INTEGER NOT NULL REFERENCES tracteur(id),
    date_debut TEXT NOT NULL CHECK (date(date_debut) = date_debut),
    date_fin TEXT NOT NULL CHECK (date(date_fin) = date_fin),
    CHECK (date_fin >= date_debut)
);

CREATE TABLE taux_salaire (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    date_effet TEXT NOT NULL UNIQUE CHECK (date(date_effet) = date_effet),
    taux_haut REAL NOT NULL CHECK (taux_haut BETWEEN 0 AND 100),
    taux_bas REAL NOT NULL CHECK (taux_bas BETWEEN 0 AND 100)
);

CREATE TRIGGER intervention_date_affectation_insert
BEFORE INSERT ON intervention
WHEN date(NEW.date_heure_debut) <> (
    SELECT a.date_jour FROM affectation AS a WHERE a.id = NEW.id_affectation
)
BEGIN
    SELECT RAISE(ABORT, 'La date de l’intervention doit correspondre à l’affectation');
END;

CREATE TRIGGER intervention_date_affectation_update
BEFORE UPDATE OF id_affectation, date_heure_debut ON intervention
WHEN date(NEW.date_heure_debut) <> (
    SELECT a.date_jour FROM affectation AS a WHERE a.id = NEW.id_affectation
)
BEGIN
    SELECT RAISE(ABORT, 'La date de l’intervention doit correspondre à l’affectation');
END;

CREATE TRIGGER affectation_date_coherente_update
BEFORE UPDATE OF date_jour ON affectation
WHEN EXISTS (
    SELECT 1
    FROM intervention AS i
    WHERE i.id_affectation = OLD.id
      AND date(i.date_heure_debut) <> NEW.date_jour
)
BEGIN
    SELECT RAISE(ABORT, 'La date doit correspondre aux interventions existantes');
END;

CREATE TRIGGER intervention_sans_chevauchement_insert
BEFORE INSERT ON intervention
WHEN EXISTS (
    SELECT 1
    FROM intervention AS i
    WHERE i.id_affectation = NEW.id_affectation
      AND datetime(NEW.date_heure_debut) < datetime(i.date_heure_fin)
      AND datetime(NEW.date_heure_fin) > datetime(i.date_heure_debut)
)
BEGIN
    SELECT RAISE(ABORT, 'Les horaires des interventions se chevauchent');
END;

CREATE TRIGGER intervention_sans_chevauchement_update
BEFORE UPDATE OF id_affectation, date_heure_debut, date_heure_fin ON intervention
WHEN EXISTS (
    SELECT 1
    FROM intervention AS i
    WHERE i.id_affectation = NEW.id_affectation
      AND i.id <> NEW.id
      AND datetime(NEW.date_heure_debut) < datetime(i.date_heure_fin)
      AND datetime(NEW.date_heure_fin) > datetime(i.date_heure_debut)
)
BEGIN
    SELECT RAISE(ABORT, 'Les horaires des interventions se chevauchent');
END;

CREATE TRIGGER panne_sans_chevauchement_insert
BEFORE INSERT ON panne
WHEN EXISTS (
    SELECT 1
    FROM panne AS p
    WHERE p.id_tracteur = NEW.id_tracteur
      AND NEW.date_debut <= p.date_fin
      AND NEW.date_fin >= p.date_debut
)
BEGIN
    SELECT RAISE(ABORT, 'Les périodes de panne se chevauchent');
END;

CREATE TRIGGER panne_sans_chevauchement_update
BEFORE UPDATE OF id_tracteur, date_debut, date_fin ON panne
WHEN EXISTS (
    SELECT 1
    FROM panne AS p
    WHERE p.id_tracteur = NEW.id_tracteur
      AND p.id <> NEW.id
      AND NEW.date_debut <= p.date_fin
      AND NEW.date_fin >= p.date_debut
)
BEGIN
    SELECT RAISE(ABORT, 'Les périodes de panne se chevauchent');
END;
