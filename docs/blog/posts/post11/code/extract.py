"""Optional: recreate the archived input from statsmodels 0.14.4."""
from pathlib import Path
from statsmodels.datasets import macrodata

data = macrodata.load_pandas().data
cols = ["year", "quarter", "realgdp", "cpi", "tbilrate"]
data.loc[data.year <= 2007, cols].to_csv(
    Path(__file__).resolve().parents[1] / "data" / "macro.csv", index=False
)
