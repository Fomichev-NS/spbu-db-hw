-- ЗАДАНИЕ 3, консоль 2:
-- Шаг 2: вставка и коммит во время READ COMMITTED (после шага 1 в Редакторе 1)
SET search_path TO university, public;
BEGIN;
INSERT INTO tx_demo(note) VALUES ('row_rc');
COMMIT;

-- Шаг 5: вставка и коммит во время REPEATABLE READ (после шага 4 в Редакторе 1)
BEGIN;
INSERT INTO tx_demo(note) VALUES ('row_rr');
COMMIT;