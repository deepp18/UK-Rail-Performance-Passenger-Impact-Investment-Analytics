use UkRailAnalytics

Select * from dbo.[3130a] where station_name = 'conon bridge'

SELECT
    station_name,
    SUM(scheduled_stops) AS total_scheduled_stops,
    SUM(recorded_station_stops) AS total_recorded_stops,
    SUM(cancellations) AS total_cancellations,
    CAST(
        100.0 * SUM(cancellations)
        / NULLIF(SUM(scheduled_stops), 0)
        AS DECIMAL(10,2)
    ) AS cancellation_rate_pct,
    CAST(
        100.0 * SUM(recorded_station_stops)
        / NULLIF(SUM(scheduled_stops), 0)
        AS DECIMAL(10,2)
    ) AS recorded_stop_rate_pct
FROM dbo.[3130a] where station_name = 'leeds'
GROUP BY station_name 
HAVING SUM(scheduled_stops) > 0
ORDER BY cancellation_rate_pct DESC;


SELECT TOP 40
    station_name,
    SUM(scheduled_stops) AS scheduled_stops,
    SUM(cancellations) AS total_cancellations,
    CAST(
        100.0 * SUM(cancellations)
        / NULLIF(SUM(scheduled_stops), 0)
        AS DECIMAL(10,2)
    ) AS cancellation_rate_pct
FROM dbo.[3130a]
GROUP BY station_name
ORDER BY total_cancellations asc ;



SELECT TOP 20
    station_name,
    SUM(scheduled_stops) AS scheduled_stops,
    SUM(recorded_station_stops) AS recorded_stops,
    CAST(
        100.0 * SUM(recorded_station_stops)
        / NULLIF(SUM(scheduled_stops), 0)
        AS DECIMAL(10,2)
    ) AS recorded_stop_rate_pct
FROM dbo.[3130a]
GROUP BY station_name
HAVING SUM(scheduled_stops) >= 1000
ORDER BY recorded_stop_rate_pct ASC;




WITH RankedPeriods AS (
    SELECT
        station_name,
        period,
        period_start,
        scheduled_stops,
        cancellations,
        ROW_NUMBER() OVER (
            PARTITION BY station_name
            ORDER BY period_start ASC
        ) AS first_period,
        ROW_NUMBER() OVER (
            PARTITION BY station_name
            ORDER BY period_start DESC
        ) AS last_period
    FROM dbo.[3130a]
),
FirstPeriod AS (
    SELECT
        station_name,
        period AS first_period_label,
        period_start AS first_period_start,
        CAST(
            100.0 * cancellations
            / NULLIF(scheduled_stops, 0)
            AS DECIMAL(10,2)
        ) AS first_cancellation_rate_pct
    FROM RankedPeriods
    WHERE first_period = 1
),
LastPeriod AS (
    SELECT
        station_name,
        period AS last_period_label,
        period_start AS last_period_start,
        CAST(
            100.0 * cancellations
            / NULLIF(scheduled_stops, 0)
            AS DECIMAL(10,2)
        ) AS last_cancellation_rate_pct
    FROM RankedPeriods
    WHERE last_period = 1
)
SELECT
    f.station_name,
    f.first_period_label,
    f.first_cancellation_rate_pct,
    l.last_period_label,
    l.last_cancellation_rate_pct,
    CAST(
        l.last_cancellation_rate_pct - f.first_cancellation_rate_pct
        AS DECIMAL(10,2)
    ) AS change_percentage_points,
    CASE
        WHEN l.last_cancellation_rate_pct > f.first_cancellation_rate_pct
            THEN 'Deteriorated'
        WHEN l.last_cancellation_rate_pct < f.first_cancellation_rate_pct
            THEN 'Improved'
        ELSE 'Unchanged'
    END AS performance_change
FROM FirstPeriod f
JOIN LastPeriod l
    ON f.station_name = l.station_name
ORDER BY change_percentage_points DESC;





SELECT
    station_name,
    COUNT(time_to_3) AS periods_with_data,
    CAST(AVG(time_to_3) AS DECIMAL(10,2)) AS avg_time_to_3,
    MIN(time_to_3) AS best_time_to_3,
    MAX(time_to_3) AS worst_time_to_3
FROM dbo.[3130a]
GROUP BY station_name
HAVING COUNT(time_to_3) > 0
ORDER BY avg_time_to_3 desc;


