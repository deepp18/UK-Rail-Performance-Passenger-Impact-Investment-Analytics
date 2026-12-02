
USE UkRailAnalytics;
GO

UPDATE t
SET
    period_start = DATEFROMPARTS(
        TRY_CONVERT(INT, RIGHT(p.start_text, 4)),
        CASE LEFT(p.start_text, 3)
            WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
            WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
            WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
            WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
            WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
            WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
        END,
        1
    ),
    period_end = EOMONTH(
        DATEFROMPARTS(
            TRY_CONVERT(INT, RIGHT(p.end_text, 4)),
            CASE LEFT(p.end_text, 3)
                WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
                WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
                WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
                WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
                WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
                WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
            END,
            1
        )
    )
FROM dbo.[1223a] AS t
CROSS APPLY (
    SELECT
        LTRIM(RTRIM(LEFT(t.period, CHARINDEX(' to ', t.period) - 1))) AS start_text,
        LTRIM(RTRIM(SUBSTRING(
            t.period,
            CHARINDEX(' to ', t.period) + 4,
            LEN(t.period)
        ))) AS end_text
) AS p;
GO

SELECT period, period_start, period_end
FROM dbo.[1223a]
ORDER BY period_start;
GO


USE UkRailAnalytics;
GO

UPDATE t
SET
    period_start = DATEFROMPARTS(
        TRY_CONVERT(INT, RIGHT(p.start_text, 4)),
        CASE LEFT(p.start_text, 3)
            WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
            WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
            WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
            WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
            WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
            WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
        END,
        1
    ),
    period_end = EOMONTH(
        DATEFROMPARTS(
            TRY_CONVERT(INT, RIGHT(p.end_text, 4)),
            CASE LEFT(p.end_text, 3)
                WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
                WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
                WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
                WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
                WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
                WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
            END,
            1
        )
    )
FROM dbo.[1223b] AS t
CROSS APPLY (
    SELECT
        LTRIM(RTRIM(
            LEFT(t.period, CHARINDEX(' to ', t.period) - 1)
        )) + ' ' + RIGHT(t.period, 4) AS start_text,
        LTRIM(RTRIM(
            SUBSTRING(
                t.period,
                CHARINDEX(' to ', t.period) + 4,
                LEN(t.period)
            )
        )) AS end_text
) AS p
WHERE CHARINDEX(' to ', t.period) > 0;
GO

-- Verify the corrected dates
SELECT TOP (10)
    period,
    period_start,
    period_end
FROM dbo.[1223b]
ORDER BY period_start;
GO




USE UkRailAnalytics;
GO

-- ==========================================
-- FIX QUARTERLY DATES IN 3123 AND 3133
-- Handles labels such as:
-- Apr to Jun 2019
-- Jan to Mar 2026 [p]
-- ==========================================

-- 1. Fix table 3123
UPDATE t
SET
    period_start = DATEFROMPARTS(
        TRY_CONVERT(INT, p.report_year),
        m.start_month,
        1
    ),
    period_end = EOMONTH(
        DATEFROMPARTS(
            TRY_CONVERT(INT, p.report_year),
            m.end_month,
            1
        )
    )
FROM dbo.[3123] AS t
CROSS APPLY (
    SELECT REPLACE(
        LTRIM(RTRIM(t.time_period)),
        '[p]', ''
    ) AS clean_period
) AS c
CROSS APPLY (
    SELECT
        LEFT(c.clean_period, 3) AS start_month_text,
        SUBSTRING(
            c.clean_period,
            CHARINDEX(' to ', c.clean_period) + 4,
            3
        ) AS end_month_text,
        RIGHT(LTRIM(RTRIM(c.clean_period)), 4) AS report_year
) AS p
CROSS APPLY (
    SELECT
        CASE p.start_month_text
            WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
            WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
            WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
            WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
            WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
            WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
        END AS start_month,
        CASE p.end_month_text
            WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
            WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
            WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
            WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
            WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
            WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
        END AS end_month
) AS m
WHERE CHARINDEX(' to ', c.clean_period) > 0
  AND TRY_CONVERT(INT, p.report_year) IS NOT NULL
  AND m.start_month IS NOT NULL
  AND m.end_month IS NOT NULL;
GO


-- 2. Fix table 3133
UPDATE t
SET
    period_start = DATEFROMPARTS(
        TRY_CONVERT(INT, p.report_year),
        m.start_month,
        1
    ),
    period_end = EOMONTH(
        DATEFROMPARTS(
            TRY_CONVERT(INT, p.report_year),
            m.end_month,
            1
        )
    )
