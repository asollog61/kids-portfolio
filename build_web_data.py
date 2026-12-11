"""Shrink the price workbook into small Parquet files for the web app.

The Kids Portfolio app only needs the AdjClose sheet and a few Metadata
columns from prices_dividends_adjusted.xlsx; app.py derives drawdown and
volatility from AdjClose (they match the workbook's sheets exactly). Committing the full ~85 MB workbook every night bloated
the GitHub repo, so Push_Updates.bat runs this first and only the Parquet
files in data/web/ are committed. The workbook itself is git-ignored.
"""
from pathlib import Path
import sys

import pandas as pd

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "data" / "prices_dividends_adjusted.xlsx"
OUT = ROOT / "data" / "web"

PRICE_SHEETS = {"AdjClose": "adjclose"}
META_COLS = ["Symbol", "info.shortName", "info.longName", "info.sector"]


def main() -> int:
    if not SRC.exists():
        print(f"[build_web_data] {SRC.name} not found - skipping (existing Parquet kept).")
        return 0
    OUT.mkdir(parents=True, exist_ok=True)
    sheets = pd.read_excel(SRC, sheet_name=list(PRICE_SHEETS) + ["Metadata"])

    for sheet, name in PRICE_SHEETS.items():
        df = sheets[sheet]
        df.columns = [str(c) for c in df.columns]
        df.to_parquet(OUT / f"{name}.parquet", index=False, compression="zstd")

    meta = sheets["Metadata"]
    meta = meta[[c for c in META_COLS if c in meta.columns]].astype("string")
    meta.to_parquet(OUT / "metadata.parquet", index=False, compression="zstd")

    keep = {f"{n}.parquet" for n in PRICE_SHEETS.values()} | {"metadata.parquet"}
    for f in OUT.glob("*.parquet"):
        if f.name not in keep:
            f.unlink(missing_ok=True)

    for f in sorted(OUT.glob("*.parquet")):
        print(f"[build_web_data] {f.name}: {f.stat().st_size / 1e6:.2f} MB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
