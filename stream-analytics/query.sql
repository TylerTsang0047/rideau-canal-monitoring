WITH AggregatedData AS
(
    SELECT
        location,
        System.Timestamp() AS windowEnd,

        AVG(iceThickness) AS avgIceThickness,
        MIN(iceThickness) AS minIceThickness,
        MAX(iceThickness) AS maxIceThickness,

        AVG(surfaceTemperature) AS avgSurfaceTemperature,
        MIN(surfaceTemperature) AS minSurfaceTemperature,
        MAX(surfaceTemperature) AS maxSurfaceTemperature,

        MAX(snowAccumulation) AS maxSnowAccumulation,
        AVG(externalTemperature) AS avgExternalTemperature,

        COUNT(*) AS readingCount

    FROM [sensor-input] TIMESTAMP BY [timestamp]

    GROUP BY
        location,
        TumblingWindow(minute, 5)
),
ClassifiedData AS
(
    SELECT
        CONCAT(
            location,
            '-',
            CAST(windowEnd AS nvarchar(max))
        ) AS id,

        location,
        windowEnd AS [timestamp],

        avgIceThickness,
        minIceThickness,
        maxIceThickness,

        avgSurfaceTemperature,
        minSurfaceTemperature,
        maxSurfaceTemperature,

        maxSnowAccumulation,
        avgExternalTemperature,
        readingCount,

        CASE
            WHEN avgIceThickness >= 30
                AND avgSurfaceTemperature <= -2
                THEN 'Safe'

            WHEN avgIceThickness >= 25
                AND avgSurfaceTemperature <= 0
                THEN 'Caution'

            ELSE 'Unsafe'
        END AS safetyStatus

    FROM AggregatedData
)

SELECT *
INTO [cosmos-output]
FROM ClassifiedData

SELECT *
INTO [blob-output]
FROM ClassifiedData