{% macro external_location(relation, config) %}
    {% set tags = config.get('tags', []) %}
    {% set run_date = var('source_ingested_on','2026-10-13') %}
    {% set prefix ='dbt/seoul_bike_sharing_demand/' ~ 'source_ingested_on=' ~ run_date ~ '/'%}
    {% if 'staging' in tags %}
        {{return('s3://staging/' ~ prefix ~ relation.identifier ~ '.parquet')}}
    {% elif 'mart' in tags %}
        {{return('s3://mart/' ~ prefix ~ relation.identifier ~ '.parquet')}}
    {% else %}
        {{exceptions.raise_compiler_error('External model must have ' ~ 'either staging or mart tag.')}}
    {% endif %}
{% endmacro %}
