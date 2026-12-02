
USE UkRailAnalytics;
GO

-- 1. Overall annual compensation performance by operator
SELECT
    operator_name,
    COUNT(*) AS years_recorded,
    SUM(volume_of_claims_received_within_period) AS claims_received,
    SUM(volume_of_claims_approved_within_period) AS claims_approved,
    SUM(volume_of_claims_closed_within_period) AS claims_closed,
    CAST(
        100.0 * AVG(percentage_closed_within_20_working_days)
        AS DECIMAL(10,2)
    ) AS avg_closed_within_20_days_pct
FROM dbo.[4410a]
GROUP BY operator_name
ORDER BY claims_received DESC;


-- 2. Operators receiving the most compensation claims
SELECT TOP 20
    operator_name,
    SUM(volume_of_claims_received_within_period) AS claims_received,
    SUM(volume_of_claims_approved_within_period) AS claims_approved,
    SUM(volume_of_claims_closed_within_period) AS claims_closed
FROM dbo.[4410a]
GROUP BY operator_name
ORDER BY claims_received DESC;


-- 3. Lowest annual closure performance
SELECT
    operator_name,
    CAST(
        100.0 * AVG(percentage_closed_within_20_working_days)
        AS DECIMAL(10,2)
    ) AS avg_closed_within_20_days_pct,
    SUM(volume_of_claims_received_within_period) AS claims_received,
    SUM(volume_of_claims_closed_within_period) AS claims_closed
FROM dbo.[4410a]
GROUP BY operator_name
ORDER BY avg_closed_within_20_days_pct ASC;


-- 4. Year-on-year change in claims received
WITH AnnualClaims AS (
    SELECT
        operator_name,
        time_period,
        period_start,
        volume_of_claims_received_within_period,
        LAG(volume_of_claims_received_within_period) OVER (
            PARTITION BY operator_name
            ORDER BY period_start
        ) AS previous_year_claims
    FROM dbo.[4410a]
)
SELECT
    operator_name,
    time_period,
    previous_year_claims,
    volume_of_claims_received_within_period AS current_year_claims,
    volume_of_claims_received_within_period - previous_year_claims
        AS change_in_claims,
    CAST(
        100.0 * (
            volume_of_claims_received_within_period - previous_year_claims
        ) / NULLIF(previous_year_claims, 0)
        AS DECIMAL(10,2)
    ) AS change_pct
FROM AnnualClaims
WHERE previous_year_claims IS NOT NULL
ORDER BY change_pct DESC;


-- 5. First versus latest annual closure performance
WITH RankedPeriods AS (
    SELECT
        operator_name,
        time_period,
        period_start,
        percentage_closed_within_20_working_days,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start ASC
        ) AS first_row,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start DESC
        ) AS last_row
    FROM dbo.[4410a]
),
FirstPeriod AS (
    SELECT
        operator_name,
        time_period AS first_year,
        percentage_closed_within_20_working_days AS first_rate
    FROM RankedPeriods
    WHERE first_row = 1
),
LastPeriod AS (
    SELECT
        operator_name,
        time_period AS latest_year,
        percentage_closed_within_20_working_days AS latest_rate
    FROM RankedPeriods
    WHERE last_row = 1
)
SELECT
    f.operator_name,
    f.first_year,
    CAST(100.0 * f.first_rate AS DECIMAL(10,2))
        AS first_closed_within_20_days_pct,
    l.latest_year,
    CAST(100.0 * l.latest_rate AS DECIMAL(10,2))
        AS latest_closed_within_20_days_pct,
    CAST(100.0 * (l.latest_rate - f.first_rate)
         AS DECIMAL(10,2)) AS change_percentage_points
FROM FirstPeriod f
JOIN LastPeriod l
    ON f.operator_name = l.operator_name
ORDER BY change_percentage_points ASC;


-- 6. Annual claims received versus claims closed
SELECT
    operator_name,
    time_period,
    volume_of_claims_received_within_period AS claims_received,
    volume_of_claims_closed_within_period AS claims_closed,
    volume_of_claims_received_within_period
        - volume_of_claims_closed_within_period AS received_minus_closed
FROM dbo.[4410a]
ORDER BY period_start, operator_name;
