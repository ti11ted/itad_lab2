
SELECT
    rented_bike_count

FROM {{ ref('hourly_rentals') }}

WHERE functioning_day IS TRUE
  AND rented_bike_count IS NOT NULL
