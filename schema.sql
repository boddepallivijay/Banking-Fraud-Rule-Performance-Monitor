DROP TABLE IF EXISTS transactions;
CREATE TABLE transactions(
  txn_id      INTEGER PRIMARY KEY,
  customer_id INTEGER,
  txn_time    TEXT,
  amount      REAL,
  channel     TEXT,
  mcc_cat     TEXT,
  is_fraud    INTEGER,
  rules       TEXT,
  decision    TEXT
);