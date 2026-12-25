
SELECT
    COUNT(*) AS observation_hours,

    COUNT(*) FILTER (
        WHERE functioning_day IS TRUE
    ) AS functioning_hours,

    SUM(rented_bike_count) FILTER (
        WHERE functioning_day IS TRUE
    ) AS total_rentals,

    ROUND(
        AVG(rented_bike_count) FILTER (
            WHERE functioning_day IS TRUE
        ),
        2
    ) AS avg_rented_bikes,

    MEDIAN(rented_bike_count) FILTER (
        WHERE functioning_day IS TRUE
    ) AS median_rented_bikes

FROM {{ ref('hourly_rentals') }}
