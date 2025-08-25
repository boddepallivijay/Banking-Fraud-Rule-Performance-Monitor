import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("../data/transactions.csv", parse_dates=["txn_time"])
df["date"] = df["txn_time"].dt.date
df["flagged"] = df["rules"].fillna("").str.len()>0

daily = df.groupby("date").apply(
    lambda g: pd.Series({
        "tp": ((g["flagged"]) & (g["is_fraud"]==1)).sum(),
        "fp": ((g["flagged"]) & (g["is_fraud"]==0)).sum(),
        "fn": ((~g["flagged"]) & (g["is_fraud"]==1)).sum(),
        "tn": ((~g["flagged"]) & (g["is_fraud"]==0)).sum()
    })
).reset_index()

daily["precision"] = daily["tp"]/(daily["tp"]+daily["fp"])
daily["recall"] = daily["tp"]/(daily["tp"]+daily["fn"])

plt.figure()
plt.plot(daily["date"], daily["precision"])
plt.plot(daily["date"], daily["recall"])
plt.title("Daily Precision & Recall")
plt.xlabel("Date"); plt.ylabel("Rate")
plt.tight_layout(); plt.savefig("outputs/daily_precision_recall.png")

rules_df = df[df["flagged"]].copy()
rules_df = rules_df.assign(rule=rules_df["rules"].str.split(",")).explode("rule")
r = rules_df.groupby("rule").apply(lambda g: pd.Series({
    "tp": (g["is_fraud"]==1).sum(),
    "fp": (g["is_fraud"]==0).sum()
})).reset_index()
r["precision"] = r["tp"]/(r["tp"]+r["fp"])

plt.figure()
plt.bar(r["rule"], r["precision"])
plt.title("Precision by Rule")
plt.xlabel("Rule"); plt.ylabel("Precision")
plt.tight_layout(); plt.savefig("outputs/precision_by_rule.png")

print("Charts saved to python/outputs/.")
