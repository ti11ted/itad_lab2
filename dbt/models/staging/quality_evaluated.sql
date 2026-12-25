
{{ config(materialized='ephemeral') }}

WITH base AS (
    SELECT
        *,
        COUNT(*) OVER (
            PARTITION BY Date, Hour
        ) AS date_hour_count
    FROM {{ ref('base_seoul_bike_raw') }}
)

SELECT
    *,

    date_hour_count > 1
        AS q_unique_date_hour,

    "Rented Bike Count" IS NULL
        AS q_rented_count_not_null,

    (
        Hour IS NULL
        OR Hour < 0
        OR Hour > 23
    ) AS q_valid_hour,

    COALESCE(
        "Rented Bike Count" < 0,
        false
    ) AS q_non_negative_rented_count,

    COALESCE(
        "Humidity(%)" < 0
        OR "Humidity(%)" > 100,
        false
    ) AS q_valid_humidity,

    COALESCE(
        "Functioning Day" = false
        AND "Rented Bike Count" <> 0,
        false
    ) AS q_functioning_day_consistency,

    (
        date_hour_count > 1

        OR "Rented Bike Count" IS NULL

        OR Hour IS NULL
        OR Hour < 0
        OR Hour > 23

        OR COALESCE(
            "Rented Bike Count" < 0,
            false
        )
    ) AS quarantine_required

FROM base
