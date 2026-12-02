
USE UkRailAnalytics;
GO

-- 1. Operator-station performance overview
SELECT
    operator_name,
    station_name,
    SUM(scheduled_stops) AS scheduled_stops,
    SUM(recorded_station_stops) AS recorded_stops,
    SUM(cancellations) AS total_cancellations,
    CAST(
        100.0 * SUM(cancellations) /
        NULLIF(SUM(scheduled_stops), 0)
        AS DECIMAL(10,2)
    ) AS cancellation_rate_pct,
    CAST(AVG(time_to_3) AS DECIMAL(10,2)) AS avg_time_to_3_pct
FROM dbo.[3130b]
GROUP BY operator_name, station_name
ORDER BY cancellation_rate_pct DESC;


-- 2. Worst 20 stations for each operator by cancellation rate
WITH StationPerformance AS (
    SELECT
        operator_name,
        station_name,
        SUM(scheduled_stops) AS scheduled_stops,
        SUM(cancellations) AS total_cancellations,
        CAST(
            100.0 * SUM(cancellations) /
            NULLIF(SUM(scheduled_stops), 0)
            AS DECIMAL(10,2)
        ) AS cancellation_rate_pct
    FROM dbo.[3130b]
    GROUP BY operator_name, station_name
    HAVING SUM(scheduled_stops) >= 1000
),
Ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY cancellation_rate_pct DESC
        ) AS station_rank
    FROM StationPerformance
)
SELECT *
FROM Ranked
WHERE station_rank <= 20
ORDER BY operator_name, station_rank;


-- 3. Stations with the highest cancellation counts for each operator
WITH StationTotals AS (
    SELECT
        operator_name,
        station_name,
        SUM(scheduled_stops) AS scheduled_stops,
        SUM(cancellations) AS total_cancellations,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY SUM(cancellations) DESC
        ) AS station_rank
    FROM dbo.[3130b]
    GROUP BY operator_name, station_name
)
SELECT
    operator_name,
    station_name,
    scheduled_stops,
    total_cancellations,
    station_rank
FROM StationTotals
WHERE station_rank <= 5
ORDER BY operator_name, station_rank;


-- 4. First versus latest cancellation rate
-- for every operator-station combination
WITH RankedPeriods AS (
    SELECT
        operator_name,
        station_name,
        period,
        period_start,
        scheduled_stops,
        cancellations,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name, station_name
            ORDER BY period_start ASC
        ) AS first_row,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name, station_name
            ORDER BY period_start DESC
        ) AS last_row
    FROM dbo.[3130b]
),
FirstPeriod AS (
    SELECT
        operator_name,
        station_name,
        period AS first_period,
        100.0 * cancellations /
            NULLIF(scheduled_stops, 0) AS first_rate_pct
    FROM RankedPeriods
    WHERE first_row = 1
),
LastPeriod AS (
    SELECT
        operator_name,
        station_name,
        period AS last_period,
        100.0 * cancellations /
            NULLIF(scheduled_stops, 0) AS last_rate_pct
    FROM RankedPeriods
    WHERE last_row = 1
)
SELECT
    f.operator_name,
    f.station_name,
    f.first_period,
    CAST(f.first_rate_pct AS DECIMAL(10,2)) AS first_rate_pct,
    l.last_period,
    CAST(l.last_rate_pct AS DECIMAL(10,2)) AS last_rate_pct,
    CAST(l.last_rate_pct - f.first_rate_pct
         AS DECIMAL(10,2)) AS change_percentage_points
FROM FirstPeriod f
JOIN LastPeriod l
    ON f.operator_name = l.operator_name
   AND f.station_name = l.station_name
ORDER BY change_percentage_points DESC;


-- 5. Worst station punctuality for each operator
SELECT
    operator_name,
    station_name,
    COUNT(time_to_3) AS periods_with_data,
    CAST(AVG(time_to_3) AS DECIMAL(10,2)) AS avg_time_to_3_pct,
    SUM(scheduled_stops) AS scheduled_stops
FROM dbo.[3130b]
GROUP BY operator_name, station_name
HAVING COUNT(time_to_3) > 0
   AND SUM(scheduled_stops) >= 1000
ORDER BY avg_time_to_3_pct ASC;


-- 6. Operators with the biggest cancellation-rate
-- difference across their stations
WITH StationRates AS (
    SELECT
        operator_name,
        station_name,
        100.0 * SUM(cancellations) /
            NULLIF(SUM(scheduled_stops), 0) AS cancellation_rate_pct,
        SUM(scheduled_stops) AS scheduled_stops
    FROM dbo.[3130b]
    GROUP BY operator_name, station_name
    HAVING SUM(scheduled_stops) >= 1000
)
SELECT
    operator_name,
    COUNT(*) AS stations_analysed,
    CAST(MIN(cancellation_rate_pct) AS DECIMAL(10,2))
        AS best_station_cancellation_rate_pct,
    CAST(MAX(cancellation_rate_pct) AS DECIMAL(10,2))
        AS worst_station_cancellation_rate_pct,
    CAST(
        MAX(cancellation_rate_pct) - MIN(cancellation_rate_pct)
        AS DECIMAL(10,2)
    ) AS station_performance_gap_pp
FROM StationRates
GROUP BY operator_name
ORDER BY station_performance_gap_pp DESC;
