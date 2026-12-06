-- =====================================================================
-- Лабораторна робота (MySQL), ВАРІАНТ 7
-- Розраховано на MySQL 8.0 (потрібен для WITH у запиті 9). На сервері не запускалось – перевірте у Workbench.
-- Перед виконанням оберіть потрібну БД:  USE Labor_SQL;   -- база з файлу bd.sql
-- =====================================================================


-- ---------------------------------------------------------------------
-- 1. БД «Кораблі». Назви головних кораблів із таблиці Ships (name, class),
--    за зростанням name.
--    Головний корабель – той, чия назва збігається з назвою класу.
-- ---------------------------------------------------------------------
SELECT name, class
FROM Ships
WHERE name = class
ORDER BY name ASC;


-- ---------------------------------------------------------------------
-- 2. БД «Аеропорт». Прізвища пасажирів (друге слово в name) на літеру 'С'.
--    У базі sql-ex імена записані латиницею, тому літера — 'S'.
--    (Якщо у вашій копії БД прізвища кирилицею – замініть літеру у LIKE (див. нижче).)
-- ---------------------------------------------------------------------
-- Прізвище = друге слово в name (буквально за умовою завдання).
SELECT SUBSTRING_INDEX(SUBSTRING_INDEX(TRIM(name), ' ', 2), ' ', -1) AS surname
FROM Passenger
WHERE SUBSTRING_INDEX(SUBSTRING_INDEX(TRIM(name), ' ', 2), ' ', -1) LIKE 'S%';

-- Якщо потрібна кирилична 'С' – замініть 'S%' на 'С%'.


-- ---------------------------------------------------------------------
-- 3. БД «Комп. фірма». Пари моделей ноутбуків з однаковими hd та ram.
--    Кожна пара – один раз; спочатку модель з більшим номером.
--    Умова l1.model > l2.model прибирає дублікати (A,B)/(B,A) та (A,A).
-- ---------------------------------------------------------------------
SELECT DISTINCT
       l1.model AS model_bigger,
       l2.model AS model_smaller,
       l1.hd,
       l1.ram
FROM Laptop l1
JOIN Laptop l2
  ON  l1.hd  = l2.hd
  AND l1.ram = l2.ram
  AND l1.model > l2.model;


-- ---------------------------------------------------------------------
-- 4. БД «Комп. фірма». Виробники, що випускають ПК, але не ноутбуки
--    (ключове слово ANY).  "maker = ANY (...)" рівнозначне IN,
--    а NOT перед ним дає "не випускає ноутбуків".
-- ---------------------------------------------------------------------
SELECT DISTINCT maker
FROM Product
WHERE type = 'PC'
  AND NOT maker = ANY (SELECT maker
                       FROM Product
                       WHERE type = 'Laptop');


-- ---------------------------------------------------------------------
-- 5. БД «Комп. фірма». Виробники принтерів, що випускають ПК
--    з найменшим об'ємом RAM.
-- ---------------------------------------------------------------------
SELECT DISTINCT maker
FROM Product
WHERE type = 'Printer'
  AND maker IN (SELECT p.maker
                FROM Product p
                JOIN PC ON PC.model = p.model
                WHERE PC.ram = (SELECT MIN(ram) FROM PC));


-- ---------------------------------------------------------------------
-- 6. БД «Аеропорт». Дані таблиці Trip з об'єднаними town_from та town_to
--    і коментарем виду 'from Rostov to Paris'.
-- ---------------------------------------------------------------------
SELECT trip_no,
       ID_comp,
       plane,
       CONCAT('from ', TRIM(town_from), ' to ', TRIM(town_to)) AS route,
       time_out,
       time_in
FROM Trip;


-- ---------------------------------------------------------------------
-- 7. БД «Комп. фірма». Моделі та ціни ПК, що дорожчі за найдешевший ноутбук.
-- ---------------------------------------------------------------------
SELECT model, price
FROM PC
WHERE price > (SELECT MIN(price) FROM Laptop);


-- ---------------------------------------------------------------------
-- 8. БД «Комп. фірма». Виробники ПК, у яких мінімальна швидкість ПК
--    не менша за 500 МГц. Вивести maker, мінімальну швидкість.
--    Мінімальна швидкість обчислюється підзапитом як обчислювальний стовпець.
-- ---------------------------------------------------------------------
SELECT t.maker, t.min_speed
FROM (
    SELECT DISTINCT
           p.maker,
           (SELECT MIN(pc.speed)
            FROM PC pc
            JOIN Product pp ON pp.model = pc.model
            WHERE pp.maker = p.maker) AS min_speed
    FROM Product p
    WHERE p.type = 'PC'
) AS t
WHERE t.min_speed >= 500;


-- ---------------------------------------------------------------------
-- 9. БД «Фірма прийому вторсировини». Лідер за сумою виплат між
--    Outcome (кілька разів на день) та Outcome_o (раз на день)
--    для кожної пари (point, date).
--
--    MySQL не має FULL OUTER JOIN, тому він емулюється як
--    LEFT JOIN ... UNION ... RIGHT JOIN.
--    Outcome спершу згортається до суми за (point, date).
--    `out` та `date` взято в зворотні лапки (OUT – зарезервоване слово).
-- ---------------------------------------------------------------------
WITH o AS (
    SELECT point, `date`, SUM(`out`) AS s
    FROM Outcome
    GROUP BY point, `date`
),
fj AS (
    SELECT o.point, o.`date`, o.s AS multi_sum, oo.`out` AS single_sum
    FROM o
    LEFT JOIN Outcome_o oo
           ON oo.point = o.point AND oo.`date` = o.`date`
    UNION
    SELECT oo.point, oo.`date`, o.s AS multi_sum, oo.`out` AS single_sum
    FROM o
    RIGHT JOIN Outcome_o oo
            ON oo.point = o.point AND oo.`date` = o.`date`
)
SELECT point,
       `date`,
       CASE
           WHEN single_sum IS NOT NULL
                AND (multi_sum IS NULL OR single_sum > multi_sum)
               THEN 'once a day'
           WHEN multi_sum IS NOT NULL
                AND (single_sum IS NULL OR multi_sum > single_sum)
               THEN 'more than once a day'
           ELSE 'both'
       END AS leader
FROM fj
ORDER BY point, `date`;


-- ---------------------------------------------------------------------
-- 10. БД «Комп. фірма». Середня ціна кожної моделі з усієї БД
--     (type, model, середня ціна). Використано UNION.
-- ---------------------------------------------------------------------
SELECT p.type, pc.model, AVG(pc.price) AS avg_price
FROM Product p
JOIN PC pc ON pc.model = p.model
GROUP BY p.type, pc.model

UNION

SELECT p.type, l.model, AVG(l.price) AS avg_price
FROM Product p
JOIN Laptop l ON l.model = p.model
GROUP BY p.type, l.model

UNION

SELECT p.type, pr.model, AVG(pr.price) AS avg_price
FROM Product p
JOIN Printer pr ON pr.model = p.model
GROUP BY p.type, pr.model

ORDER BY type, model;
