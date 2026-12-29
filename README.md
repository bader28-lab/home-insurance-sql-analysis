# Home Insurance Portfolio in SQL, plus an Excel Sales Dashboard

**Where are an insurer's contracts, what do they cost, and can the database be trusted?** A SQLite database designed from two flat files, 12 business questions answered in SQL, then reviewed after delivery: data quality checks, a load that keeps rejected rows, and queries with CTEs and window functions. A second, shorter case covers an Excel sales dashboard.

### Open online: [Presentation](https://bader.page/home-insurance-sql-analysis/) &nbsp;·&nbsp; [SQL queries and results](https://bader.page/home-insurance-sql-analysis/sql.html) &nbsp;·&nbsp; [Schema and Excel dashboard](https://bader.page/home-insurance-sql-analysis/excel.html)

![Relational schema as delivered](images/schema_delivered.png)

Projects 2 and 3 of the OpenClassrooms Data Analyst program · Deliverables were in French; table and column names are kept in French.

## Business context

**SQL case.** A home insurance company (case study) wants to understand its portfolio to advise its customers better. It provides two files and asks to:

1. Design the database: data dictionary, relational schema, load into SQLite.
2. Answer 12 business questions in SQL: volumes, prices, surfaces, rankings by region, department and commune.

**Excel case.** An e-commerce site (case study) wants a monthly dashboard of sales to its affiliated customers: revenue by category, top customers, and the link between time spent on the site and basket size.

## Key results

Figures from the original data (30,335 contracts), with the revised queries.

- **The portfolio is concentrated**: Île-de-France holds 46.7% of contracts, and five regions make up 79.6%.
- **Paris premiums are high per square meter, not per contract**: average surface in Paris is close to the national one (51.8 m²), but the premium per m² is 0.70 €, 2.1 times the national 0.33 €. Comparing average premiums mostly compares surfaces.
- **The "Integral" formula is chosen evenly everywhere** (49.5% nationally, 45% to 52% by region): no region stands out as a target for upselling.
- **9 contracts silently disappeared from every regional count**. Their commune code was a postal code (La Réunion), so they matched no commune and inner joins dropped them. The revised load keeps them in a rejects table, and totals reconcile with the source file.
- **1,664 commune codes had lost their leading zero** in the source file ("7101" for commune 07101 in Ardèche). Stored as numbers or compared by prefix, they look like department 71. The revised schema stores codes as 5 character text and checks it.

## Data

