SET search_path TO university, public;

DROP TABLE IF EXISTS tx_accounts;
CREATE TABLE tx_accounts (
    account_id   INT PRIMARY KEY,
    owner_name   TEXT NOT NULL,
    balance      NUMERIC(12,2) NOT NULL CHECK (balance >= 0),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

INSERT INTO tx_accounts (account_id, owner_name, balance) VALUES
(1, 'Alice', 1000.00),
(2, 'Bob',    250.00),
(3, 'Carol',  500.00);

DROP TABLE IF EXISTS tx_demo;
CREATE TABLE tx_demo (
    id   SERIAL PRIMARY KEY,
    note TEXT NOT NULL
);

--ЗАДАНИЕ 1:
BEGIN;
SELECT * FROM tx_accounts WHERE account_id = 1 FOR UPDATE;

UPDATE tx_accounts SET balance = balance - 200 WHERE account_id = 1;
UPDATE tx_accounts SET balance = balance + 200 WHERE account_id = 2;
COMMIT;
ROLLBACK;
SELECT * FROM tx_accounts ORDER BY account_id;

--ЗАДАНИЕ 2:
SET search_path TO university, public;

BEGIN;
    UPDATE tx_accounts SET balance = balance + 10 WHERE account_id = 1;

    SAVEPOINT sp1;

    UPDATE tx_accounts SET balance = balance - 100000 WHERE account_id = 2;

    ROLLBACK TO SAVEPOINT sp1;

COMMIT;

SELECT * FROM tx_accounts ORDER BY account_id;