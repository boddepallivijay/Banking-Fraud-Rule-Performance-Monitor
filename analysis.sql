-- Daily precision, recall, FPR
WITH base AS (
  SELECT DATE(txn_time) AS d,
         (rules IS NOT NULL AND rules <> '') AS flagged,
         is_fraud
  FROM transactions
),
agg AS (
  SELECT d,
         SUM(CASE WHEN flagged=1 AND is_fraud=1 THEN 1 ELSE 0 END) AS tp,
         SUM(CASE WHEN flagged=1 AND is_fraud=0 THEN 1 ELSE 0 END) AS fp,
         SUM(CASE WHEN flagged=0 AND is_fraud=1 THEN 1 ELSE 0 END) AS fn,
         SUM(CASE WHEN flagged=0 AND is_fraud=0 THEN 1 ELSE 0 END) AS tn
  FROM base GROUP BY d
)
SELECT d,
       ROUND(1.0*tp/NULLIF(tp+fp,0), 4) AS precision,
       ROUND(1.0*tp/NULLIF(tp+fn,0), 4) AS recall,
       ROUND(1.0*fp/NULLIF(fp+tn,0), 4) AS fpr
FROM agg
ORDER BY d;

-- Per-rule precision & recall (approx)
WITH rules_cte AS (
  SELECT
    CASE
      WHEN INSTR(rules,'RULE_A_VELOCITY')>0 THEN 'RULE_A_VELOCITY'
      WHEN INSTR(rules,'RULE_B_IP_MISMATCH')>0 THEN 'RULE_B_IP_MISMATCH'
      WHEN INSTR(rules,'RULE_C_MCC_RISK')>0 THEN 'RULE_C_MCC_RISK'
      WHEN INSTR(rules,'RULE_D_CHARGEBACK_HIST')>0 THEN 'RULE_D_CHARGEBACK_HIST'
      WHEN INSTR(rules,'RULE_E_HIGH_AMOUNT')>0 THEN 'RULE_E_HIGH_AMOUNT'
    END AS rule, is_fraud
  FROM transactions
  WHERE rules IS NOT NULL AND rules<>''
),
r_agg AS (
  SELECT rule,
         SUM(CASE WHEN is_fraud=1 THEN 1 ELSE 0 END) AS tp,
         SUM(CASE WHEN is_fraud=0 THEN 1 ELSE 0 END) AS fp
  FROM rules_cte
  GROUP BY rule
),
denoms AS (
  SELECT SUM(CASE WHEN is_fraud=1 THEN 1 ELSE 0 END) AS total_fraud FROM transactions
)
SELECT r.rule,
       ROUND(1.0*r.tp/NULLIF(r.tp+r.fp,0), 4) AS precision,
       ROUND(1.0*r.tp/(SELECT total_fraud FROM denoms), 4) AS recall_approx
FROM r_agg r
ORDER BY precision DESC;

-- Decision volumes and blocked amount
SELECT DATE(txn_time) AS d, decision,
       COUNT(*) AS txns,
       ROUND(SUM(amount),2) AS amount
FROM transactions
GROUP BY d, decision
ORDER BY d, decision;

-- Risky categories/channels by detected fraud (flagged fraud only)
WITH flagged AS (
  SELECT * FROM transactions WHERE (rules IS NOT NULL AND rules<>'')
)
SELECT channel, mcc_cat,
       COUNT(*) FILTER (WHERE is_fraud=1) AS detected_fraud_txns,
       ROUND(SUM(CASE WHEN is_fraud=1 THEN amount ELSE 0 END),2) AS detected_fraud_amount
FROM flagged
GROUP BY channel, mcc_cat
ORDER BY detected_fraud_txns DESC
LIMIT 10;