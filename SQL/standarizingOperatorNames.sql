
USE UkRailAnalytics;
GO

BEGIN TRANSACTION;

-- ==========================================
-- 1. STANDARDISE GTR / THAMESLINK NAMES
-- ==========================================

UPDATE dbo.[1223a]
SET operator_name = 'greater thameslink railway'
WHERE LOWER(LTRIM(RTRIM(operator_name))) = 'govia thameslink railway';

UPDATE dbo.[1223b]
SET operator_name = 'greater thameslink railway'
WHERE LOWER(LTRIM(RTRIM(operator_name))) = 'govia thameslink railway';

UPDATE dbo.[3123]
SET operator_name = 'greater thameslink railway'
WHERE LOWER(LTRIM(RTRIM(operator_name))) = 'govia thameslink railway';

UPDATE dbo.[3133]
SET operator_name = 'greater thameslink railway'
WHERE LOWER(LTRIM(RTRIM(operator_name))) = 'govia thameslink railway';

UPDATE dbo.[4410a]
SET operator_name = 'greater thameslink railway'
WHERE LOWER(LTRIM(RTRIM(operator_name))) = 'govia thameslink railway';

UPDATE dbo.[4410b]
SET operator_name = 'greater thameslink railway'
WHERE LOWER(LTRIM(RTRIM(operator_name))) = 'govia thameslink railway';

UPDATE dbo.[3130b]
SET operator_name = 'greater thameslink railway'
WHERE LOWER(LTRIM(RTRIM(operator_name))) =
    'great northern, thameslink, southern and gatwick express (gtr)';


-- ==========================================
-- 2. STANDARDISE LUMO NAME
-- ==========================================

UPDATE dbo.[1223a]
SET operator_name = 'lumo (east coast)'
WHERE LOWER(REPLACE(LTRIM(RTRIM(operator_name)), ' ', '')) =
    'lumoeastcoast';

UPDATE dbo.[1223b]
SET operator_name = 'lumo (east coast)'
WHERE LOWER(REPLACE(LTRIM(RTRIM(operator_name)), ' ', '')) =
    'lumoeastcoast';


-- ==========================================
-- 3. REMOVE AGGREGATE ROWS
-- ==========================================
-- These are not individual operators.
-- This deletes them from the fact tables.

DELETE FROM dbo.[3123]
WHERE LOWER(LTRIM(RTRIM(operator_name))) IN (
    'england and wales',
    'great britain',
    'scotland'
);

DELETE FROM dbo.[3133]
WHERE LOWER(LTRIM(RTRIM(operator_name))) IN (
    'england and wales',
    'great britain',
    'scotland'
);


-- ==========================================
-- 4. REMOVE NULL / BLANK OPERATORS FROM DIMENSION INPUT
-- ==========================================
-- Missing operator rows are not deleted from fact tables.


-- ==========================================
-- 5. RECREATE DIM_OPERATOR
-- ==========================================

IF OBJECT_ID('dbo.dim_operator', 'U') IS NOT NULL
    DROP TABLE dbo.dim_operator;

CREATE TABLE dbo.dim_operator (
    operator_id INT IDENTITY(1,1) PRIMARY KEY,
    operator_name NVARCHAR(150) NOT NULL UNIQUE
);

INSERT INTO dbo.dim_operator (operator_name)
SELECT DISTINCT cleaned_operator_name
FROM (
    SELECT LOWER(LTRIM(RTRIM(operator_name))) AS cleaned_operator_name
    FROM dbo.[1223a]

    UNION ALL
    SELECT LOWER(LTRIM(RTRIM(operator_name)))
    FROM dbo.[1223b]

    UNION ALL
    SELECT LOWER(LTRIM(RTRIM(operator_name)))
    FROM dbo.[3123]

    UNION ALL
    SELECT LOWER(LTRIM(RTRIM(operator_name)))
    FROM dbo.[3130b]

    UNION ALL
    SELECT LOWER(LTRIM(RTRIM(operator_name)))
    FROM dbo.[3133]

    UNION ALL
    SELECT LOWER(LTRIM(RTRIM(operator_name)))
    FROM dbo.[3184]

    UNION ALL
    SELECT LOWER(LTRIM(RTRIM(operator_name)))
    FROM dbo.[4410a]

    UNION ALL
    SELECT LOWER(LTRIM(RTRIM(operator_name)))
    FROM dbo.[4410b]
) AS all_operators
WHERE cleaned_operator_name IS NOT NULL
  AND cleaned_operator_name <> ''
  AND cleaned_operator_name NOT IN (
      'england and wales',
      'great britain',
      'scotland'
  );

COMMIT TRANSACTION;
GO


-- ==========================================
-- 6. VALIDATE FINAL OPERATOR DIMENSION
-- ==========================================

SELECT operator_id, operator_name
FROM dbo.dim_operator
ORDER BY operator_name;

SELECT COUNT(*) AS total_operators
FROM dbo.dim_operator;
GO

SELECT
    COUNT(*) AS total_operators,
    COUNT(DISTINCT operator_name) AS unique_operators
FROM dbo.dim_operator;