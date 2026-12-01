FROM apache/airflow:3.1.3-python3.11
USER airflow
RUN python -c "import pandas, sqlalchemy, pyodbc; from airflow.providers.odbc.hooks.odbc import OdbcHook; from airflow.providers.postgres.hooks.postgres import PostgresHook"
COPY --chown=airflow:root etl/ /opt/airflow/etl/
COPY --chown=airflow:root sql/ /opt/airflow/sql/
