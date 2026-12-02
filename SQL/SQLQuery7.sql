
USE UkRailAnalytics;
GO
Select * from dbo.[1223b]
-- 1. Overall passenger journeys by operator
SELECT
    operator_name,
    SUM(passenger_journeys_mn) AS total_journeys_mn,
    COUNT(*) AS quarters_recorded,
    CAST(AVG(passenger_journeys_mn) AS DECIMAL(12,3))
        AS avg_quarterly_journeys_mn
FROM dbo.[1223b]
GROUP BY operator_name
ORDER BY total_journeys_mn DESC;


-- 2. Operator share of total passenger journeys
WITH OperatorJourneys AS (
    SELECT
        operator_name,
        SUM(passenger_journeys_mn) AS journeys_mn
    FROM dbo.[1223b]
    GROUP BY operator_name
)
SELECT
    operator_name,
    journeys_mn,
    CAST(
        100.0 * journeys_mn /
        NULLIF(SUM(journeys_mn) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS passenger_journey_share_pct
FROM OperatorJourneys
ORDER BY passenger_journey_share_pct DESC;


-- 3. Quarterly passenger journey trends by operator
SELECT
    operator_name,
    period,
    period_start,
    period_end,
    passenger_journeys_mn
FROM dbo.[1223b]
ORDER BY operator_name, period_start;


-- 4. Biggest quarter-on-quarter increase or decrease
WITH JourneyTrends AS (
    SELECT
        operator_name,
        period,
        period_start,
        passenger_journeys_mn,
        LAG(passenger_journeys_mn) OVER (
            PARTITION BY operator_name
            ORDER BY period_start
        ) AS previous_quarter_journeys_mn
    FROM dbo.[1223b]
)
SELECT
    operator_name,
    period,
    period_start,
    previous_quarter_journeys_mn,
    passenger_journeys_mn AS current_quarter_journeys_mn,
    passenger_journeys_mn - previous_quarter_journeys_mn
        AS change_journeys_mn,
    
        100.0 * (passenger_journeys_mn - previous_quarter_journeys_mn)
        / NULLIF(previous_quarter_journeys_mn, 0)
    
    AS change_pct
FROM JourneyTrends
WHERE previous_quarter_journeys_mn IS NOT NULL
ORDER BY change_pct DESC;


-- 5. First versus latest available quarter by operator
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
    FROM dbo.[1223b]
),
F AS (
    SELECT
        operator_name,
        period AS first_period,
        passenger_journeys_mn AS first_journeys_mn
    FROM R
    WHERE first_row = 1
),
L AS (
    SELECT
        operator_name,
        period AS latest_period,
        passenger_journeys_mn AS latest_journeys_mn
    FROM R
    WHERE last_row = 1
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
    ) AS total_change_pct
FROM F
JOIN L ON F.operator_name = L.operator_name
ORDER BY total_change_pct DESC;


-- 6. Worst quarters for passenger demand across operators
SELECT TOP 20
    operator_name,
    period,
    period_start,
    passenger_journeys_mn
FROM dbo.[1223b]
ORDER BY passenger_journeys_mn ASC;


-- 7. Network-wide quarterly passenger demand
SELECT
    period,
    period_start,
    period_end,
    SUM(passenger_journeys_mn) AS network_journeys_mn
FROM dbo.[1223b]
GROUP BY period, period_start, period_end
ORDER BY period_start;