| Source | Content | Published here |
|---|---|---|
| Contract file (case study data) | One row per contract: address, commune, surface, type, formula, declared value, monthly premium | No, replaced by `data/contrats_synthetiques.csv` |
| Region file (case study data) | One row per commune with its department and region | No, rebuilt from public sources as `data/communes.csv` |
| [INSEE, Code officiel géographique 2024](https://www.insee.fr/fr/information/7766585) | Communes, departments, regions | Yes, used to build `data/communes.csv` |
| [La Poste, Base officielle des codes postaux](https://www.data.gouv.fr/fr/datasets/base-officielle-des-codes-postaux/) | Postal code of each commune | Yes, `data/postal_codes.csv` |

The original files cannot be shared. `scripts/generate_synthetic_contracts.py` draws 30,000 fictional contracts from rounded distributions, and reproduces on purpose the data quality issues found in the original file, so the checks have something to find. Results computed on this file, in `results/`, are illustrative only. The public files are under the French Open Licence (Licence Ouverte).

## Approach

### Revised schema

```
COMMUNE (1) ─────────────< (n) CONTRAT
  Code_dep_code_commune  PK      Contrat_ID             PK
  reg_code, reg_nom              Code_dep_code_commune  FK → COMMUNE
  dep_code, dep_nom              Surface, Type_local, Formule, ...
  com_nom_maj_court              Prix_cotisation_mensuel

CONTRAT_REJETE: contracts whose commune is unknown, with the reason
```

### Methodological choices

| Decision | Why |
|---|---|
| Table renamed from REGION to COMMUNE | Its grain is one row per commune. The name should say what one row is |
| Codes stored as 5 character TEXT, with a CHECK | "01001" and "2A004" are identifiers, not numbers. A numeric type drops the leading zero |
| Foreign key enforced (`PRAGMA foreign_keys = ON`) | SQLite ignores foreign keys by default: the delivered schema declared the relationship but nothing checked it |
| Unknown communes routed to `CONTRAT_REJETE` | A rejected row stays visible and countable, instead of failing the whole load or vanishing in a join |
| CHECK constraints on categories, surface and price | A typo in a category ("Integrale") is refused at load time, not discovered in a GROUP BY |
| Grouping by commune code, never by name | More than 2,000 names are shared by several communes (14 "STE COLOMBE" in the original file) |
| Volumes shown next to every average | A department ranked on a few contracts is visible as such |

### After delivery

I reviewed my own queries after the defense. Each change is commented next to the query it affects:

- **Business questions** (`sql/02_business_questions.sql`): standard single quotes for strings, explicit aliases, Q5 computed on all contracts as asked (the delivered query filtered on main residences), Q6 sorted by value band, Q11 grouped by commune code, Q12 showing rejected contracts on their own line.
- **Data quality checks** (`sql/03_data_quality_checks.sql`): rejected contracts, zero surfaces, shared commune names, postal code consistent with the department, and a reconciliation of source rows against loaded plus rejected.
- **Going further** (`sql/04_going_further.sql`): portfolio concentration with a running total, premium per m² ranked with `RANK()`, uptake of the Integral formula against the national rate, and the most expensive contract of each region with `ROW_NUMBER()`.

## Excel case: affiliated customers sales dashboard

![Excel dashboard: monthly revenue by category](images/excel_dashboard.png)

Built in Google Sheets on February data (660 transactions) and six months of revenue by category: pivot tables, lookups, filtered sheets by segment, and charts.

- **Revenue grew 45% in six months** (27,400 € in September to 39,663 € in February), driven by food (+80%).
- **High tech fell to zero in February**, so the monthly growth now rests on two categories.
- **Customers who spend more time on the site spend more**: baskets average 83 € above 9 min 30 against 33 € under 4 min, and the correlation between time and basket is 0.67 in February.

![Basket amount by time spent on the site](images/excel_basket_vs_time.png)

**After delivery**: the line chart read its series one row too high, so its legend was shifted and high tech was not plotted, and the scatter plot had its axis titles swapped. Both charts are corrected in the captures above. The workbook itself is not published, because it contains the case study data.

## Skills

- Design a relational schema from flat files: keys, types, constraints, grain
- Write SQL from simple filters to joins, aggregations, CTEs and window functions
- Find data quality issues that queries hide: orphan rows, lost leading zeros, homonyms
- Make a load reconcilable: every source row is either loaded or rejected with a reason
- Replace confidential data with public reference data and a synthetic generator
- Build a spreadsheet dashboard with pivot tables and charts, and check what each chart actually plots

## Tech stack

| Tool | Use |
|---|---|
| SQLite, SQLite Studio | Database and query development |
| SQL | Schema, business questions, data quality checks |
| dbdiagram.io | Relational schema |
| Python, pandas, NumPy | Reference data build, synthetic data, load and query runner |
| Google Sheets, Excel | Sales dashboard |

## Repository structure

```
├── sql/
│   ├── 01_schema.sql               Tables, keys and constraints
│   ├── 02_business_questions.sql   The 12 questions, revised
│   ├── 03_data_quality_checks.sql  Checks run after each load
│   └── 04_going_further.sql        CTEs and window functions
├── scripts/
│   ├── build_reference_data.py     Communes from INSEE and La Poste files
│   ├── generate_synthetic_contracts.py
│   ├── build_database.py           Load with rejects and reconciliation
│   └── run_queries.py              Runs every query, writes results/
├── data/                           Public reference data and synthetic contracts
├── results/                        Query results on the synthetic data
├── images/                         Schema and dashboard captures
└── requirements.txt
```

## How to reproduce

```bash
python -m venv .venv && source .venv/bin/activate
pip install -r requirements.txt
python scripts/build_reference_data.py          # optional, data/communes.csv is included
python scripts/generate_synthetic_contracts.py  # optional, the file is included
python scripts/build_database.py                # creates home_insurance.db
python scripts/run_queries.py                   # writes results/*.md
```

The database can then be opened in SQLite Studio or with `sqlite3 home_insurance.db`.

## Limitations

- **Synthetic contracts**: they reproduce the schema and broad distributions, not the original results. Key results above come from the original data.
- **Reference year**: the commune list is the 2024 one. Communes merged since the original file was produced may not match, which the rejects table would show.
- **One postal code per commune** in the synthetic data, while large cities have several.
- **No time dimension**: the contract file has no start date, so the analysis is a snapshot.
- **Excel case**: six months of revenue and one month of transactions, so the time and basket link is a correlation on one month, not a trend.

## Privacy

The contract file contains street addresses. None of it is published: the addresses in this repository are generated from a short list of common street names, and no original row is used.

## Author

**Bader B.**, Data Analyst in training at OpenClassrooms · [bader.page](https://bader.page) · [LinkedIn](https://www.linkedin.com/in/bader-b-2340a13b6/)
