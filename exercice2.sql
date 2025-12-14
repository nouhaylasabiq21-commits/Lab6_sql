USE universite;
DESC ETUDIANT;
DESC INSCRIPTION;
DESC EXAMEN;
SELECT
    e.nom AS nom_etudiant,
    c.titre AS titre_cours,
    x.date_examen,
    x.score
FROM EXAMEN x
INNER JOIN INSCRIPTION i
    ON x.inscription_etudiant_id = i.etudiant_id
   AND x.inscription_enseignement_id = i.enseignement_id
INNER JOIN ETUDIANT e
    ON e.id = i.etudiant_id
INNER JOIN ENSEIGNEMENT en
    ON en.id = i.enseignement_id
INNER JOIN COURS c
    ON c.id = en.cours_id;
SELECT
    e.id AS etudiant_id,
    e.nom,
    COUNT(x.id) AS nombre_examens
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i
    ON i.etudiant_id = e.id
LEFT JOIN EXAMEN x
    ON x.inscription_etudiant_id = i.etudiant_id
   AND x.inscription_enseignement_id = i.enseignement_id
GROUP BY e.id, e.nom;
SELECT
    c.id AS cours_id,
    c.titre,
    COUNT(DISTINCT i.etudiant_id) AS nombre_etudiants
FROM INSCRIPTION i
RIGHT JOIN ENSEIGNEMENT en
    ON en.id = i.enseignement_id
RIGHT JOIN COURS c
    ON c.id = en.cours_id
GROUP BY c.id, c.titre;
SELECT
    e.nom AS nom_etudiant,
    p.nom AS nom_professeur
FROM ETUDIANT e
CROSS JOIN PROFESSEUR p
LIMIT 20;
CREATE OR REPLACE VIEW vue_performances AS
SELECT
    e.id AS etudiant_id,
    e.nom,
    AVG(x.score) AS moyenne_score
FROM ETUDIANT e
LEFT JOIN INSCRIPTION i
    ON i.etudiant_id = e.id
LEFT JOIN EXAMEN x
    ON x.inscription_etudiant_id = i.etudiant_id
   AND x.inscription_enseignement_id = i.enseignement_id
GROUP BY e.id, e.nom;
WITH top_cours AS (
    SELECT
        c.id AS cours_id,
        AVG(x.score) AS moyenne_score
    FROM COURS c
    JOIN ENSEIGNEMENT en
        ON en.cours_id = c.id
    JOIN INSCRIPTION i
        ON i.enseignement_id = en.id
    JOIN EXAMEN x
        ON x.inscription_etudiant_id = i.etudiant_id
       AND x.inscription_enseignement_id = i.enseignement_id
    GROUP BY c.id
    ORDER BY moyenne_score DESC
    LIMIT 3
)
SELECT
    c.titre,
    c.credits,
    tc.moyenne_score
FROM top_cours tc
JOIN COURS c
    ON c.id = tc.cours_id;
