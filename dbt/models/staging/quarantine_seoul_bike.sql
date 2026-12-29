
SELECT
    Date,
    "Rented Bike Count",
    Hour,
    "Temperature(°C)",
    "Humidity(%)",
    "Wind speed (m/s)",
    "Visibility (10m)",
    "Dew point temperature(°C)",
    "Solar Radiation (MJ/m2)",
    "Rainfall(mm)",
    "Snowfall (cm)",
    Seasons,
    Holiday,
    "Functioning Day",
    ingested_on,

    concat_ws(
        ', ',
        CASE
            WHEN q_unique_date_hour
            THEN 'unique_date_hour'
        END,
        CASE
            WHEN q_rented_count_not_null
            THEN 'rented_count_not_null'
        END,
        CASE
            WHEN q_valid_hour
            THEN 'valid_hour'
        END,
        CASE
            WHEN q_non_negative_rented_count
            THEN 'non_negative_rented_count'
        END
    ) AS quality_rule_ids,

    concat_ws(
        '; ',
        CASE
            WHEN q_unique_date_hour
            THEN 'Дублирование бизнес-ключа Date + Hour'
        END,
        CASE
            WHEN q_rented_count_not_null
            THEN 'Отсутствует Rented Bike Count'
        END,
        CASE
            WHEN q_valid_hour
            THEN 'Hour находится вне диапазона 0-23'
        END,
        CASE
            WHEN q_non_negative_rented_count
            THEN 'Rented Bike Count имеет отрицательное значение'
        END
    ) AS quarantine_reason

FROM {{ ref('quality_evaluated') }}

WHERE quarantine_required
