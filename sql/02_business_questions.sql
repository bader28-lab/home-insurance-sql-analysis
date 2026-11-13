/* Home insurance database: the 12 business questions
   Revised version of the delivered queries. Comments explain each change. */


/* Q1. Contract numbers and surface for postal code 92100 */
SELECT Contrat_ID AS numero_contrat,
       Surface    AS surface_m2
FROM CONTRAT
WHERE Code_postal = '92100'
ORDER BY surface_m2 DESC;


/* Q2. Regions of France */
SELECT DISTINCT reg_code,
       reg_nom
FROM COMMUNE
ORDER BY reg_code;


/* Q3. Number of contracts on main residences */
SELECT COUNT(*) AS nb_contrats_residence_principale
FROM CONTRAT
WHERE Type_contrat = 'Residence principale';


/* Q4. The 5 contracts with the largest surfaces */
SELECT Contrat_ID AS numero_contrat,
       Surface    AS surface_m2
FROM CONTRAT
ORDER BY Surface DESC
LIMIT 5;


/* Q5. Average monthly premium
   Change: the delivered query filtered on main residences, the question covers all contracts */
SELECT COUNT(*)                              AS nb_contrats,
       ROUND(AVG(Prix_cotisation_mensuel), 2) AS cotisation_moyenne
FROM CONTRAT;


/* Q6. Number of contracts by declared value band
   Change: bands sorted by value, not by count, so the distribution reads in order */
SELECT Valeur_declaree_biens AS tranche_valeur,
       COUNT(*)              AS nb_contrats
FROM CONTRAT
GROUP BY Valeur_declaree_biens
ORDER BY CASE Valeur_declaree_biens
             WHEN '0-25000'      THEN 1
             WHEN '25000-50000'  THEN 2
             WHEN '50000-100000' THEN 3
             WHEN '100000+'      THEN 4
         END;


/* Q7. Number of "Integral" contracts in Pays de la Loire */
SELECT COUNT(*) AS nb_formules_integral
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
WHERE c.Formule = 'Integral'
  AND m.reg_nom = 'Pays de la Loire';


/* Q8. Contracts on houses in department 71, with contract type and formula */
SELECT c.Contrat_ID   AS numero_contrat,
       c.Type_contrat AS type_contrat,
       c.Formule      AS formule
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
WHERE c.Type_local = 'Maison'
  AND m.dep_code = '71'
ORDER BY c.Contrat_ID;


/* Q9. Average surface of contracts in Paris */
SELECT ROUND(AVG(c.Surface), 2) AS surface_moyenne_paris
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
WHERE m.dep_code = '75';


/* Q10. The 10 departments with the highest average premium
   Change: the number of contracts is shown, so a ranking based on a handful of contracts is visible */
SELECT m.dep_nom                                 AS departement,
       COUNT(*)                                  AS nb_contrats,
       ROUND(AVG(c.Prix_cotisation_mensuel), 2) AS cotisation_moyenne
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
GROUP BY m.dep_code, m.dep_nom
ORDER BY cotisation_moyenne DESC
LIMIT 10;


/* Q11. Communes with at least 150 contracts
   Change: grouped by commune code, not by name. More than 2,000 names are shared by several
   communes (there are 14 "STE COLOMBE"): grouping by name would add their contracts together */
SELECT m.com_nom_maj_court AS commune,
       m.dep_code,
       COUNT(*)            AS nb_contrats
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
GROUP BY m.Code_dep_code_commune, m.com_nom_maj_court, m.dep_code
HAVING COUNT(*) >= 150
ORDER BY nb_contrats DESC;


/* Q12. Number of contracts by region
   Change: rejected contracts are counted on their own line, so the total matches the source file */
SELECT m.reg_nom AS region,
       COUNT(*)  AS nb_contrats
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
GROUP BY m.reg_nom
UNION ALL
SELECT 'Commune inconnue (contrats rejetés)', COUNT(*)
FROM CONTRAT_REJETE
ORDER BY nb_contrats DESC;
