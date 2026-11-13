/* Home insurance database: data quality checks
   Each check returns the rows or counts to look at. An empty result means the check passes. */


/* DQ1. Contracts rejected at load time because their commune code matches no commune
   In the original data, 9 contracts from La Réunion carried a postal code (97460)
   in place of the commune code (97415). An inner join dropped them without any warning. */
SELECT motif,
       Code_dep_code_commune,
       Code_postal,
       COUNT(*) AS nb_contrats
FROM CONTRAT_REJETE
GROUP BY motif, Code_dep_code_commune, Code_postal
ORDER BY nb_contrats DESC;


/* DQ2. Contracts with a surface of 0 */
SELECT Contrat_ID,
       Type_local,
       Surface,
       Prix_cotisation_mensuel
FROM CONTRAT
WHERE Surface = 0;


/* DQ3. Commune names shared by several communes: never group or join on the name */
SELECT COUNT(*)            AS nb_noms_partages,
       SUM(nb_communes)    AS nb_communes_concernees,
       MAX(nb_communes)    AS max_communes_meme_nom
FROM (
    SELECT com_nom_maj_court,
           COUNT(*) AS nb_communes
    FROM COMMUNE
    GROUP BY com_nom_maj_court
    HAVING COUNT(*) > 1
);


/* DQ4. Postal code consistent with the department of the commune
   The first two characters of a postal code give the department, except in Corsica (20)
   and overseas (97). A mismatch points to a wrong commune code or a typo in the address. */
SELECT c.Contrat_ID,
       c.Code_postal,
       m.dep_code,
       m.com_nom_maj_court
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
WHERE m.dep_code NOT IN ('2A', '2B')
  AND m.dep_code NOT LIKE '97%'
  AND substr(c.Code_postal, 1, 2) <> m.dep_code
LIMIT 20;


/* DQ5. Load reconciliation: source rows = loaded + rejected */
SELECT (SELECT COUNT(*) FROM CONTRAT)        AS contrats_charges,
       (SELECT COUNT(*) FROM CONTRAT_REJETE) AS contrats_rejetes,
       (SELECT COUNT(*) FROM CONTRAT) + (SELECT COUNT(*) FROM CONTRAT_REJETE) AS total;
