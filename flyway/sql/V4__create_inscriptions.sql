CREATE TABLE inscriptions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    etudiant_id BIGINT NOT NULL,
    formation_id BIGINT NOT NULL,
    date_inscription DATE NOT NULL DEFAULT CURRENT_DATE,
    statut VARCHAR(20) NOT NULL DEFAULT 'EN_COURS',

    CONSTRAINT fk_inscriptions_etudiants
        FOREIGN KEY (etudiant_id)
        REFERENCES etudiants(id),

    CONSTRAINT fk_inscriptions_formations
        FOREIGN KEY (formation_id)
        REFERENCES formations(id),

    CONSTRAINT uq_inscription_etudiant_formation
        UNIQUE (etudiant_id, formation_id),

    CONSTRAINT chk_inscription_statut
        CHECK (statut IN ('EN_COURS', 'VALIDEE', 'ANNULEE'))
);
