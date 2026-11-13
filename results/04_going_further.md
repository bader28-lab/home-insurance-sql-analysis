# Results of `sql/04_going_further.sql`

Computed on the synthetic data: illustrative only.

## GF1. Share of each region in the portfolio, with a running total

| region | nb_contrats | part_pct | part_cumulee_pct |
|---|---|---|---|
| Île-de-France | 13934 | 46.5 | 46.5 |
| Provence-Alpes-Côte d'Azur | 3258 | 10.9 | 57.3 |
| Auvergne-Rhône-Alpes | 2986 | 10 | 67.3 |
| Nouvelle-Aquitaine | 2122 | 7.1 | 74.4 |
| Occitanie | 1535 | 5.1 | 79.5 |
| Pays de la Loire | 1210 | 4 | 83.5 |
| Hauts-de-France | 1193 | 4 | 87.5 |
| Bretagne | 903 | 3 | 90.5 |
| Normandie | 879 | 2.9 | 93.4 |
| Grand Est | 713 | 2.4 | 95.8 |
| Centre-Val de Loire | 597 | 2 | 97.8 |
| Bourgogne-Franche-Comté | 276 | 0.9 | 98.7 |
| Corse | 250 | 0.8 | 99.5 |
| Martinique | 85 | 0.3 | 99.8 |
| Guyane | 36 | 0.1 | 100 |
| La Réunion | 14 | 0 | 100 |

## GF2. Premium per square meter by department, ranked, for departments with enough contracts

| rang | departement | nb_contrats | cotisation_par_m2 |
|---|---|---|---|
| 1 | Paris | 5264 | 0.66 |
| 2 | Val-de-Marne | 318 | 0.31 |
| 3 | Val-d'Oise | 1225 | 0.3 |
| 4 | Essonne | 1275 | 0.3 |
| 5 | Yvelines | 1706 | 0.3 |
| 6 | Seine-et-Marne | 3362 | 0.3 |
| 7 | Hauts-de-Seine | 524 | 0.29 |
| 8 | Seine-Saint-Denis | 260 | 0.29 |
| 9 | Eure | 194 | 0.26 |
| 10 | Eure-et-Loir | 118 | 0.26 |

## GF3. Uptake of the "Integral" formula by region, compared with the national rate

| region | nb_contrats | part_integral_pct | ecart_national_pts |
|---|---|---|---|
| Centre-Val de Loire | 597 | 52.1 | 2.7 |
| Bourgogne-Franche-Comté | 276 | 51.1 | 1.7 |
| Hauts-de-France | 1193 | 50.1 | 0.7 |
| Provence-Alpes-Côte d'Azur | 3258 | 50 | 0.6 |
| Bretagne | 903 | 49.8 | 0.4 |
| Île-de-France | 13934 | 49.4 | 0 |
| Occitanie | 1535 | 49.4 | 0.1 |
| Normandie | 879 | 49.1 | -0.2 |
| Nouvelle-Aquitaine | 2122 | 49 | -0.4 |
| Grand Est | 713 | 48.9 | -0.4 |
| Auvergne-Rhône-Alpes | 2986 | 48.9 | -0.5 |
| Pays de la Loire | 1210 | 47.8 | -1.6 |
| Corse | 250 | 46 | -3.4 |

## GF4. The most expensive contract of each region, with its gap to the regional average

| region | Contrat_ID | Type_local | Surface | Prix_cotisation_mensuel | fois_moyenne_region |
|---|---|---|---|---|---|
| Île-de-France | 116489 | Appartement | 157 | 164 | 6.7 |
| Provence-Alpes-Côte d'Azur | 122505 | Appartement | 204 | 59 | 4 |
| Nouvelle-Aquitaine | 119244 | Maison | 263 | 56 | 3.8 |
| Pays de la Loire | 117521 | Appartement | 137 | 55 | 3.7 |
| Auvergne-Rhône-Alpes | 106591 | Appartement | 214 | 53 | 3.6 |
| Corse | 109797 | Appartement | 229 | 51 | 3.4 |
| Occitanie | 102298 | Maison | 206 | 49 | 3.3 |
| Grand Est | 109117 | Maison | 154 | 48 | 3.3 |
| Normandie | 122565 | Maison | 141 | 46 | 3.1 |
| Hauts-de-France | 127903 | Maison | 154 | 45 | 3.1 |
| Bretagne | 114253 | Appartement | 160 | 42 | 2.9 |
| Centre-Val de Loire | 124185 | Maison | 166 | 41 | 2.7 |
| Bourgogne-Franche-Comté | 103293 | Appartement | 133 | 37 | 2.5 |
| Martinique | 118996 | Appartement | 113 | 33 | 2.3 |
| Guyane | 120172 | Appartement | 97 | 31 | 2.2 |
| La Réunion | 128059 | Appartement | 62 | 26 | 1.5 |
