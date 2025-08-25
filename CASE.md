# Banking — Fraud Rule Performance Monitor (SQL • Python • Excel)
**Date:** 2025-08-25

## Business case
Risk Ops needs a daily monitor of **fraud-detection rule performance** to tune thresholds and reduce customer friction.
Track **precision**, **recall (detection rate)**, and **false-positive rate** overall and by rule. Show blocked amount
and high-risk channels/categories.

## Dataset
`data/transactions.csv` — synthetic 30-day card transactions:
- `txn_id`, `customer_id`, `txn_time`, `amount`, `channel` (`card_present`/`ecommerce`/`atm`),
  `mcc_cat` (merchant category), `is_fraud` (0/1), `rules` (comma-separated triggers), `decision` (`approve`/`review`/`block`).

## KPIs
- **Precision** = TP / (TP+FP) where positive = rules triggered
- **Recall (Detection Rate)** = TP / (TP+FN)
- **False Positive Rate** = FP / (FP+TN)
- **Blocked Amount** = sum(amount) where decision='block' (context)
- **Per-rule** precision/recall

## Deliverables
- **SQL** → `sql/schema.sql`, `sql/load.sql`, `sql/analysis.sql` (SQLite compatible)
- **Python** → `python/analysis.py` (saves charts in `python/outputs/`)
- **Excel** → `excel/workbook.xlsx` (Raw sample, Clean daily metrics, Dashboard chart)

## Expected outputs
- Line chart: **Daily precision & recall**
- Bar chart: **Precision by rule**
- Table: **Top risky categories/channels** by detected fraud
