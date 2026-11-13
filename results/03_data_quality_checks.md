# Results of `sql/03_data_quality_checks.sql`

Computed on the synthetic data: illustrative only.

## DQ1. Contracts rejected at load time because their commune code matches no commune

| motif | Code_dep_code_commune | Code_postal | nb_contrats |
|---|---|---|---|
| Code commune absent du référentiel | 97434 | 97434 | 4 |
| Code commune absent du référentiel | 97470 | 97470 | 4 |
| Code commune absent du référentiel | 97460 | 97460 | 1 |

## DQ2. Contracts with a surface of 0

| Contrat_ID | Type_local | Surface | Prix_cotisation_mensuel |
|---|---|---|---|
| 117774 | Appartement | 0 | 8 |

## DQ3. Commune names shared by several communes: never group or join on the name

| nb_noms_partages | nb_communes_concernees | max_communes_meme_nom |
|---|---|---|
| 1482 | 3770 | 12 |

## DQ4. Postal code consistent with the department of the commune

| Contrat_ID | Code_postal | dep_code | com_nom_maj_court |
|---|---|---|---|

*No rows: the check passes.*

## DQ5. Load reconciliation: source rows = loaded + rejected

| contrats_charges | contrats_rejetes | total |
|---|---|---|
| 29991 | 9 | 30000 |
