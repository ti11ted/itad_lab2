
SELECT
    Date AS date,
    "Rented Bike Count" AS rented_bike_count,
    Hour AS hour,
    "Temperature(°C)" AS temperature_c,
    "Humidity(%)" AS humidity_pct,
    "Wind speed (m/s)" AS wind_speed_ms,
    "Visibility (10m)" AS visibility_10m,
    "Dew point temperature(°C)"
        AS dew_point_temperature_c,
    "Solar Radiation (MJ/m2)"
        AS solar_radiation_mj_m2,
    "Rainfall(mm)" AS rainfall_mm,
    "Snowfall (cm)" AS snowfall_cm,
    Seasons AS season,
    Holiday AS holiday,
    "Functioning Day" AS functioning_day,

    ingested_on AS source_ingested_on,

    q_valid_humidity
        AS quality_flag_invalid_humidity,

    q_functioning_day_consistency
        AS quality_flag_functioning_day_inconsistent

FROM {{ ref('quality_evaluated') }}

WHERE NOT quarantine_required
