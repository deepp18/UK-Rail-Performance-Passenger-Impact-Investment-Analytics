use UkRailAnalytics 

Select * from dbo.[3133]


SELECT
    operator_name,
    COUNT(*) AS quarters_recorded,
    SUM(number_of_recorded_station_stops) AS total_recorded_stops,
    SUM(trains_arriving_within_59_seconds) AS trains_within_59_seconds,
    SUM(trains_arriving_within_3_minutes) AS trains_within_3_minutes,
    SUM(trains_arriving_within_15_minutes) AS trains_within_15_minutes,
    CAST(
        100.0 * SUM(trains_arriving_within_3_minutes)
        / NULLIF(SUM(number_of_recorded_station_stops), 0)
        AS DECIMAL(10,2)
    ) AS punctuality_3min_pct,
    CAST(
        100.0 * SUM(trains_arriving_within_15_minutes)
        / NULLIF(SUM(number_of_recorded_station_stops), 0)
        AS DECIMAL(10,2)
    ) AS punctuality_15min_pct
FROM dbo.[3133]
GROUP BY operator_name
ORDER BY punctuality_3min_pct ASC;



SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = '3133'
ORDER BY ORDINAL_POSITION;

UPDATE dbo.[3133]
SET
    trains_arriving_within_15_minutes =
        ROUND(trains_arriving_within_15_minutes, 2),
      trains_arriving_within_3_minutes=
        ROUND(trains_arriving_within_3_minutes, 2),
          trains_arriving_within_59_seconds =
        ROUND(trains_arriving_within_59_seconds, 2)

EXEC sp_rename
    'dbo.[3133].trains_arriving_within_15_minutes',
    'trains_arriving_within_15_mins_perc',
    'COLUMN';

EXEC sp_rename
    'dbo.[3133].trains_arriving_within_3_minutes',
    'trains_arriving_within_3_mins_perc',
    'COLUMN';

EXEC sp_rename
    'dbo.[3133].trains_arriving_within_59_seconds',
    'trains_arriving_within_59_secs_perc',
    'COLUMN';





SELECT
    operator_name,
    COUNT(*) AS quarters_recorded,

    CAST(AVG(trains_arriving_within_59_secs_perc)
        AS DECIMAL(10,2)) AS avg_within_59_secs_pct,

    CAST(AVG(trains_arriving_within_3_mins_perc)
        AS DECIMAL(10,2)) AS avg_within_3_mins_pct,

    CAST(AVG(trains_arriving_within_15_mins_perc)
        AS DECIMAL(10,2)) AS avg_within_15_mins_pct,

    CAST(100.0 - AVG(trains_arriving_within_15_mins_perc)
        AS DECIMAL(10,2)) AS not_within_15_mins_pct

FROM dbo.[3133]
GROUP BY operator_name
ORDER BY not_within_15_mins_pct DESC;


SELECT TOP 20
    
    time_period,

sum(
    CAST(
        100.0 - trains_arriving_within_15_mins_perc
        AS DECIMAL(10,2)
    )) AS not_within_15_mins_pct
FROM dbo.[3133]

group by time_period
ORDER BY not_within_15_mins_pct DESC;


SELECT
    time_period,
    operator_name,
    trains_arriving_within_15_mins_perc AS punctuality_pct,
    CAST(
        100.0 - trains_arriving_within_15_mins_perc
        AS DECIMAL(10,2)
    ) AS not_within_15_mins_pct
FROM dbo.[3133]
WHERE time_period IN ('Oct to Dec 2024', 'Apr to Jun 2024')
ORDER BY time_period, punctuality_pct ASC;


SELECT 
    YEAR(period_start) AS financial_year_start,
    YEAR(period_start) + 1 AS financial_year_end,
    operator_name,

    CAST(AVG(trains_arriving_within_15_mins_perc)
        AS DECIMAL(10,2)) AS avg_within_15_mins_pct,

    CAST(100.0 - AVG(trains_arriving_within_15_mins_perc)
        AS DECIMAL(10,2)) AS not_within_15_mins_pct,

    COUNT(*) AS quarters_recorded

FROM dbo.[3133]
GROUP BY
    YEAR(period_start),
    operator_name
ORDER BY
    financial_year_start,
    not_within_15_mins_pct DESC;



    
WITH Ranked AS (
    SELECT
        operator_name,
        period_start,
        trains_arriving_within_15_mins_perc,

        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start ASC
        ) AS first_row,

        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start DESC
        ) AS last_row

    FROM dbo.[3133]
)
SELECT
    first_data.operator_name,
    first_data.period_start AS earliest_period,
    first_data.trains_arriving_within_15_mins_perc
        AS earliest_punctuality_pct,
    last_data.period_start AS latest_period,
    last_data.trains_arriving_within_15_mins_perc
        AS latest_punctuality_pct,

    CAST(
        last_data.trains_arriving_within_15_mins_perc
        - first_data.trains_arriving_within_15_mins_perc
        AS DECIMAL(10,2)
    ) AS change_percentage_points

FROM Ranked AS first_data
JOIN Ranked AS last_data
    ON first_data.operator_name = last_data.operator_name
WHERE first_data.first_row = 1
  AND last_data.last_row = 1
ORDER BY change_percentage_points ASC;
