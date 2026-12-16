ALTER TABLE etudiants
ADD COLUMN email VARCHAR(255);

ALTER TABLE etudiants
ADD CONSTRAINT uq_etudiants_email UNIQUE (email);
