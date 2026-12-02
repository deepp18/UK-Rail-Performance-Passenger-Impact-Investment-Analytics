USE UkRailAnalytics;
GO

CREATE TABLE dbo.dim_period (
    period_key INT IDENTITY(1,1) PRIMARY KEY,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    period_type VARCHAR(20) NOT NULL
);
GO

INSERT INTO dbo.dim_period (
    period_start,
    period_end,
    period_type
)
SELECT DISTINCT
    period_start,
    period_end,
    period_type
FROM (
    SELECT period_start, period_end, 'Annual' AS period_type
    FROM dbo.[1223a]

    UNION ALL

    SELECT period_start, period_end, 'Quarterly'
    FROM dbo.[1223b]

    UNION ALL

    SELECT period_start, period_end, 'Quarterly'
    FROM dbo.[3123]

    UNION ALL

    SELECT period_start, period_end, 'Four-weekly'
    FROM dbo.[3130a]

    UNION ALL

    SELECT period_start, period_end, 'Four-weekly'
    FROM dbo.[3130b]

    UNION ALL

    SELECT period_start, period_end, 'Quarterly'
    FROM dbo.[3133]

    UNION ALL

    SELECT period_start, period_end, 'Four-weekly'
    FROM dbo.[3184]

    UNION ALL

    SELECT period_start, period_end, 'Annual'
    FROM dbo.[4410a]

    UNION ALL

    SELECT period_start, period_end, 'Four-weekly'
    FROM dbo.[4410b]
) AS periods
WHERE period_start IS NOT NULL
  AND period_end IS NOT NULL
  AND period_start <= period_end;
GO


Select* from dim_period