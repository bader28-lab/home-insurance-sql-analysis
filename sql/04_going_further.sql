/* Home insurance database: going further
   Questions an insurer would ask next, using CTEs and window functions. */


/* GF1. Share of each region in the portfolio, with a running total
   Shows how concentrated the portfolio is: how many regions make up 80% of contracts. */
WITH par_region AS (
    SELECT m.reg_nom  AS region,
           COUNT(*)   AS nb_contrats
    FROM CONTRAT AS c
    JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
    GROUP BY m.reg_nom
)
SELECT region,
       nb_contrats,
       ROUND(100.0 * nb_contrats / SUM(nb_contrats) OVER (), 1) AS part_pct,
       ROUND(100.0 * SUM(nb_contrats) OVER (ORDER BY nb_contrats DESC, region)
             / SUM(nb_contrats) OVER (), 1)                      AS part_cumulee_pct
FROM par_region
ORDER BY nb_contrats DESC;


/* GF2. Premium per square meter by department, ranked, for departments with enough contracts
   The average premium mostly reflects surfaces. The price per m2 compares like with like,
   and the minimum volume keeps small samples out of the ranking. */
WITH par_departement AS (
    SELECT m.dep_code,
           m.dep_nom,
           COUNT(*)                                               AS nb_contrats,
           SUM(c.Prix_cotisation_mensuel) / SUM(c.Surface)        AS prix_m2
    FROM CONTRAT AS c
    JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
    WHERE c.Surface > 0
    GROUP BY m.dep_code, m.dep_nom
    HAVING COUNT(*) >= 100
)
SELECT RANK() OVER (ORDER BY prix_m2 DESC) AS rang,
       dep_nom                              AS departement,
       nb_contrats,
       ROUND(prix_m2, 3)                    AS cotisation_par_m2
FROM par_departement
ORDER BY rang
LIMIT 10;


/* GF3. Uptake of the "Integral" formula by region, compared with the national rate */
SELECT m.reg_nom AS region,
       COUNT(*)  AS nb_contrats,
       ROUND(100.0 * AVG(c.Formule = 'Integral'), 1) AS part_integral_pct,
       ROUND(100.0 * AVG(c.Formule = 'Integral')
             - 100.0 * (SELECT AVG(Formule = 'Integral') FROM CONTRAT), 1) AS ecart_national_pts
FROM CONTRAT AS c
JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
GROUP BY m.reg_nom
HAVING COUNT(*) >= 100
ORDER BY part_integral_pct DESC;


/* GF4. The most expensive contract of each region, with its gap to the regional average */
WITH classement AS (
    SELECT m.reg_nom                     AS region,
           c.Contrat_ID,
           c.Type_local,
           c.Surface,
           c.Prix_cotisation_mensuel,
           AVG(c.Prix_cotisation_mensuel) OVER (PARTITION BY m.reg_nom) AS moyenne_region,
           ROW_NUMBER() OVER (PARTITION BY m.reg_nom
                              ORDER BY c.Prix_cotisation_mensuel DESC, c.Contrat_ID) AS rang
    FROM CONTRAT AS c
    JOIN COMMUNE AS m ON m.Code_dep_code_commune = c.Code_dep_code_commune
)
SELECT region,
       Contrat_ID,
       Type_local,
       Surface,
       Prix_cotisation_mensuel,
       ROUND(Prix_cotisation_mensuel / moyenne_region, 1) AS fois_moyenne_region
FROM classement
WHERE rang = 1
ORDER BY Prix_cotisation_mensuel DESC;
