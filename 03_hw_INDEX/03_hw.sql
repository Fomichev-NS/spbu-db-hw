SET search_path TO university;

--ЗАДАНИЕ 1:
WITH course_percent_passed AS (
	SELECT 
	c.code,
	c.title,
	count(*) AS total, 
	count(*) FILTER (WHERE e.is_passed) AS passed,
	ROUND(100.0 * count(*) FILTER (WHERE e.is_passed) / NULLIF(count(*), 0), 2) AS passed_percent
	FROM courses c 
	JOIN enrollments e ON c.course_id = e.course_id
	GROUP BY c.code, c.title
	HAVING ROUND(
    100.0 * COUNT(*) FILTER (WHERE e.is_passed) / NULLIF(COUNT(*), 0),
    2
) < 60
)

SELECT * FROM course_percent_passed;

--ЗАДАНИЕ 2:
WITH course_enrollments_count AS ( 
SELECT 	
	e.semester,
	c.code AS course_code,
	count(*) AS enrollments_count,
	rank() over(PARTITION BY e.semester ORDER BY count(*) DESC) AS rnk
FROM courses c
JOIN enrollments e ON e.course_id = c.course_id 
GROUP BY e.semester, c.code 
)

SELECT * FROM course_enrollments_count cec LIMIT 100;

--ЗАДАНИЕ 3:
WITH strongest_students_of_department AS (
SELECT 
	  d.name AS department, 
	  s.first_name AS student_first_name,
	  s.last_name AS student_last_name,
	  s.gpa,
	  ROW_NUMBER() OVER (PARTITION BY d.name ORDER BY s.gpa DESC) AS rnk
FROM departments d
JOIN students s ON s.major_department_id = d.department_id 
)

SELECT * FROM strongest_students_of_department ssod
WHERE ssod.rnk <= 3;

--ЗАДАНИЕ 4:
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM enrollments
WHERE semester='Fall 2023' AND is_passed=false
ORDER BY course_id;


CREATE INDEX ON enrollments (semester, is_passed, course_id);
EXPLAIN (ANALYZE, Buffers)
SELECT * FROM enrollments
WHERE semester='Fall 2023' AND is_passed=false
ORDER BY course_id;

--ЗАДАНИЕ 5:
EXPLAIN (ANALYZE, buffers)
WITH course_perсent_passed AS (
	SELECT 
	c.code,
	c.title,
	count(*) AS total, 
	count(*) FILTER (WHERE e.is_passed) AS passed,
	ROUND(100.0 * count(*) FILTER (WHERE e.is_passed) / NULLIF(count(*), 0), 2) AS passed_percent
	FROM courses c 
	JOIN enrollments e ON c.course_id = e.course_id
	GROUP BY c.code, c.title
)

SELECT * FROM course_perсent_passed cpp
WHERE cpp.passed_percent < 60;

-- ОБЪЯСНЕНИЕ:

-- Explain показывает: что
-- выполняется
-- последовательное чтение (Seq Scan) таблиц courses и enrollments,
-- так как подходящих индексов или
-- использование индекса было бы менее эффективно 
-- (маленькие таблицы, например)

-- Дальше выполняется Hash Join.
-- Для одной из таблиц строится хеш-таблица,
-- затем строки второй таблицы быстро сопоставляются
-- по условию JOIN.

-- Затем выполняется HashAggregate.
-- он отвечает за выполнение GROUP BY:
-- группирует строки по code и title,
-- и вычисляет агрегатные функции COUNT(*)
-- и COUNT(*) FILTER (WHERE ...).

-- узкое место в этом запросе:
-- HashAggregate,
-- так как   здесь происходит
-- группировка всех строк и вычисление агрегатов.
