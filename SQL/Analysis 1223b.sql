
USE UkRailAnalytics;
GO

-- 1. Total annual passenger journeys by operator
SELECT
    operator_name,
    SUM(passenger_journeys_mn) AS total_journeys_mn,
    COUNT(*) AS years_recorded,
    CAST(AVG(passenger_journeys_mn) AS DECIMAL(12,3))
        AS avg_annual_journeys_mn
FROM dbo.[1223a]
GROUP BY operator_name
ORDER BY total_journeys_mn DESC;


-- 2. Operator share of total passenger journeys
-- 2. Operator share of total passenger journeys
WITH OperatorJourneys AS (
    SELECT
        operator_name,
        SUM(CAST(passenger_journeys_mn AS FLOAT)) AS journeys_mn
    FROM dbo.[1223a]
    GROUP BY operator_name
)
SELECT
    operator_name,
    journeys_mn,
    CAST(
        100.0 * journeys_mn /
        NULLIF(SUM(journeys_mn) OVER (), 0.0)
        AS DECIMAL(10,4)
    ) AS journey_share_pct
FROM OperatorJourneys
ORDER BY journey_share_pct DESC;


-- 3. Year-on-year passenger journey growth
WITH AnnualTrends AS (
    SELECT
        operator_name,
        period,
        period_start,
        passenger_journeys_mn,
        LAG(passenger_journeys_mn) OVER (
            PARTITION BY operator_name
            ORDER BY period_start
        ) AS previous_year_journeys_mn
    FROM dbo.[1223a]
)
SELECT
    operator_name,
    period,
    passenger_journeys_mn AS current_year_journeys_mn,
    previous_year_journeys_mn,
    passenger_journeys_mn - previous_year_journeys_mn
        AS change_journeys_mn,
    
        100.0 * (passenger_journeys_mn - previous_year_journeys_mn)
        / NULLIF(previous_year_journeys_mn, 0)
      AS yoy_growth_pct
FROM AnnualTrends
WHERE previous_year_journeys_mn IS NOT NULL
ORDER BY yoy_growth_pct DESC;


-- 4. First versus latest annual journeys by operator
WITH R AS (
    SELECT
        operator_name,
        period,
        period_start,
        passenger_journeys_mn,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start ASC
        ) AS first_row,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start DESC
        ) AS last_row
    FROM dbo.[1223a]
),
F AS (
    SELECT operator_name,
           period AS first_period,
           passenger_journeys_mn AS first_journeys_mn
    FROM R WHERE first_row = 1
),
L AS (
    SELECT operator_name,
           period AS latest_period,
           passenger_journeys_mn AS latest_journeys_mn
    FROM R WHERE last_row = 1
)
SELECT
    F.operator_name,
    F.first_period,
    F.first_journeys_mn,
    L.latest_period,
    L.latest_journeys_mn,
    L.latest_journeys_mn - F.first_journeys_mn
        AS change_journeys_mn,
    CAST(
        100.0 * (L.latest_journeys_mn - F.first_journeys_mn)
        / NULLIF(F.first_journeys_mn, 0)
        AS DECIMAL(10,2)
    ) AS total_growth_pct
FROM F
JOIN L ON F.operator_name = L.operator_name
ORDER BY total_growth_pct DESC;


-- 5. Biggest annual passenger journey declines
WITH AnnualTrends AS (
    SELECT
        operator_name,
        period,
        period_start,
        passenger_journeys_mn,
        LAG(passenger_journeys_mn) OVER (
            PARTITION BY operator_name
            ORDER BY period_start
        ) AS previous_year_journeys_mn
    FROM dbo.[1223a]
)
SELECT TOP 20
    operator_name,
    period,
    passenger_journeys_mn,
    previous_year_journeys_mn,
    passenger_journeys_mn - previous_year_journeys_mn
        AS change_journeys_mn
FROM AnnualTrends
WHERE previous_year_journeys_mn IS NOT NULL
ORDER BY change_journeys_mn ASC;


-- 6. Overall annual network passenger demand
SELECT
    period,
    period_start,
    period_end,
    SUM(passenger_journeys_mn) AS network_journeys_mn
FROM dbo.[1223a]
GROUP BY period, period_start, period_end
ORDER BY period_start;
