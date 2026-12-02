
USE UkRailAnalytics;
GO


-- Create the period dimension
CREATE TABLE dbo.dim_period (
    period_id INT IDENTITY(1,1) PRIMARY KEY,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    duration_days INT NOT NULL,
    CONSTRAINT UQ_dim_period_dates
        UNIQUE (period_start, period_end)
);
GO

-- Insert unique reporting periods from all datasets
INSERT INTO dbo.dim_period (
    period_start,
    period_end,
    duration_days
)
SELECT DISTINCT
    period_start,
    period_end,
    DATEDIFF(DAY, period_start, period_end) + 1
FROM (
    SELECT period_start, period_end FROM dbo.[1223a]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[1223b]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[3123]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[3130a]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[3130b]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[3133]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[3184]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[4410a]
    UNION ALL
    SELECT period_start, period_end FROM dbo.[4410b]
) AS all_periods
WHERE period_start IS NOT NULL
  AND period_end IS NOT NULL
  AND period_start <= period_end;
GO

-- View the dimension
SELECT *
FROM dbo.dim_period
ORDER BY period_start, period_end;
GO


SELECT
    COUNT(*) AS total_periods,
    COUNT(DISTINCT period_id) AS unique_period_ids,
    MIN(period_start) AS earliest_period,
    MAX(period_end) AS latest_period
FROM dbo.dim_period;

SELECT TOP (20) *
FROM dbo.dim_period
ORDER BY period_start, period_end;




SELECT '1223a' AS table_name,
       MIN(period_start) AS earliest_start,
       MAX(period_end) AS latest_end
FROM dbo.[1223a]

UNION ALL
SELECT '1223b', MIN(period_start), MAX(period_end)
FROM dbo.[1223b]

UNION ALL
SELECT '3123', MIN(period_start), MAX(period_end)
FROM dbo.[3123]

UNION ALL
SELECT '3130a', MIN(period_start), MAX(period_end)
FROM dbo.[3130a]

UNION ALL
SELECT '3130b', MIN(period_start), MAX(period_end)
FROM dbo.[3130b]

UNION ALL
SELECT '3133', MIN(period_start), MAX(period_end)
FROM dbo.[3133]

UNION ALL
SELECT '3184', MIN(period_start), MAX(period_end)
FROM dbo.[3184]

UNION ALL
SELECT '4410a', MIN(period_start), MAX(period_end)
FROM dbo.[4410a]

UNION ALL
SELECT '4410b', MIN(period_start), MAX(period_end)
FROM dbo.[4410b];


SELECT TOP (10)
    period,
    period_start,
    period_end
FROM dbo.[1223a]
ORDER BY period_start;