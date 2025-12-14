CREATE DATABASE universite
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE universite;
CREATE TABLE ETUDIANT (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL,
  UNIQUE (email)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
CREATE TABLE PROFESSEUR (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL,
  departement VARCHAR(100) NOT NULL,
  UNIQUE (email)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
CREATE TABLE COURS (
  id INT AUTO_INCREMENT PRIMARY KEY,
  titre VARCHAR(200) NOT NULL,
  code VARCHAR(20) NOT NULL,
  credits TINYINT UNSIGNED NOT NULL,
  UNIQUE (code)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
CREATE TABLE ENSEIGNEMENT (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cours_id INT NOT NULL,
  professeur_id INT NULL,
  semestre VARCHAR(20) NOT NULL,
  CONSTRAINT fk_enseignement_cours
    FOREIGN KEY (cours_id) REFERENCES COURS(id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_enseignement_prof
    FOREIGN KEY (professeur_id) REFERENCES PROFESSEUR(id)
    ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
CREATE TABLE INSCRIPTION (
  etudiant_id INT NOT NULL,
  enseignement_id INT NOT NULL,
  date_inscription DATE NOT NULL,
  PRIMARY KEY (etudiant_id, enseignement_id),
  CONSTRAINT fk_inscription_etudiant
    FOREIGN KEY (etudiant_id) REFERENCES ETUDIANT(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_inscription_enseignement
    FOREIGN KEY (enseignement_id) REFERENCES ENSEIGNEMENT(id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
CREATE TABLE EXAMEN (
  id INT AUTO_INCREMENT PRIMARY KEY,
  inscription_etudiant_id INT NOT NULL,
  inscription_enseignement_id INT NOT NULL,
  date_examen DATE NOT NULL,
  score DECIMAL(4,2) NOT NULL,
  CONSTRAINT chk_score CHECK (score BETWEEN 0 AND 20),
  CONSTRAINT fk_examen_inscription
    FOREIGN KEY (inscription_etudiant_id, inscription_enseignement_id)
    REFERENCES INSCRIPTION(etudiant_id, enseignement_id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;
INSERT INTO PROFESSEUR (nom, email, departement) VALUES
('Dr. Karim', 'karim@univ.ma', 'Informatique'),
('Dr. Salma', 'salma@univ.ma', 'Mathématiques');
INSERT INTO COURS (titre, code, credits) VALUES
('Introduction à la programmation', 'CS101', 6),
('Bases de données', 'CS205', 5),
('Algèbre linéaire', 'MA102', 4);
INSERT INTO ETUDIANT (nom, email) VALUES
('Alice', 'alice@student.ma'),
('Bob', 'bob@student.ma');
INSERT INTO ENSEIGNEMENT (cours_id, professeur_id, semestre) VALUES
((SELECT id FROM COURS WHERE code='CS101'), (SELECT id FROM PROFESSEUR WHERE email='karim@univ.ma'), 'S1'),
((SELECT id FROM COURS WHERE code='CS205'), (SELECT id FROM PROFESSEUR WHERE email='karim@univ.ma'), 'S2');
-- Alice inscrite à CS101 et CS205
INSERT INTO INSCRIPTION (etudiant_id, enseignement_id, date_inscription) VALUES
((SELECT id FROM ETUDIANT WHERE email='alice@student.ma'),
 (SELECT e.id FROM ENSEIGNEMENT e JOIN COURS c ON c.id=e.cours_id WHERE c.code='CS101'),
 '2025-12-01'),
((SELECT id FROM ETUDIANT WHERE email='alice@student.ma'),
 (SELECT e.id FROM ENSEIGNEMENT e JOIN COURS c ON c.id=e.cours_id WHERE c.code='CS205'),
 '2025-12-05');

INSERT INTO INSCRIPTION (etudiant_id, enseignement_id, date_inscription) VALUES
((SELECT id FROM ETUDIANT WHERE email='bob@student.ma'),
 (SELECT e.id FROM ENSEIGNEMENT e JOIN COURS c ON c.id=e.cours_id WHERE c.code='CS101'),
 '2025-12-02'),
((SELECT id FROM ETUDIANT WHERE email='bob@student.ma'),
 (SELECT e.id FROM ENSEIGNEMENT e JOIN COURS c ON c.id=e.cours_id WHERE c.code='CS205'),
 '2025-12-06');
INSERT INTO EXAMEN (inscription_etudiant_id, inscription_enseignement_id, date_examen, score)
VALUES (1, 1, CURDATE(), 25);

INSERT INTO EXAMEN (inscription_etudiant_id, inscription_enseignement_id, date_examen, score)
SELECT i.etudiant_id, i.enseignement_id, CURDATE(),
       CASE
         WHEN e.cours_id = (SELECT id FROM COURS WHERE code='CS101') THEN 15
         ELSE 13
       END
FROM INSCRIPTION i
JOIN ENSEIGNEMENT e ON e.id = i.enseignement_id;
SELECT DISTINCT s.id, s.nom, s.email
FROM ETUDIANT s
JOIN INSCRIPTION i ON i.etudiant_id = s.id
JOIN ENSEIGNEMENT e ON e.id = i.enseignement_id
JOIN COURS c ON c.id = e.cours_id
WHERE c.code = 'CS101';
SELECT nom, email
FROM PROFESSEUR
WHERE departement = 'Informatique';

SELECT i.*
FROM INSCRIPTION i
JOIN ETUDIANT s ON s.id = i.etudiant_id
WHERE s.nom = 'Alice'
ORDER BY i.date_inscription DESC;
SELECT
  s.nom AS etudiant,
  c.titre AS cours,
  e.semestre,
  i.date_inscription
FROM INSCRIPTION i
JOIN ETUDIANT s ON s.id = i.etudiant_id
JOIN ENSEIGNEMENT e ON e.id = i.enseignement_id
JOIN COURS c ON c.id = e.cours_id
ORDER BY s.nom, i.date_inscription;
SELECT
  s.id,
  s.nom,
  (
    SELECT COUNT(*)
    FROM INSCRIPTION i
    WHERE i.etudiant_id = s.id
  ) AS nb_cours
FROM ETUDIANT s;
CREATE VIEW vue_etudiant_charges AS
SELECT
  s.id AS etudiant_id,
  s.nom,
  COUNT(i.enseignement_id) AS nb_inscriptions,
  COALESCE(SUM(c.credits), 0) AS somme_credits
FROM ETUDIANT s
LEFT JOIN INSCRIPTION i ON i.etudiant_id = s.id
LEFT JOIN ENSEIGNEMENT e ON e.id = i.enseignement_id
LEFT JOIN COURS c ON c.id = e.cours_id
GROUP BY s.id, s.nom;
SELECT
  c.code,
  c.titre,
  COUNT(i.etudiant_id) AS nb_inscriptions
FROM COURS c
JOIN ENSEIGNEMENT e ON e.cours_id = c.id
LEFT JOIN INSCRIPTION i ON i.enseignement_id = e.id
GROUP BY c.id, c.code, c.titre;
SELECT
  c.code,
  c.titre,
  COUNT(i.etudiant_id) AS nb_inscriptions
FROM COURS c
JOIN ENSEIGNEMENT e ON e.cours_id = c.id
JOIN INSCRIPTION i ON i.enseignement_id = e.id
GROUP BY c.id, c.code, c.titre
HAVING COUNT(*) > 10;
SELECT
  e.semestre,
  ROUND(AVG(x.score), 2) AS moyenne_score
FROM EXAMEN x
JOIN INSCRIPTION i
  ON i.etudiant_id = x.inscription_etudiant_id
 AND i.enseignement_id = x.inscription_enseignement_id
JOIN ENSEIGNEMENT e ON e.id = i.enseignement_id
GROUP BY e.semestre;
ALTER TABLE EXAMEN
ADD COLUMN commentaire TEXT NULL;
