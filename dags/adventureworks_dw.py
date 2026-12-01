"""ETL incremental com credenciais gerenciadas pelas Connections do Airflow."""

from datetime import datetime, timedelta, timezone

from airflow.sdk import DAG, task


with DAG(
    dag_id="adventureworks_dw_incremental",
    description="AdventureWorks para PostgreSQL por Airflow Connections e Hooks",
    start_date=datetime(2026, 1, 1, tzinfo=timezone.utc),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    max_active_tasks=1,
    default_args={
        "owner": "estudante",
        "retries": 1,
        "retry_delay": timedelta(minutes=1),
        "execution_timeout": timedelta(hours=1),
    },
    tags=["adventureworks", "dw", "incremental", "connections"],
) as dag:

    @task(do_xcom_push=False)
    def carregar_calendario():
        import sys

        from airflow.providers.postgres.hooks.postgres import PostgresHook

        sys.path.insert(0, "/opt/airflow/etl")
        from load_dim_date import run

        hook = PostgresHook(postgres_conn_id="dw_postgres")
        engine = hook.get_sqlalchemy_engine(engine_kwargs={"pool_pre_ping": True})
        try:
            run(dw_engine=engine)
        finally:
            engine.dispose()

    @task(do_xcom_push=False)
    def executar_etl_incremental():
        import sys
        from contextlib import ExitStack

        from airflow.providers.odbc.hooks.odbc import OdbcHook
        from airflow.providers.postgres.hooks.postgres import PostgresHook

        sys.path.insert(0, "/opt/airflow/etl")
        from etl_incremental import run

        origem_hook = OdbcHook(
            odbc_conn_id="aw_sqlserver",
            driver="ODBC Driver 18 for SQL Server",
            connect_kwargs={"timeout": 15},
        )
        destino_hook = PostgresHook(postgres_conn_id="dw_postgres")
        with ExitStack() as recursos:
            origem = origem_hook.get_sqlalchemy_engine(
                engine_kwargs={"pool_pre_ping": True}
            )
            recursos.callback(origem.dispose)
            destino = destino_hook.get_sqlalchemy_engine(
                engine_kwargs={"pool_pre_ping": True}
            )
            recursos.callback(destino.dispose)
            run(full_load=False, src_engine=origem, dw_engine=destino)

    @task(do_xcom_push=False)
    def validar_carga():
        from airflow.providers.odbc.hooks.odbc import OdbcHook
        from airflow.providers.postgres.hooks.postgres import PostgresHook

        origem = OdbcHook(
            odbc_conn_id="aw_sqlserver",
            driver="ODBC Driver 18 for SQL Server",
            connect_kwargs={"timeout": 15},
        ).get_first(
            "SELECT (SELECT COUNT(*) FROM Sales.SalesOrderDetail), "
            "(SELECT COUNT(*) FROM Sales.SalesOrderHeader)"
        )
        destino = PostgresHook(postgres_conn_id="dw_postgres").get_first(
            "SELECT COUNT(*), COUNT(DISTINCT numero_pedido_venda), "
            "COUNT(DISTINCT id_detalhe_pedido) FROM dw.fato_vendas"
        )
        if origem is None or destino is None or origem[0] <= 0:
            raise ValueError("A validacao nao encontrou a carga esperada.")
        if origem[0] != destino[0] or origem[1] != destino[1]:
            raise ValueError(
                f"Contagens divergentes: origem={tuple(origem)}, DW={tuple(destino)}"
            )
        if destino[0] != destino[2]:
            raise ValueError("IDs de detalhe repetidos ou nulos na fato.")
        print(
            f"CARGA VALIDADA: {destino[0]} itens e {destino[1]} pedidos. "
            "Acesso aos bancos realizado por Connections e Hooks do Airflow."
        )

    carregar_calendario() >> executar_etl_incremental() >> validar_carga()
