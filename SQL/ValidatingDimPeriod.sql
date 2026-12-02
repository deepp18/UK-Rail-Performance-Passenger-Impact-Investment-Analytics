USE UkRailAnalytics;
GO

-- 1. Count periods by reporting frequency
SELECT
    period_type,
    COUNT(*) AS total_periods,
    MIN(period_start) AS earliest_start,
    MAX(period_end) AS latest_end
FROM dbo.dim_period
GROUP BY period_type
ORDER BY period_type;

-- 2. Check duplicate date ranges within each frequency
SELECT
    period_type,
    period_start,
    period_end,
    COUNT(*) AS duplicate_count
FROM dbo.dim_period
GROUP BY period_type, period_start, period_end
HAVING COUNT(*) > 1;

-- 3. Check missing or invalid dates
SELECT *
FROM dbo.dim_period
WHERE period_start IS NULL
   OR period_end IS NULL
   OR period_start > period_end;

-- 4. Inspect the table
SELECT TOP 20 *
FROM dbo.dim_period
ORDER BY period_start, period_end;


USE UkRailAnalytics;
GO

SELECT '1223a' AS dataset, COUNT(*) AS total_rows,
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END) AS date_issues
FROM dbo.[1223a]
UNION ALL
SELECT '1223b', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[1223b]
UNION ALL
SELECT '3123', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3123]
UNION ALL
SELECT '3130a', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3130a]
UNION ALL
SELECT '3130b', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3130b]
UNION ALL
SELECT '3133', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3133]
UNION ALL
SELECT '3184', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3184]
UNION ALL
SELECT '4410a', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[4410a]
UNION ALL
SELECT '4410b', COUNT(*),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[4410b]
ORDER BY dataset;


USE UkRailAnalytics;
GO

-- Check dim_operator
SELECT TOP 10 *
FROM dbo.dim_operator;

-- Inspect the columns in all tables
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (
      'dim_operator',
      'dim_period',
      '1223a',
      '1223b',
      '3123',
      '3130a',
      '3130b',
      '3133',
      '3184',
      '4410a',
      '4410b'
  )
ORDER BY
    TABLE_NAME,
    ORDINAL_POSITION;





USE UkRailAnalytics;
GO

WITH source_operators AS (
    SELECT '1223a' AS source_table, operator_name FROM dbo.[1223a]
    UNION ALL
    SELECT '1223b', operator_name FROM dbo.[1223b]
    UNION ALL
    SELECT '3123', operator_name FROM dbo.[3123]
    UNION ALL
    SELECT '3130b', operator_name FROM dbo.[3130b]
    UNION ALL
    SELECT '3133', operator_name FROM dbo.[3133]
    UNION ALL
    SELECT '3184', operator_name FROM dbo.[3184]
    UNION ALL
    SELECT '4410a', operator_name FROM dbo.[4410a]
    UNION ALL
    SELECT '4410b', operator_name FROM dbo.[4410b]
)
SELECT DISTINCT
    s.source_table,
    s.operator_name AS source_operator
FROM source_operators AS s
LEFT JOIN dbo.dim_operator AS d
    ON LOWER(LTRIM(RTRIM(s.operator_name)))
     = LOWER(LTRIM(RTRIM(d.operator_name)))
WHERE s.operator_name IS NOT NULL
  AND d.operator_id IS NULL
ORDER BY s.source_table, s.operator_name;


USE UkRailAnalytics;
GO

WITH source_periods AS (
    SELECT '1223a' AS source_table, period_start, period_end
    FROM dbo.[1223a]

    UNION ALL
    SELECT '1223b', period_start, period_end
    FROM dbo.[1223b]

    UNION ALL
    SELECT '3123', period_start, period_end
    FROM dbo.[3123]

    UNION ALL
    SELECT '3130a', period_start, period_end
    FROM dbo.[3130a]

    UNION ALL
    SELECT '3130b', period_start, period_end
    FROM dbo.[3130b]

    UNION ALL
    SELECT '3133', period_start, period_end
    FROM dbo.[3133]

    UNION ALL
    SELECT '3184', period_start, period_end
    FROM dbo.[3184]

    UNION ALL
    SELECT '4410a', period_start, period_end
    FROM dbo.[4410a]

    UNION ALL
    SELECT '4410b', period_start, period_end
    FROM dbo.[4410b]
)
SELECT DISTINCT
    s.source_table,
    s.period_start,
    s.period_end
FROM source_periods AS s
LEFT JOIN dbo.dim_period AS d
    ON s.period_start = d.period_start
   AND s.period_end = d.period_end
WHERE d.period_key IS NULL
ORDER BY s.source_table, s.period_start;