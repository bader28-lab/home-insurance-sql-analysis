# Results of `sql/02_business_questions.sql`

Computed on the synthetic data: illustrative only.

## Q1. Contract numbers and surface for postal code 92100

| numero_contrat | surface_m2 |
|---|---|
| 115889 | 130 |
| 115729 | 111 |
| 122955 | 111 |
| 104462 | 108 |
| 126385 | 104 |
| 128052 | 104 |
| 124607 | 103 |
| 117389 | 101 |
| 112409 | 98 |
| 121858 | 98 |
| 122139 | 94 |
| 121689 | 92 |
| 104037 | 86 |
| 121381 | 86 |
| 101129 | 83 |
| 127398 | 82 |
| 130402 | 82 |
| 110103 | 79 |
| 106203 | 78 |
| 117635 | 77 |

*101 rows, first 20 shown.*

## Q2. Regions of France

| reg_code | reg_nom |
|---|---|
| 01 | Guadeloupe |
| 02 | Martinique |
| 03 | Guyane |
| 04 | La Réunion |
| 06 | Mayotte |
| 11 | Île-de-France |
| 24 | Centre-Val de Loire |
| 27 | Bourgogne-Franche-Comté |
| 28 | Normandie |
| 32 | Hauts-de-France |
| 44 | Grand Est |
| 52 | Pays de la Loire |
| 53 | Bretagne |
| 75 | Nouvelle-Aquitaine |
| 76 | Occitanie |
| 84 | Auvergne-Rhône-Alpes |
| 93 | Provence-Alpes-Côte d'Azur |
| 94 | Corse |

## Q3. Number of contracts on main residences

| nb_contrats_residence_principale |
|---|
| 25394 |

## Q4. The 5 contracts with the largest surfaces

| numero_contrat | surface_m2 |
|---|---|
| 117580 | 394 |
| 122887 | 300 |
| 104910 | 266 |
| 119718 | 265 |
| 119244 | 263 |

## Q5. Average monthly premium

| nb_contrats | cotisation_moyenne |
|---|---|
| 29991 | 19.27 |

## Q6. Number of contracts by declared value band

| tranche_valeur | nb_contrats |
|---|---|
| 0-25000 | 23347 |
| 25000-50000 | 6184 |
| 50000-100000 | 362 |
| 100000+ | 98 |

## Q7. Number of "Integral" contracts in Pays de la Loire

| nb_formules_integral |
|---|
| 578 |

## Q8. Contracts on houses in department 71, with contract type and formula

| numero_contrat | type_contrat | formule |
|---|---|---|
| 107029 | Residence secondaire | Classique |
| 107264 | Residence principale | Classique |
| 108297 | Residence principale | Classique |
| 120312 | Residence principale | Integral |
| 121975 | Mise en location | Classique |

## Q9. Average surface of contracts in Paris

| surface_moyenne_paris |
|---|
| 56.31 |

## Q10. The 10 departments with the highest average premium

| departement | nb_contrats | cotisation_moyenne |
|---|---|---|
| Paris | 5264 | 36.86 |
| La Réunion | 14 | 17.36 |
| Hauts-de-Seine | 524 | 17.04 |
| Val-d'Oise | 1225 | 17 |
| Seine-et-Marne | 3362 | 16.95 |
| Yvelines | 1706 | 16.87 |
| Essonne | 1275 | 16.85 |
| Val-de-Marne | 318 | 16.8 |
| Seine-Saint-Denis | 260 | 16.76 |
| Ardèche | 95 | 16.2 |

## Q11. Communes with at least 150 contracts

| commune | dep_code | nb_contrats |
|---|---|---|
| PARIS 07 | 75 | 292 |
| PARIS 06 | 75 | 290 |
| PARIS 14 | 75 | 290 |
| NANTES | 44 | 280 |
| PARIS 02 | 75 | 280 |
| PARIS 04 | 75 | 280 |
| PARIS 05 | 75 | 273 |
| PARIS 19 | 75 | 273 |
| PARIS 01 | 75 | 266 |
| PARIS 12 | 75 | 266 |
| PARIS 13 | 75 | 260 |
| PARIS 20 | 75 | 259 |
| PARIS 08 | 75 | 258 |
| PARIS 09 | 75 | 256 |
| PARIS 18 | 75 | 252 |
| PARIS 11 | 75 | 248 |
| PARIS 16 | 75 | 248 |
| PARIS 10 | 75 | 246 |
| PARIS 15 | 75 | 245 |
| RENNES | 35 | 244 |

*42 rows, first 20 shown.*

## Q12. Number of contracts by region

| region | nb_contrats |
|---|---|
| Île-de-France | 13934 |
| Provence-Alpes-Côte d'Azur | 3258 |
| Auvergne-Rhône-Alpes | 2986 |
| Nouvelle-Aquitaine | 2122 |
| Occitanie | 1535 |
| Pays de la Loire | 1210 |
| Hauts-de-France | 1193 |
| Bretagne | 903 |
| Normandie | 879 |
| Grand Est | 713 |
| Centre-Val de Loire | 597 |
| Bourgogne-Franche-Comté | 276 |
| Corse | 250 |
| Martinique | 85 |
| Guyane | 36 |
| La Réunion | 14 |
| Commune inconnue (contrats rejetés) | 9 |
