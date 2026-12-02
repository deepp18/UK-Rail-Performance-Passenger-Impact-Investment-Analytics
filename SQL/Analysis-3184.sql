
USE UkRailAnalytics;
GO

/* =========================================================
   1. OVERALL DELAY PERFORMANCE BY OPERATOR
   ========================================================= */

SELECT
    operator_name,
    COUNT(*) AS periods_recorded,
    SUM(total_delay_minutes) AS total_delay_minutes,
    AVG(total_delay_minutes) AS avg_delay_minutes_per_period
FROM dbo.[3184]
GROUP BY operator_name
ORDER BY total_delay_minutes DESC;


/* =========================================================
   2. TOTAL DELAY MINUTES BY CAUSE ACROSS THE NETWORK
   ========================================================= */

WITH Causes AS (
    SELECT
        v.cause,
        SUM(v.delay_minutes) AS total_delay_minutes
    FROM dbo.[3184]
    CROSS APPLY (VALUES
        ('External TOC', nr_on_toc_external),
        ('Network management / other', nr_on_toc_network_management_other),
        ('Non-track assets', nr_on_toc_non_track_assets),
        ('Severe weather', nr_on_toc_severe_weather),
        ('Track', nr_on_toc_track),
        ('Own fleet', toc_on_self_fleet),
        ('Own operations', toc_on_self_operations),
        ('Own stations', toc_on_self_stations),
        ('Own TOC other', toc_on_self_toc_other),
        ('Own train crew', toc_on_self_traincrew),
        ('Other operator fleet', toc_on_toc_fleet),
        ('Other operator operations', toc_on_toc_operations),
        ('Other operator stations', toc_on_toc_stations),
        ('Other operator TOC other', toc_on_toc_toc_other),
        ('Other operator train crew', toc_on_toc_traincrew)
    ) v(cause, delay_minutes)
    GROUP BY v.cause
)
SELECT
    cause,
    total_delay_minutes,
    CAST(
        100.0 * total_delay_minutes /
        NULLIF(SUM(total_delay_minutes) OVER (), 0)
        AS DECIMAL(10,2)
    ) AS network_delay_share_pct
FROM Causes
ORDER BY total_delay_minutes DESC;


/* =========================================================
   3. BIGGEST DELAY CAUSE FOR EACH OPERATOR
   ========================================================= */

WITH CauseTotals AS (
    SELECT
        operator_name,
        v.cause,
        SUM(v.delay_minutes) AS delay_minutes
    FROM dbo.[3184]
    CROSS APPLY (VALUES
        ('External TOC', nr_on_toc_external),
        ('Network management / other', nr_on_toc_network_management_other),
        ('Non-track assets', nr_on_toc_non_track_assets),
        ('Severe weather', nr_on_toc_severe_weather),
        ('Track', nr_on_toc_track),
        ('Own fleet', toc_on_self_fleet),
        ('Own operations', toc_on_self_operations),
        ('Own stations', toc_on_self_stations),
        ('Own TOC other', toc_on_self_toc_other),
        ('Own train crew', toc_on_self_traincrew),
        ('Other operator fleet', toc_on_toc_fleet),
        ('Other operator operations', toc_on_toc_operations),
        ('Other operator stations', toc_on_toc_stations),
        ('Other operator TOC other', toc_on_toc_toc_other),
        ('Other operator train crew', toc_on_toc_traincrew)
    ) v(cause, delay_minutes)
    GROUP BY operator_name, v.cause
),
Ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY delay_minutes DESC
        ) AS cause_rank
    FROM CauseTotals
)
SELECT
    operator_name,
    cause AS biggest_delay_cause,
    delay_minutes
FROM Ranked
WHERE cause_rank = 1
ORDER BY delay_minutes DESC;


/* =========================================================
   4. CAUSE CONTRIBUTION PERCENTAGE BY OPERATOR
   ========================================================= */

WITH CauseTotals AS (
    SELECT
        operator_name,
        v.cause,
        SUM(v.delay_minutes) AS delay_minutes
    FROM dbo.[3184]
    CROSS APPLY (VALUES
        ('External TOC', nr_on_toc_external),
        ('Network management / other', nr_on_toc_network_management_other),
        ('Non-track assets', nr_on_toc_non_track_assets),
        ('Severe weather', nr_on_toc_severe_weather),
        ('Track', nr_on_toc_track),
        ('Own fleet', toc_on_self_fleet),
        ('Own operations', toc_on_self_operations),
        ('Own stations', toc_on_self_stations),
        ('Own TOC other', toc_on_self_toc_other),
        ('Own train crew', toc_on_self_traincrew),
        ('Other operator fleet', toc_on_toc_fleet),
        ('Other operator operations', toc_on_toc_operations),
        ('Other operator stations', toc_on_toc_stations),
        ('Other operator TOC other', toc_on_toc_toc_other),
        ('Other operator train crew', toc_on_toc_traincrew)
    ) v(cause, delay_minutes)
    GROUP BY operator_name, v.cause
)
SELECT
    operator_name,
    cause,
    delay_minutes,
    CAST(
        100.0 * delay_minutes /
        NULLIF(
            SUM(delay_minutes) OVER (PARTITION BY operator_name), 0
        )
        AS DECIMAL(10,2)
    ) AS operator_delay_share_pct