FROM dbo.[3133] AS t
CROSS APPLY (
    SELECT REPLACE(
        LTRIM(RTRIM(t.time_period)),
        '[p]', ''
    ) AS clean_period
) AS c
CROSS APPLY (
    SELECT
        LEFT(c.clean_period, 3) AS start_month_text,
        SUBSTRING(
            c.clean_period,
            CHARINDEX(' to ', c.clean_period) + 4,
            3
        ) AS end_month_text,
        RIGHT(LTRIM(RTRIM(c.clean_period)), 4) AS report_year
) AS p
CROSS APPLY (
    SELECT
        CASE p.start_month_text
            WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
            WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
            WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
            WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
            WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
            WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
        END AS start_month,
        CASE p.end_month_text
            WHEN 'Jan' THEN 1 WHEN 'Feb' THEN 2
            WHEN 'Mar' THEN 3 WHEN 'Apr' THEN 4
            WHEN 'May' THEN 5 WHEN 'Jun' THEN 6
            WHEN 'Jul' THEN 7 WHEN 'Aug' THEN 8
            WHEN 'Sep' THEN 9 WHEN 'Oct' THEN 10
            WHEN 'Nov' THEN 11 WHEN 'Dec' THEN 12
        END AS end_month
) AS m
WHERE CHARINDEX(' to ', c.clean_period) > 0
  AND TRY_CONVERT(INT, p.report_year) IS NOT NULL
  AND m.start_month IS NOT NULL
  AND m.end_month IS NOT NULL;
GO


-- 3. Verify both tables
SELECT TOP (10)
    time_period, period_start, period_end
FROM dbo.[3123]
ORDER BY period_start DESC;

SELECT TOP (10)
    time_period, period_start, period_end
FROM dbo.[3133]
ORDER BY period_start DESC;
GO


SELECT '3130a' AS table_name,
       period,
       period_no,
       COUNT(*) AS row_count
FROM dbo.[3130a]
GROUP BY period, period_no

UNION ALL

SELECT '3130b' AS table_name,
       period,
       period_no,
       COUNT(*) AS row_count
FROM dbo.[3130b]
GROUP BY period, period_no

ORDER BY table_name, period;

SELECT
    period,
    period_no,
    MIN(period_start) AS period_start,
    MAX(period_end) AS period_end
FROM dbo.[3130a]
GROUP BY period, period_no
ORDER BY MIN(period_start), period_no;

SELECT
    period,
    period_no,
    MIN(period_start) AS period_start,
    MAX(period_end) AS period_end
FROM dbo.[3130b]
GROUP BY period, period_no
ORDER BY MIN(period_start), period_no;

BEGIN TRANSACTION;

-- Fix 3130a
UPDATE dbo.[3130a]
SET
    period_no = TRY_CONVERT(INT, RIGHT(period, 2)),
    period_start = DATEADD(
        DAY,
        (TRY_CONVERT(INT, RIGHT(period, 2)) - 1) * 28,
        DATEFROMPARTS(
            TRY_CONVERT(INT, SUBSTRING(period, 5, 4)),
            4, 1
        )
    ),
    period_end = DATEADD(
        DAY, 27,
        DATEADD(
            DAY,
            (TRY_CONVERT(INT, RIGHT(period, 2)) - 1) * 28,
            DATEFROMPARTS(
                TRY_CONVERT(INT, SUBSTRING(period, 5, 4)),
                4, 1
            )
        )
    )
WHERE period LIKE 'Apr 2026 to Mar 2027 Period [0-9][0-9]';

-- Fix 3130b
UPDATE dbo.[3130b]
SET
    period_no = TRY_CONVERT(INT, RIGHT(period, 2)),
    period_start = DATEADD(
        DAY,
        (TRY_CONVERT(INT, RIGHT(period, 2)) - 1) * 28,
        DATEFROMPARTS(
            TRY_CONVERT(INT, SUBSTRING(period, 5, 4)),
            4, 1
        )
    ),
    period_end = DATEADD(
        DAY, 27,
        DATEADD(
            DAY,
            (TRY_CONVERT(INT, RIGHT(period, 2)) - 1) * 28,
            DATEFROMPARTS(
                TRY_CONVERT(INT, SUBSTRING(period, 5, 4)),
                4, 1
            )
        )
    )
WHERE period LIKE 'Apr 2026 to Mar 2027 Period [0-9][0-9]';

COMMIT TRANSACTION;

SELECT DISTINCT period, period_no
FROM dbo.[3130a]
WHERE period LIKE 'Apr 2026 to Mar 2027%'

UNION

SELECT DISTINCT period, period_no
FROM dbo.[3130b]
WHERE period LIKE 'Apr 2026 to Mar 2027%'

ORDER BY period_no;

SELECT
    period,
    period_no,
    MIN(period_start) AS period_start,
    MAX(period_end) AS period_end,
    COUNT(*) AS row_count
