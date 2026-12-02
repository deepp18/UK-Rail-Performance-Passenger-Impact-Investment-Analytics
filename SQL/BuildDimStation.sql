USE UkRailAnalytics;
GO

-- Check total distinct stations in each dataset
SELECT
    '3130a' AS source_table,
    COUNT(DISTINCT station_name) AS distinct_stations
FROM dbo.[3130a]

UNION ALL

SELECT
    '3130b',
    COUNT(DISTINCT station_name)
FROM dbo.[3130b];

-- Inspect the station names shared by both datasets
SELECT DISTINCT station_name
FROM (
    SELECT station_name FROM dbo.[3130a]
    UNION
    SELECT station_name FROM dbo.[3130b]
) AS stations
WHERE station_name IS NOT NULL
ORDER BY station_name;


USE UkRailAnalytics;
GO

CREATE TABLE dbo.dim_station (
    station_id INT IDENTITY(1,1) PRIMARY KEY,
    station_name NVARCHAR(255) NOT NULL UNIQUE
);
GO

INSERT INTO dbo.dim_station (station_name)
SELECT DISTINCT LTRIM(RTRIM(station_name))
FROM (
    SELECT station_name FROM dbo.[3130a]
    UNION
    SELECT station_name FROM dbo.[3130b]
) AS stations
WHERE station_name IS NOT NULL
  AND LTRIM(RTRIM(station_name)) <> '';
GO

SELECT
    COUNT(*) AS total_stations
FROM dbo.dim_station;

SELECT TOP 20 *
FROM dbo.dim_station
ORDER BY station_name;

SELECT
    '3130a' AS source_table,
    COUNT(*) AS total_rows,
    SUM(CASE WHEN station_name IS NULL THEN 1 ELSE 0 END)
        AS missing_station_names
FROM dbo.[3130a]

UNION ALL

SELECT
    '3130b',
    COUNT(*),
    SUM(CASE WHEN station_name IS NULL THEN 1 ELSE 0 END)
FROM dbo.[3130b];