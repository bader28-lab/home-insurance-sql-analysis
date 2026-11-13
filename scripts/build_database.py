"""Build the SQLite database from the commune reference and a contract file.

Usage:
    python scripts/build_database.py [contracts.csv]

Without an argument, the synthetic contracts in data/ are loaded. Contracts whose
commune code matches no commune go to CONTRAT_REJETE instead of failing the load
or disappearing from the joins.
"""

import sqlite3
import sys
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
DATA = ROOT / "data"
DB_PATH = ROOT / "home_insurance.db"
TEXT_COLUMNS = {"Code_dep_code_commune": str, "Code_postal": str, "B_T_Q": str}


def main():
    contracts_path = Path(sys.argv[1]) if len(sys.argv) > 1 else DATA / "contrats_synthetiques.csv"

    communes = pd.read_csv(DATA / "communes.csv", dtype=str)
    contracts = pd.read_csv(contracts_path, dtype=TEXT_COLUMNS, keep_default_na=False, na_values={"Surface": [""]})
    contracts["B_T_Q"] = contracts["B_T_Q"].replace("", None)

    known = contracts["Code_dep_code_commune"].isin(communes["Code_dep_code_commune"])
    rejected = contracts.loc[~known, ["Contrat_ID", "Code_dep_code_commune", "Code_postal"]].assign(
        motif="Code commune absent du référentiel"
    )

    DB_PATH.unlink(missing_ok=True)
    with sqlite3.connect(DB_PATH) as con:
        con.executescript((ROOT / "sql" / "01_schema.sql").read_text())
        con.execute("PRAGMA foreign_keys = ON")
        communes.to_sql("COMMUNE", con, if_exists="append", index=False)
        contracts[known].to_sql("CONTRAT", con, if_exists="append", index=False)
        rejected.to_sql("CONTRAT_REJETE", con, if_exists="append", index=False)
        assert not con.execute("PRAGMA foreign_key_check").fetchall()

    print(f"{len(communes):,} communes, {known.sum():,} contracts loaded, {len(rejected):,} rejected")
    print(f"Database written to {DB_PATH.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
