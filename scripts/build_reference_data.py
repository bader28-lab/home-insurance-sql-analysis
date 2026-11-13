"""Build the commune reference table from public INSEE and La Poste files.

Sources (Licence Ouverte / Open Licence):
- INSEE, Code officiel géographique 2024: communes, departments, regions
- La Poste, Base officielle des codes postaux

Outputs:
- data/communes.csv      one row per commune (or municipal district for Paris, Lyon, Marseille)
- data/postal_codes.csv  one main postal code per commune, used by the synthetic data generator
"""

import io
import zipfile
from pathlib import Path
from urllib.request import urlopen

import pandas as pd

COG_URL = "https://www.insee.fr/fr/statistiques/fichier/7766585/cog_ensemble_2024_csv.zip"
LAPOSTE_URL = "https://data.laposte.fr/data-fair/api/v1/datasets/laposte-hexasmal/raw"
DATA = Path(__file__).resolve().parent.parent / "data"


def read_cog():
    with urlopen(COG_URL) as response:
        archive = zipfile.ZipFile(io.BytesIO(response.read()))

    def table(name):
        return pd.read_csv(archive.open(name), dtype=str)

    return (
        table("v_commune_2024.csv"),
        table("v_departement_2024.csv"),
        table("v_region_2024.csv"),
    )


def read_laposte():
    with urlopen(LAPOSTE_URL) as response:
        raw = response.read().decode("latin-1")
    postes = pd.read_csv(io.StringIO(raw), sep=";", dtype=str)
    postes.columns = ["code_commune", "nom_poste", "code_postal", "libelle", "ligne_5"]
    return postes


def main():
    communes, departements, regions = read_cog()
    postes = read_laposte()

    # Communes and municipal districts (arrondissements of Paris, Lyon, Marseille)
    communes = communes[communes["TYPECOM"].isin(["COM", "ARM"])].copy()
    # Districts have no department or region in the file: take the parent's
    parents = communes.set_index("COM")[["DEP", "REG"]]
    districts = communes["TYPECOM"] == "ARM"
    communes.loc[districts, "DEP"] = communes.loc[districts, "COMPARENT"].map(parents["DEP"])
    communes.loc[districts, "REG"] = communes.loc[districts, "COMPARENT"].map(parents["REG"])

    # La Poste names keep the article ("L ABERGEMENT CLEMENCIAT"), like the original file
    noms_poste = postes.drop_duplicates("code_commune").set_index("code_commune")["nom_poste"]
    communes["com_nom_maj_court"] = communes["COM"].map(noms_poste).fillna(communes["NCC"])

    reference = (
        communes.merge(departements[["DEP", "LIBELLE"]].rename(columns={"LIBELLE": "dep_nom"}), on="DEP")
        .merge(regions[["REG", "LIBELLE"]].rename(columns={"LIBELLE": "reg_nom"}), on="REG")
        .rename(columns={"COM": "Code_dep_code_commune", "REG": "reg_code", "DEP": "dep_code"})
    )
    reference = reference[
        ["Code_dep_code_commune", "reg_code", "reg_nom", "dep_code", "dep_nom", "com_nom_maj_court"]
    ].sort_values("Code_dep_code_commune")

    assert reference["Code_dep_code_commune"].is_unique
    assert reference["Code_dep_code_commune"].str.len().eq(5).all()
    reference.to_csv(DATA / "communes.csv", index=False)

    codes_postaux = (
        postes[postes["code_commune"].isin(reference["Code_dep_code_commune"])]
        .sort_values(["code_commune", "code_postal"])
        .drop_duplicates("code_commune")[["code_commune", "code_postal"]]
    )
    codes_postaux.to_csv(DATA / "postal_codes.csv", index=False)

    print(f"{len(reference):,} communes, {len(codes_postaux):,} with a postal code")


if __name__ == "__main__":
    main()
