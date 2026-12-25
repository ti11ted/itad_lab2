
WITH mart_totals AS (
    SELECT
        COUNT(*) AS observation_hours,

        COUNT(*) FILTER (
            WHERE functioning_day IS TRUE
        ) AS functioning_hours,

        SUM(rented_bike_count) FILTER (
            WHERE functioning_day IS TRUE
        ) AS total_rentals

    FROM {{ ref('hourly_rentals') }}
),

main_totals AS (
    SELECT
        SUM(observation_hours) AS observation_hours,
        SUM(functioning_hours) AS functioning_hours,
        SUM(total_rentals) AS total_rentals

    FROM {{ ref('metrics_main') }}
),

detail_totals AS (
    SELECT
        SUM(observation_hours) AS observation_hours,
        SUM(functioning_hours) AS functioning_hours,
        SUM(total_rentals) AS total_rentals

    FROM {{ ref('metrics_detail') }}
)

SELECT
    mart_totals.observation_hours AS mart_observations,
    main_totals.observation_hours AS main_observations,
    detail_totals.observation_hours AS detail_observations,

    mart_totals.functioning_hours AS mart_functioning,
    main_totals.functioning_hours AS main_functioning,
    detail_totals.functioning_hours AS detail_functioning,

    mart_totals.total_rentals AS mart_rentals,
    main_totals.total_rentals AS main_rentals,
    detail_totals.total_rentals AS detail_rentals

FROM mart_totals
CROSS JOIN main_totals
CROSS JOIN detail_totals

WHERE
    mart_totals.observation_hours
        IS DISTINCT FROM main_totals.observation_hours

    OR mart_totals.observation_hours
        IS DISTINCT FROM detail_totals.observation_hours

    OR mart_totals.functioning_hours
        IS DISTINCT FROM main_totals.functioning_hours

    OR mart_totals.functioning_hours
        IS DISTINCT FROM detail_totals.functioning_hours

    OR mart_totals.total_rentals
        IS DISTINCT FROM main_totals.total_rentals

    OR mart_totals.total_rentals
        IS DISTINCT FROM detail_totals.total_rentals
