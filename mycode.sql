#Male employees with net salary ≥ 8000, sorted by descending seniority
SELECT 
    e.EMPLOYEE_NUMBER,
    e.FIRST_NAME || ' ' || e.LAST_NAME AS "First Name and Last Name",
    FLOOR(MONTHS_BETWEEN(CURRENT_DATE, e.BIRTH_DATE) / 12) AS Age,
    FLOOR(MONTHS_BETWEEN(CURRENT_DATE, e.HIRE_DATE) / 12) AS Seniority
FROM EMPLOYEES e
WHERE e.SALARY + COALESCE(e.COMMISSION, 0) >= 8000
  AND e.TITLE = 'Mr'          -- most common way "male" is encoded in this kind of exercise
  -- OR e.TITLE IN ('Mr', 'Monsieur') depending on the data
ORDER BY Seniority DESC;


#Products matching all five conditions
SELECT 
    p.PRODUCT_REF,
    p.PRODUCT_NAME,
    p.SUPPLIER_NUMBER,
    p.UNITS_ON_ORDER,
    p.UNIT_PRICE
FROM PRODUCTS p
WHERE p.QUANTITY LIKE '%bottle%'              -- C1
  AND SUBSTR(p.PRODUCT_NAME, 3, 1) IN ('t', 'T')   -- C2
  AND p.SUPPLIER_NUMBER IN (1, 2, 3)           -- C3
  AND p.UNIT_PRICE BETWEEN 70 AND 200          -- C4
  AND p.UNITS_ON_ORDER IS NOT NULL             -- C5
ORDER BY p.PRODUCT_REF;


#Customers in the same region as supplier 1 (country + city + last 3 digits of postal code) — with one subquery
SELECT 
    o.ORDER_NUMBER,
    CASE 
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 0     AND 2000   THEN 0
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 2001  AND 10000  THEN 5
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 10001 AND 40000  THEN 10
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 40001 AND 80000  THEN 15
        ELSE 20
    END AS "new discount rate (%)",
    CASE 
        WHEN o.ORDER_NUMBER BETWEEN 10000 AND 10999 
            THEN 'apply old discount rate'
        ELSE 'apply new discount rate'
    END AS "discount rate application note"
FROM ORDERS o
JOIN ORDER_DETAILS od ON o.ORDER_NUMBER = od.ORDER_NUMBER
WHERE o.ORDER_NUMBER BETWEEN 10998 AND 11003
GROUP BY o.ORDER_NUMBER
ORDER BY o.ORDER_NUMBER;


#New discount policy + application note for orders 10998–11003
SELECT 
    o.ORDER_NUMBER,
    CASE 
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 0     AND 2000   THEN 0
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 2001  AND 10000  THEN 5
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 10001 AND 40000  THEN 10
        WHEN SUM(od.UNIT_PRICE * od.QUANTITY) BETWEEN 40001 AND 80000  THEN 15
        ELSE 20
    END AS "new discount rate (%)",
    CASE 
        WHEN o.ORDER_NUMBER BETWEEN 10000 AND 10999 
            THEN 'apply old discount rate'
        ELSE 'apply new discount rate'
    END AS "discount rate application note"
FROM ORDERS o
JOIN ORDER_DETAILS od ON o.ORDER_NUMBER = od.ORDER_NUMBER
WHERE o.ORDER_NUMBER BETWEEN 10998 AND 11003
GROUP BY o.ORDER_NUMBER
ORDER BY o.ORDER_NUMBER;


#Suppliers of breverage Products
SELECT DISTINCT 
    s.SUPPLIER_NUMBER,
    s.COMPANY,
    s.ADDRESS,
    s.PHONE
FROM SUPPLIERS s
JOIN PRODUCTS p ON s.SUPPLIER_NUMBER = p.SUPPLIER_NUMBER
JOIN CATEGORIES c ON p.CATEGORY_CODE = c.CATEGORY_CODE
WHERE c.CATEGORY_NAME = 'Beverages'          -- assuming English names
   OR c.CATEGORY_NAME = 'Boissons';          -- in case of French names


#Customers from Berlin who ordered ≤ 1 dessert product
SQL
SELECT DISTINCT c.CUSTOMER_CODE
FROM CUSTOMERS c
LEFT JOIN ORDERS o ON c.CUSTOMER_CODE = o.CUSTOMER_CODE
LEFT JOIN ORDER_DETAILS od ON o.ORDER_NUMBER = od.ORDER_NUMBER
LEFT JOIN PRODUCTS p ON od.PRODUCT_REF = p.PRODUCT_REF
LEFT JOIN CATEGORIES cat ON p.CATEGORY_CODE = cat.CATEGORY_CODE
WHERE c.CITY = 'Berlin'
GROUP BY c.CUSTOMER_CODE
HAVING COUNT(CASE WHEN cat.CATEGORY_NAME = 'Desserts' THEN 1 END) <= 1;


#Customers from France — total amount of Monday orders in April 1998 (including 0)
SELECT 
    c.CUSTOMER_CODE,
    c.COMPANY,
    c.PHONE,
    COALESCE(SUM(od.UNIT_PRICE * od.QUANTITY * (1 - od.DISCOUNT)), 0) AS total_amount,
    c.COUNTRY
FROM CUSTOMERS c
LEFT JOIN ORDERS o 
    ON c.CUSTOMER_CODE = o.CUSTOMER_CODE
    AND o.ORDER_DATE BETWEEN DATE '1998-04-01' AND DATE '1998-04-30'
    AND EXTRACT(DOW FROM o.ORDER_DATE) = 1           -- 1 = Monday (most DBs)
LEFT JOIN ORDER_DETAILS od ON o.ORDER_NUMBER = od.ORDER_NUMBER
WHERE c.COUNTRY = 'France'
GROUP BY c.CUSTOMER_CODE, c.COMPANY, c.PHONE, c.COUNTRY
ORDER BY c.CUSTOMER_CODE;


#Customers who ordered all Products
SELECT 
    c.CUSTOMER_CODE,
    c.COMPANY,
    c.PHONE
FROM CUSTOMERS c
WHERE NOT EXISTS (
    SELECT p.PRODUCT_REF
    FROM PRODUCTS p
    WHERE NOT EXISTS (
        SELECT 1
        FROM ORDERS o
        JOIN ORDER_DETAILS od ON o.ORDER_NUMBER = od.ORDER_NUMBER
        WHERE o.CUSTOMER_CODE = c.CUSTOMER_CODE
          AND od.PRODUCT_REF = p.PRODUCT_REF
    )
);


#Number of orders per French Customers
SELECT 
    c.CUSTOMER_CODE,
    COUNT(o.ORDER_NUMBER) AS "number of orders"
FROM CUSTOMERS c
LEFT JOIN ORDERS o ON c.CUSTOMER_CODE = o.CUSTOMER_CODE
WHERE c.COUNTRY = 'France'
GROUP BY c.CUSTOMER_CODE
ORDER BY c.CUSTOMER_CODE;


#Orders in 1996, 1997 and difference
SELECT 
    COUNT(CASE WHEN EXTRACT(YEAR FROM ORDER_DATE) = 1996 THEN 1 END) AS "orders in 1996",
    COUNT(CASE WHEN EXTRACT(YEAR FROM ORDER_DATE) = 1997 THEN 1 END) AS "orders in 1997",
    COUNT(CASE WHEN EXTRACT(YEAR FROM ORDER_DATE) = 1997 THEN 1 END) -
    COUNT(CASE WHEN EXTRACT(YEAR FROM ORDER_DATE) = 1996 THEN 1 END) AS Difference
FROM ORDERS;

