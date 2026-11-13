"""Generate a synthetic home insurance contract file with the schema of the original data.

The original contracts cannot be shared. This script draws fictional contracts from
rounded distributions (region mix, contract types, surfaces, prices) so that every
query in sql/ runs end to end. It also reproduces, on purpose, the two data quality
issues found in the original file: overseas contracts keyed by postal code instead of
commune code, and a contract with a surface of 0.

Results computed on this file are illustrative only.
"""

from pathlib import Path

import numpy as np
import pandas as pd

SEED = 42
N_CONTRACTS = 30_000
FIRST_ID = 100_601
DATA = Path(__file__).resolve().parent.parent / "data"

# Share of contracts by region code, rounded from the original data
REGION_MIX = {
    "11": 0.47, "93": 0.11, "84": 0.10, "75": 0.07, "76": 0.05, "52": 0.04,
    "32": 0.04, "53": 0.03, "28": 0.03, "44": 0.025, "24": 0.02, "27": 0.01,
    "94": 0.008, "02": 0.0025, "03": 0.0012, "04": 0.0006,
}

# Large cities get most of the contracts of their region
CITY_WEIGHT = 400
# Paris districts and inner suburbs: many cities in a small region, so a lower weight each
WEIGHT_OVERRIDES = {**{f"751{i:02d}": 40 for i in range(1, 21)}, "92012": 15, "92026": 30}
CITIES = (
    [f"751{i:02d}" for i in range(1, 21)]
    + [f"132{i:02d}" for i in range(1, 17)]
    + [f"6938{i}" for i in range(1, 10)]
    + ["06088", "33063", "44109", "38185", "31555", "83137", "92026", "92012",
       "59350", "35238", "34172", "67482", "97209", "97302", "97411"]
)

STREET_TYPES = ["RUE", "AV", "BD", "CHE", "IMP", "ALL", "PL", "RTE"]
STREET_NAMES = [
    "DE LA REPUBLIQUE", "DU MOULIN", "DES ECOLES", "DE LA GARE", "VICTOR HUGO",
    "JEAN JAURES", "DES LILAS", "DU CHATEAU", "PASTEUR", "DES TILLEULS",
    "DU STADE", "DE L EGLISE", "GAMBETTA", "DES ROSES", "DU PORT", "CENTRALE",
]
VALUE_BANDS = ["0-25000", "25000-50000", "50000-100000", "100000+"]


def pick_communes(rng, communes, n):
    weights = np.where(communes["Code_dep_code_commune"].isin(CITIES), CITY_WEIGHT, 1.0)
    weights = np.where(communes["Code_dep_code_commune"].isin(list(WEIGHT_OVERRIDES)),
                       communes["Code_dep_code_commune"].map(WEIGHT_OVERRIDES), weights)
    communes = communes.assign(weight=weights)
    regions = rng.choice(list(REGION_MIX), size=n, p=np.array(list(REGION_MIX.values())) / sum(REGION_MIX.values()))
    picked = []
    for region, count in zip(*np.unique(regions, return_counts=True)):
        pool = communes[communes["reg_code"] == region]
        idx = rng.choice(len(pool), size=count, p=pool["weight"] / pool["weight"].sum())
        picked.append(pool.iloc[idx])
    return pd.concat(picked).sample(frac=1, random_state=SEED).reset_index(drop=True)


def main():
    rng = np.random.default_rng(SEED)
    communes = pd.read_csv(DATA / "communes.csv", dtype=str)
    postal = pd.read_csv(DATA / "postal_codes.csv", dtype=str).set_index("code_commune")["code_postal"]
    contracts = pick_communes(rng, communes, N_CONTRACTS)
    n = len(contracts)

    is_paris = contracts["dep_code"].eq("75")
    house_share = np.where(contracts["reg_code"].eq("11"), 0.03, 0.15)
    type_local = np.where(rng.random(n) < house_share, "Maison", "Appartement")
    surface = np.where(
        type_local == "Maison",
        rng.lognormal(np.log(85), 0.35, n),
        rng.lognormal(np.log(50), 0.45, n),
    ).round().clip(9, 800).astype(int)

    formule = rng.choice(["Classique", "Integral"], size=n, p=[0.505, 0.495])
    type_contrat = rng.choice(
        ["Residence principale", "Residence secondaire", "Mise en location"], size=n, p=[0.845, 0.078, 0.077]
    )
    occupation = np.where(type_contrat == "Mise en location", "Proprietaire",
                          rng.choice(["Proprietaire", "Locataire"], size=n, p=[0.68, 0.32]))

    band_index = np.clip((surface / 95 + rng.normal(0, 0.35, n)).astype(int), 0, 3)
    band_index = np.where(rng.random(n) < 0.04, np.minimum(band_index + 1, 3), band_index)
    band_index = np.where(rng.random(n) < 0.003, 3, band_index)
    valeur = np.array(VALUE_BANDS)[band_index]

    price = (5 + 0.13 * surface) * np.where(formule == "Integral", 1.25, 1.0)
    price *= np.where(is_paris, 2.6, np.where(contracts["reg_code"].eq("11"), 1.2, 1.0))
    price *= rng.lognormal(0, 0.2, n)
    price = price.round().clip(8, 450)

    df = pd.DataFrame({
        "Contrat_ID": np.arange(FIRST_ID, FIRST_ID + n),
        "No_voie": rng.integers(1, 400, n),
        "B_T_Q": np.where(rng.random(n) < 0.04, rng.choice(["B", "T", "A"], n), ""),
        "Type_de_voie": rng.choice(STREET_TYPES, n, p=[0.55, 0.15, 0.08, 0.06, 0.05, 0.05, 0.03, 0.03]),
        "Voie": rng.choice(STREET_NAMES, n),
        "Code_dep_code_commune": contracts["Code_dep_code_commune"],
        "Code_postal": contracts["Code_dep_code_commune"].map(postal).fillna(contracts["dep_code"].str.ljust(5, "0")),
        "Surface": surface,
        "Type_local": type_local,
        "Occupation": occupation,
        "Type_contrat": type_contrat,
        "Formule": formule,
        "Valeur_declaree_biens": valeur,
        "Prix_cotisation_mensuel": price,
    })

    # Data quality issues observed in the original file
    reunion = df.index[df["Code_dep_code_commune"].str.startswith("974")][:9]
    if len(reunion) < 9:
        reunion = df.sample(9, random_state=SEED).index
    df.loc[reunion, "Code_dep_code_commune"] = rng.choice(["97460", "97434", "97470"], len(reunion))
    df.loc[reunion, "Code_postal"] = df.loc[reunion, "Code_dep_code_commune"]
    df.loc[df.sample(1, random_state=SEED + 1).index, "Surface"] = 0

    df.to_csv(DATA / "contrats_synthetiques.csv", index=False)
    print(f"{len(df):,} synthetic contracts written")


if __name__ == "__main__":
    main()
