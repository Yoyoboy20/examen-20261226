PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS affectation;
DROP TABLE IF EXISTS panne;
DROP TABLE IF EXISTS taux_salaire;
DROP TABLE IF EXISTS chauffeur;
DROP TABLE IF EXISTS Tracteur;
DROP TABLE IF EXISTS zone;


CREATE TABLE zone (
  id  INTEGER PRIMARY KEY AUTOINCREMENT,
  nom TEXT NOT NULL
);

CREATE TABLE Hectares (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  id_zone     INTEGER NOT NULL REFERENCES zone(id),
  surface_Ha REAL    NOT NULL CHECK (surface_Ha > 0),
  UNIQUE (id_zone)
);

CREATE TABLE Tracteur (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  immatriculation   TEXT NOT NULL UNIQUE,
  versement_minimum REAL NOT NULL CHECK (versement_minimum >= 0)
);

CREATE TABLE chauffeur (
  id  INTEGER PRIMARY KEY AUTOINCREMENT,
  nom TEXT NOT NULL
);

CREATE TABLE affectation (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  date_jour  DATE    NOT NULL,
  id_tracteur    INTEGER NOT NULL REFERENCES Tracteur(id),
  id_chauffeur INTEGER NOT NULL REFERENCES chauffeur(id),
  UNIQUE (date_jour, id_tracteur),     -- un tracteur n'a qu'un chauffeur par jour
  UNIQUE (date_jour, id_chauffeur)   -- un chauffeur n'a qu'un tracteur par jour
);

CREATE TABLE panne (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  id_tracteur    INTEGER NOT NULL REFERENCES Tracteur(id),
  date_debut DATE NOT NULL,
  date_fin   DATE NOT NULL,
  CHECK (date_fin >= date_debut)
);

CREATE TABLE taux_salaire (
  id         INTEGER PRIMARY KEY AUTOINCREMENT,
  date_effet DATE NOT NULL UNIQUE,
  taux_haut  REAL NOT NULL,  
  taux_bas   REAL NOT NULL   
);