FROM dbo.[3184]
GROUP BY period, period_no
ORDER BY MIN(period_start), period_no;

BEGIN TRANSACTION;

UPDATE dbo.[3184]
SET
    period_start = DATEADD(
        DAY,
        (period_no - 1) * 28,
        DATEFROMPARTS(
            TRY_CONVERT(INT, SUBSTRING(period, 5, 4)),
            4, 1
        )
    ),
    period_end = DATEADD(
        DAY, 27,
        DATEADD(
            DAY,
            (period_no - 1) * 28,
            DATEFROMPARTS(
                TRY_CONVERT(INT, SUBSTRING(period, 5, 4)),
                4, 1
            )
        )
    )
WHERE period LIKE 'Apr [0-9][0-9][0-9][0-9] to Mar [0-9][0-9][0-9][0-9]%';

COMMIT TRANSACTION;

SELECT DISTINCT
    period,
    period_no,
    period_start,
    period_end
FROM dbo.[3184]
ORDER BY period_start, period_no;

SELECT DISTINCT
    time_period,
    period_start,
    period_end
FROM dbo.[4410a]
ORDER BY period_start;

BEGIN TRANSACTION;

-- Fix annual reporting dates
UPDATE dbo.[4410a]
SET
    period_start = DATEFROMPARTS(
        TRY_CONVERT(INT, SUBSTRING(time_period, 5, 4)),
        4, 1
    ),
    period_end = DATEFROMPARTS(
        TRY_CONVERT(INT, SUBSTRING(time_period, 17, 4)),
        3, 31
    );

-- Remove the [b] suffix from period labels
UPDATE dbo.[4410a]
SET time_period = REPLACE(time_period, ' [b]', '')
WHERE time_period LIKE '% [b]%';

COMMIT TRANSACTION;

SELECT DISTINCT
    time_period,
    period_start,
    period_no,
    period_end
FROM dbo.[4410b]
ORDER BY period_start;
BEGIN TRANSACTION;

UPDATE dbo.[4410b]
SET
    period_start = DATEADD(
        DAY,
        (period_no - 1) * 28,
        DATEFROMPARTS(
            TRY_CONVERT(INT, SUBSTRING(time_period, 5, 4)),
            4, 1
        )
    ),
    period_end = DATEADD(
        DAY,
        27,
        DATEADD(
            DAY,
            (period_no - 1) * 28,
            DATEFROMPARTS(
                TRY_CONVERT(INT, SUBSTRING(time_period, 5, 4)),
                4, 1
            )
        )
    )
WHERE time_period LIKE
    'Apr [0-9][0-9][0-9][0-9] to Mar [0-9][0-9][0-9][0-9] Period [0-9][0-9]';

COMMIT TRANSACTION;


USE UkRailAnalytics;
GO

SELECT
    '1223a' AS dataset,
    COUNT(*) AS total_rows,
    MIN(period_start) AS min_start,
    MAX(period_start) AS max_start,
    MIN(period_end) AS min_end,
    MAX(period_end) AS max_end,
    SUM(CASE
        WHEN period_start IS NULL
          OR period_end IS NULL
          OR period_start > period_end
        THEN 1 ELSE 0
    END) AS date_issues
FROM dbo.[1223a]

UNION ALL

SELECT '1223b', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[1223b]

UNION ALL

SELECT '3123', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3123]

UNION ALL

SELECT '3130a', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3130a]

UNION ALL

SELECT '3130b', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3130b]

UNION ALL

SELECT '3133', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3133]

UNION ALL

SELECT '3184', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[3184]

UNION ALL

SELECT '4410a', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[4410a]

UNION ALL

SELECT '4410b', COUNT(*), MIN(period_start), MAX(period_start),
       MIN(period_end), MAX(period_end),
       SUM(CASE WHEN period_start IS NULL OR period_end IS NULL
                  OR period_start > period_end THEN 1 ELSE 0 END)
FROM dbo.[4410b]

ORDER BY dataset;


SELECT
    time_period,
    period_no,
    period_start,
    period_end
FROM dbo.[4410b]
WHERE period_start IS NULL
   OR period_end IS NULL
   OR period_start > period_end
ORDER BY time_period, period_no;

BEGIN TRANSACTION;

UPDATE dbo.[4410b]
SET
    time_period = REPLACE(time_period, ' [b]', ''),
    period_start = DATEADD(
        DAY,
        (period_no - 1) * 28,
        DATEFROMPARTS(2022, 4, 1)
    ),
    period_end = DATEADD(
        DAY,
        27,
        DATEADD(
            DAY,
            (period_no - 1) * 28,
            DATEFROMPARTS(2022, 4, 1)
        )
    )
WHERE time_period = 'Apr 2022 to Mar 2023 Period 04 [b]';

COMMIT TRANSACTION;