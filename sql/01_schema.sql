/* Home insurance database: schema
   One row per commune in COMMUNE, one row per contract in CONTRAT.
   Commune codes are stored as 5 character text: "01001" and "2A004" are not numbers. */

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS CONTRAT;
DROP TABLE IF EXISTS CONTRAT_REJETE;
DROP TABLE IF EXISTS COMMUNE;

CREATE TABLE COMMUNE (
    Code_dep_code_commune TEXT PRIMARY KEY CHECK (length(Code_dep_code_commune) = 5),
    reg_code              TEXT NOT NULL,
    reg_nom               TEXT NOT NULL,
    dep_code              TEXT NOT NULL,
    dep_nom               TEXT NOT NULL,
    com_nom_maj_court     TEXT NOT NULL
);

CREATE TABLE CONTRAT (
    Contrat_ID              INTEGER PRIMARY KEY,
    No_voie                 INTEGER,
    B_T_Q                   TEXT,
    Type_de_voie            TEXT,
    Voie                    TEXT,
    Code_dep_code_commune   TEXT NOT NULL REFERENCES COMMUNE (Code_dep_code_commune),
    Code_postal             TEXT CHECK (length(Code_postal) = 5),
    Surface                 INTEGER CHECK (Surface >= 0),
    Type_local              TEXT CHECK (Type_local IN ('Appartement', 'Maison')),
    Occupation              TEXT CHECK (Occupation IN ('Locataire', 'Proprietaire')),
    Type_contrat            TEXT CHECK (Type_contrat IN ('Residence principale', 'Residence secondaire', 'Mise en location')),
    Formule                 TEXT CHECK (Formule IN ('Classique', 'Integral')),
    Valeur_declaree_biens   TEXT CHECK (Valeur_declaree_biens IN ('0-25000', '25000-50000', '50000-100000', '100000+')),
    Prix_cotisation_mensuel REAL CHECK (Prix_cotisation_mensuel > 0)
);

/* Contracts whose commune code matches no commune are kept here instead of being lost */
CREATE TABLE CONTRAT_REJETE (
    Contrat_ID            INTEGER PRIMARY KEY,
    Code_dep_code_commune TEXT,
    Code_postal           TEXT,
    motif                 TEXT NOT NULL
);

CREATE INDEX idx_contrat_commune ON CONTRAT (Code_dep_code_commune);
CREATE INDEX idx_commune_dep ON COMMUNE (dep_code);
