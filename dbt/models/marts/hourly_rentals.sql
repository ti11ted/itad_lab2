
SELECT
    date,

    EXTRACT(YEAR FROM date)::INTEGER AS year,
    EXTRACT(MONTH FROM date)::INTEGER AS month,
    EXTRACT(ISODOW FROM date)::INTEGER AS day_of_week,

    hour,
    season,
    holiday,
    functioning_day,
    rented_bike_count,

    quality_flag_invalid_humidity,
    quality_flag_functioning_day_inconsistent,

    temperature_c,
    humidity_pct,
    wind_speed_ms,
    visibility_10m,
    dew_point_temperature_c,
    solar_radiation_mj_m2,
    rainfall_mm,
    snowfall_cm,

    source_ingested_on

FROM {{ ref('stg_seoul_bike') }}
