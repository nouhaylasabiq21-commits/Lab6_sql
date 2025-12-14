"# Lab10_sql" 
# Lab5_sql
# Lab 5 — Jointures, Vues et CTE en SQL

La base contient les tables suivantes :

- **ETUDIANT** (`id`, `nom`, `email`)
- **PROFESSEUR** (`id`, `nom`, `departement`)
- **COURS** (`id`, `titre`, `credits`)
- **ENSEIGNEMENT** (`cours_id`, `professeur_id`, `semestre`)
- **INSCRIPTION** (`etudiant_id`, `enseignement_id`, `date_inscription`)
- **EXAMEN** (`id`, `inscription_etudiant_id`, `inscription_enseignement_id`, `date_examen`, `score`)

Ce laboratoire vise à maîtriser l’utilisation des **jointures SQL** (`INNER JOIN`, `LEFT JOIN`,
`RIGHT JOIN`, `CROSS JOIN`), ainsi que la création de **vues** et l’utilisation des
**Common Table Expressions (CTE)** pour l’analyse et le reporting de données.

---

## Captures pour la démonstration
## EXERCICE1 :
Les captures d’écran suivantes illustrent l’exécution des requêtes et la structure de la base
de données dans MySQL Workbench :

![ ](screenshots/image1.png)
![ ](screenshots/image2.png)
![ ](screenshots/image3.png)
![ ](screenshots/image4.png)
![ ](screenshots/image5.png)
![ ](screenshots/image6.png)
![ ](screenshots/image7.png)
![ ](screenshots/image8.png)
![ ](screenshots/image9.png)

## EXERCICE 2 :

![ ](screenshots/image10.png)
![ ](screenshots/image11.png)
![ ](screenshots/image12.png)
![ ](screenshots/image13.png)
---

## Outils utilisés

- **MySQL 8.x**
- **MySQL Workbench**
- SQL standard (jointures, agrégations, vues, CTE)

---


## Auteur
NOUHAYLA SABIQ
