
SELECT
    date,
    hour,
    COUNT(*) AS duplicate_count

FROM {{ ref('hourly_rentals') }}

GROUP BY
    date,
    hour

HAVING COUNT(*) > 1
