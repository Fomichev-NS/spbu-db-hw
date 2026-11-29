-- ЗАДАНИЕ 3, консоль 1:
-- Шаг 1: подготовка и старт READ COMMITTED
SET search_path TO university, public;
BEGIN ISOLATION LEVEL READ COMMITTED;
SELECT COUNT(*) AS rc_before FROM tx_demo;

-- Шаг 3: повторное чтение в READ COMMITTED (после шага 2 в Редакторе 2)
SELECT COUNT(*) AS rc_after FROM tx_demo;
COMMIT;

-- Шаг 4: старт REPEATABLE READ
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) AS rr_before FROM tx_demo;

-- Шаг 6а: чтение ДО COMMIT в REPEATABLE READ (после шага 5 в Редакторе 2)
SELECT COUNT(*) AS rr_inside FROM tx_demo;
COMMIT;

-- Шаг 6б: чтение ПОСЛЕ COMMIT в REPEATABLE READ
SELECT COUNT(*) AS rr_after FROM tx_demo;