FROM CauseTotals
ORDER BY operator_name, operator_delay_share_pct DESC;


/* =========================================================
   5. DELAY TRENDS BY OPERATOR AND FOUR-WEEK PERIOD
   ========================================================= */

SELECT
    operator_name,
    period,
    period_start,
    period_end,
    total_delay_minutes
FROM dbo.[3184]
ORDER BY operator_name, period_start;


/* =========================================================
   6. BIGGEST INCREASE IN DELAY MINUTES
   ========================================================= */

WITH Trends AS (
    SELECT
        operator_name,
        period,
        period_start,
        total_delay_minutes,
        LAG(total_delay_minutes) OVER (
            PARTITION BY operator_name
            ORDER BY period_start
        ) AS previous_period_delay
    FROM dbo.[3184]
)
SELECT
    operator_name,
    period,
    previous_period_delay,
    total_delay_minutes AS current_period_delay,
    total_delay_minutes - previous_period_delay AS change_minutes,
    CAST(
        100.0 * (total_delay_minutes - previous_period_delay) /
        NULLIF(previous_period_delay, 0)
        AS DECIMAL(10,2)
    ) AS change_pct
FROM Trends
WHERE previous_period_delay IS NOT NULL
ORDER BY change_minutes DESC;


/* =========================================================
   7. FIRST VERSUS LATEST PERIOD BY OPERATOR
   ========================================================= */

WITH RankedPeriods AS (
    SELECT
        operator_name,
        period,
        period_start,
        total_delay_minutes,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start ASC
        ) AS first_row,
        ROW_NUMBER() OVER (
            PARTITION BY operator_name
            ORDER BY period_start DESC
        ) AS last_row
    FROM dbo.[3184]
),
FirstPeriod AS (
    SELECT operator_name, period AS first_period,
           total_delay_minutes AS first_delay
    FROM RankedPeriods WHERE first_row = 1
),
LastPeriod AS (
    SELECT operator_name, period AS latest_period,
           total_delay_minutes AS latest_delay
    FROM RankedPeriods WHERE last_row = 1
)
SELECT
    f.operator_name,
    f.first_period,
    f.first_delay,
    l.latest_period,
    l.latest_delay,
    l.latest_delay - f.first_delay AS change_minutes,
    CAST(
        100.0 * (l.latest_delay - f.first_delay) /
        NULLIF(f.first_delay, 0)
        AS DECIMAL(10,2)
    ) AS change_pct
FROM FirstPeriod f
JOIN LastPeriod l
    ON f.operator_name = l.operator_name
ORDER BY change_minutes DESC;


/* =========================================================
   8. TOP 20 OPERATOR-PERIODS WITH THE HIGHEST DELAYS
   ========================================================= */

SELECT TOP 20
    operator_name,
    period,
    period_start,
    total_delay_minutes
FROM dbo.[3184]
ORDER BY total_delay_minutes DESC;


/* =========================================================
   9. OPERATORS WITH THE HIGHEST AVERAGE DELAYS
   ========================================================= */

SELECT
    operator_name,
    COUNT(*) AS periods_recorded,
    AVG(total_delay_minutes) AS avg_delay_minutes,
    MIN(total_delay_minutes) AS lowest_period_delay,
    MAX(total_delay_minutes) AS highest_period_delay
FROM dbo.[3184]
GROUP BY operator_name
ORDER BY avg_delay_minutes DESC;


SELECT
    operator_name,
    SUM(nr_on_toc_network_management_other
        + nr_on_toc_non_track_assets
        + nr_on_toc_track) AS infrastructure_owner_delay,

    SUM(toc_on_self_fleet
        + toc_on_self_operations
        + toc_on_self_stations
        + toc_on_self_toc_other
        + toc_on_self_traincrew) AS operator_fault_delay,

    SUM(nr_on_toc_external
        + nr_on_toc_severe_weather) AS external_weather_delay,

    SUM(toc_on_toc_fleet
        + toc_on_toc_operations
        + toc_on_toc_stations
        + toc_on_toc_toc_other
        + toc_on_toc_traincrew) AS other_operator_delay,

    SUM(total_delay_minutes) AS total_delay_minutes
FROM dbo.[3184]
GROUP BY operator_name
ORDER BY total_delay_minutes DESC;