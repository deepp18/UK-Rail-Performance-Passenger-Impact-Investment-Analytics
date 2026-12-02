
USE UkRailAnalytics;
GO

-- 1. Overall compensation performance by operator
SELECT
    operator_name,
    COUNT(*) AS periods_recorded,
    SUM(volume_of_claims_received_within_period) AS claims_received,
    SUM(volume_of_claims_approved_within_period) AS claims_approved,
    SUM(volume_of_claims_closed_within_period) AS claims_closed,
    CAST(
        100.0 * AVG(percentage_closed_within_20_working_days)
        AS DECIMAL(10,2)
    ) AS avg_closed_within_20_days_pct
FROM dbo.[4410b]
GROUP BY operator_name
ORDER BY claims_received DESC;


-- 2. Operators with the highest claim volumes
SELECT TOP 20
    operator_name,
    SUM(volume_of_claims_received_within_period) AS claims_received,
    SUM(volume_of_claims_approved_within_period) AS claims_approved,
    SUM(volume_of_claims_closed_within_period) AS claims_closed
FROM dbo.[4410b]
GROUP BY operator_name
ORDER BY claims_received DESC;


-- 3. Lowest percentage of claims closed within 20 working days
SELECT
    operator_name,
    CAST(
        100.0 * AVG(percentage_closed_within_20_working_days)
        AS DECIMAL(10,2)
    ) AS avg_closed_within_20_days_pct,
    SUM(volume_of_claims_received_within_period) AS claims_received,
    SUM(volume_of_claims_closed_within_period) AS claims_closed
FROM dbo.[4410b]
GROUP BY operator_name
ORDER BY avg_closed_within_20_days_pct ASC;


-- 4. Compensation trends by operator and four-week period
SELECT
    operator_name,
    period,
    period_start,
    period_end,
    volume_of_claims_received_within_period,
    volume_of_claims_approved_within_period,
    volume_of_claims_closed_within_period,
    CAST(
        100.0 * percentage_closed_within_20_working_days
        AS DECIMAL(10,2)
    ) AS closed_within_20_days_pct
FROM dbo.[4410b]
ORDER BY operator_name, period_start;


-- 5. Biggest increase in claims received between consecutive periods
WITH ClaimsTrend AS (
    SELECT
        operator_name,
        period,
        period_start,
        volume_of_claims_received_within_period,
        LAG(volume_of_claims_received_within_period) OVER (
            PARTITION BY operator_name
            ORDER BY period_start
        ) AS previous_period_claims
    FROM dbo.[4410b]
)
SELECT TOP 20
    operator_name,
    period,
    previous_period_claims,
    volume_of_claims_received_within_period AS current_period_claims,
    volume_of_claims_received_within_period - previous_period_claims
        AS change_in_claims
FROM ClaimsTrend
WHERE previous_period_claims IS NOT NULL
ORDER BY change_in_claims DESC;


-- 6. First versus latest recorded closure performance
WITH RankedPeriods AS (
    SELECT
        operator_name,
        period,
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
    FROM dbo.[4410b]
),
FirstPeriod AS (
    SELECT
        operator_name,
        period AS first_period,
        percentage_closed_within_20_working_days AS first_rate
    FROM RankedPeriods
    WHERE first_row = 1
),
LastPeriod AS (
    SELECT
        operator_name,
        period AS latest_period,
        percentage_closed_within_20_working_days AS latest_rate
    FROM RankedPeriods
    WHERE last_row = 1
)
SELECT
    f.operator_name,
    f.first_period,
    CAST(100.0 * f.first_rate AS DECIMAL(10,2))
        AS first_closed_within_20_days_pct,
    l.latest_period,
    CAST(100.0 * l.latest_rate AS DECIMAL(10,2))
        AS latest_closed_within_20_days_pct,
    CAST(100.0 * (l.latest_rate - f.first_rate)
         AS DECIMAL(10,2)) AS change_percentage_points
FROM FirstPeriod f
JOIN LastPeriod l
    ON f.operator_name = l.operator_name
ORDER BY change_percentage_points ASC;


-- 7. Difference between claims received and closed
-- Indicates whether the period's flow favours a growing backlog.
SELECT
    operator_name,
    SUM(volume_of_claims_received_within_period) AS claims_received,
    SUM(volume_of_claims_closed_within_period) AS claims_closed,
    SUM(volume_of_claims_received_within_period)
        - SUM(volume_of_claims_closed_within_period)
        AS received_minus_closed
FROM dbo.[4410b]
GROUP BY operator_name
ORDER BY received_minus_closed DESC;
