
CREATE TABLE region (
                reg_code VARCHAR(3) NOT NULL,
                reg_nom VARCHAR(100) NOT NULL,
                regrgp_nom VARCHAR(100) NOT NULL,
                CONSTRAINT reg_code_pk PRIMARY KEY (reg_code)
);
COMMENT ON COLUMN region.regrgp_nom IS 'Distinction Province, Ile-de-France et DROM-COM';


CREATE TABLE departement (
                codedep VARCHAR(3) NOT NULL,
                reg_code VARCHAR(3) NOT NULL,
                dep_nom VARCHAR(100) NOT NULL,
                CONSTRAINT codedep_pk PRIMARY KEY (codedep)
);
COMMENT ON COLUMN departement.dep_nom IS 'Nom du département';


CREATE TABLE commune (
                id_codedep_codecommune VARCHAR NOT NULL,
                codedep VARCHAR(3) NOT NULL,
                codecom VARCHAR(3) NOT NULL,
                nom_commune VARCHAR(150) NOT NULL,
                CONSTRAINT id_codedep_codecom_pk PRIMARY KEY (id_codedep_codecommune)
);


CREATE TABLE geolocalisation (
                id_codedep_codecommune VARCHAR NOT NULL,
                latitude REAL,
                longitude REAL,
                nom_commune VARCHAR NOT NULL,
                CONSTRAINT latitude_longitude_pk PRIMARY KEY (id_codedep_codecommune)
);


CREATE TABLE population (
                id_codedep_codecommune VARCHAR NOT NULL,
                population_total INTEGER,
                nom_commune VARCHAR NOT NULL,
                CONSTRAINT population_pk PRIMARY KEY (id_codedep_codecommune)
);


CREATE TABLE bien (
                id_bien VARCHAR NOT NULL,
                id_codedep_codecommune VARCHAR NOT NULL,
                no_voie INTEGER,
                btq VARCHAR(1),
                type_voie VARCHAR(4),
                voie VARCHAR(50),
                code_postal VARCHAR(6),
                nombre_pieces_principales INTEGER NOT NULL,
                surface_carrez REAL NOT NULL,
                surface_reelle_bati INTEGER NOT NULL,
                type_local VARCHAR(15),
                CONSTRAINT id_bien_pk PRIMARY KEY (id_bien)
);


CREATE TABLE vente (
                id_vente VARCHAR NOT NULL,
                date_vente DATE NOT NULL,
                valeur INTEGER,
                CONSTRAINT id_vente_pk PRIMARY KEY (id_vente)
);


CREATE TABLE bien_vente (
                id_bien VARCHAR NOT NULL,
                id_vente VARCHAR NOT NULL,
                CONSTRAINT id_bien_id_vente_pk PRIMARY KEY (id_bien, id_vente)
);


ALTER TABLE departement ADD CONSTRAINT region_departement_fk
FOREIGN KEY (reg_code)
REFERENCES region (reg_code)
ON DELETE NO ACTION
ON UPDATE NO ACTION
NOT DEFERRABLE;

ALTER TABLE commune ADD CONSTRAINT departement_commune_fk
FOREIGN KEY (codedep)
REFERENCES departement (codedep)
ON DELETE NO ACTION
ON UPDATE NO ACTION
NOT DEFERRABLE;

ALTER TABLE bien ADD CONSTRAINT commune_bien_fk
FOREIGN KEY (id_codedep_codecommune)
REFERENCES commune (id_codedep_codecommune)
ON DELETE NO ACTION
ON UPDATE NO ACTION
NOT DEFERRABLE;

ALTER TABLE population ADD CONSTRAINT commune_population_fk
FOREIGN KEY (id_codedep_codecommune)
REFERENCES commune (id_codedep_codecommune)
ON DELETE NO ACTION
ON UPDATE NO ACTION
NOT DEFERRABLE;

ALTER TABLE geolocalisation ADD CONSTRAINT commune_geolocalisation_fk
FOREIGN KEY (id_codedep_codecommune)
REFERENCES commune (id_codedep_codecommune)
ON DELETE NO ACTION
ON UPDATE NO ACTION
NOT DEFERRABLE;

ALTER TABLE bien_vente ADD CONSTRAINT bien_bien_vente_fk
FOREIGN KEY (id_bien)
REFERENCES bien (id_bien)
ON DELETE NO ACTION
ON UPDATE NO ACTION
NOT DEFERRABLE;

ALTER TABLE bien_vente ADD CONSTRAINT vente_bien_vente_fk
FOREIGN KEY (id_vente)
REFERENCES vente (id_vente)
ON DELETE NO ACTION
ON UPDATE NO ACTION
NOT DEFERRABLE;
