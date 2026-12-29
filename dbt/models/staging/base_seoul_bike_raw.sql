
{{ config(materialized='ephemeral') }}

SELECT *
FROM {{ source('seoul_bike', 'raw_csv') }}
