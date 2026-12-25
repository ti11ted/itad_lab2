
from datetime import UTC, datetime

from airflow import DAG
from airflow.exceptions import AirflowException
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
from airflow.providers.amazon.aws.sensors.s3 import S3KeySensor
from airflow.sensors.external_task import ExternalTaskSensor

DBT_PROJECT_DIR = "/opt/airflow/project/dbt"
DBT_EXECUTABLE = "/opt/airflow/project/.venv/bin/dbt"

S3_CONN_ID = "s3_conn"

DATASET_SLUG = "seoul_bike_sharing_demand"



def verify_results(run_date: str):
    """Проверяет результаты dbt за логическую дату."""
    from airflow.providers.amazon.aws.hooks.s3 import S3Hook

    hook = S3Hook(aws_conn_id=S3_CONN_ID)

    prefix = (
        f"dbt/{DATASET_SLUG}/"
        f"source_ingested_on={run_date}/"
    )

    expected_files = {
        "staging": [
            "stg_seoul_bike.parquet",
            "quarantine_seoul_bike.parquet",
        ],
        "mart": [
            "hourly_rentals.parquet",
            "metrics_main.parquet",
            "metrics_detail.parquet",
            "metrics_overall.parquet",
            "rental_distribution_values.parquet",
        ],
    }

    for bucket, filenames in expected_files.items():
        for filename in filenames:
            key = prefix + filename

            if not hook.check_for_key(
                key=key,
                bucket_name=bucket,
            ):
                raise AirflowException(
                    f"Отсутствует результат: s3://{bucket}/{key}"
                )

            print(f"OK: s3://{bucket}/{key}")

    print(
        f"Все результаты dbt за {run_date} найдены."
    )



with DAG(
    dag_id="build_dbt",
    description="Автоматическая сборка и тестирование моделей Seoul Bike",
    start_date=datetime(2026, 10, 13, tzinfo=UTC),
    schedule="@daily",
    catchup=False,
    max_active_runs=1,
    default_args={"retries": 1},
    tags=["dbt", "seoul-bike", "analytics"],
) as dag:

    wait_for_ingestion = ExternalTaskSensor(
        task_id="wait_for_ingestion",
        external_dag_id="ingest_raw",
        external_task_id="load_to_raw",
        allowed_states=["success"],
        failed_states=["failed", "upstream_failed"],
        poke_interval=30,
        timeout=3600,
        mode="reschedule",
    )

    wait_for_raw_file = S3KeySensor(
        task_id="wait_for_raw_file",
        aws_conn_id=S3_CONN_ID,
        bucket_name="raw",
        bucket_key=(
            f"{DATASET_SLUG}/"
            "ingested_on={{ ds }}/"
            "SeoulBikeData.csv"
        ),
        poke_interval=30,
        timeout=600,
        mode="reschedule",
    )

    run_dbt_build = BashOperator(
        task_id="run_dbt_build",
        bash_command=(
            f"{DBT_EXECUTABLE} build "
            f"--project-dir {DBT_PROJECT_DIR} "
            f"--profiles-dir {DBT_PROJECT_DIR} "
            '--vars "source_ingested_on: {{ ds }}"'
        ),
        env={
            "DBT_ENGINE_LOG_PATH": "/tmp/itad_dbt_logs",
            "DBT_ENGINE_TARGET_PATH": "/tmp/itad_dbt_target",
        },
        append_env=True,
    )


    verify_results_task = PythonOperator(
        task_id="verify_results",
        python_callable=verify_results,
        op_kwargs={
            "run_date": "{{ ds }}",
        },
    )


    (
        wait_for_ingestion
        >> wait_for_raw_file
        >> run_dbt_build
        >> verify_results_task
    )
