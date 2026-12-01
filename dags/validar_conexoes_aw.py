
from datetime import datetime, timedelta, timezone

from airflow.sdk import dag, task


@dag(
    dag_id="validar_conexoes_aw",
    description="Valida Connections, acesso aos bancos e contagens da carga existente",
    start_date=datetime(2026, 1, 1, tzinfo=timezone.utc),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    max_active_tasks=1,
    default_args={
        "owner": "estudante",
        "retries": 1,
        "retry_delay": timedelta(seconds=30),
        "execution_timeout": timedelta(minutes=3),
    },
    tags=["adventureworks", "conexoes", "validacao"],
)
def validar_conexoes_aw():
    @task
    def testar_sqlserver():
        from airflow.providers.odbc.hooks.odbc import OdbcHook

        hook = OdbcHook(
            odbc_conn_id="aw_sqlserver",
            driver="ODBC Driver 18 for SQL Server",
            connect_kwargs={"timeout": 15},
        )
        linha = hook.get_first(
            "SELECT DB_NAME(), "
            "(SELECT COUNT(*) FROM Sales.SalesOrderDetail), "
            "(SELECT COUNT(*) FROM Sales.SalesOrderHeader)"
        )
        if linha is None or linha[0] != "AdventureWorks2016":
            raise ValueError("Confira o campo Esquema da Connection aw_sqlserver.")
        resultado = {"itens": int(linha[1]), "pedidos": int(linha[2])}
        print(f"SQL Server: conexao OK pelo OdbcHook. Contagens: {resultado}")
        return resultado

    @task
    def testar_postgres():
        from airflow.providers.postgres.hooks.postgres import PostgresHook

        hook = PostgresHook(postgres_conn_id="dw_postgres")
        linha = hook.get_first(
            "SELECT current_database(), COUNT(*), "
            "COUNT(DISTINCT numero_pedido_venda), "
            "COUNT(DISTINCT id_detalhe_pedido) FROM dw.fato_vendas"
        )
        if linha is None or linha[0] != "adventureworks_dw":
            raise ValueError("Confira o campo Banco de dados da Connection dw_postgres.")
        resultado = {
            "itens": int(linha[1]),
            "pedidos": int(linha[2]),
            "itens_distintos": int(linha[3]),
        }
        print(f"PostgreSQL: conexao OK pelo PostgresHook. Contagens: {resultado}")
        return resultado

    @task
    def comparar_contagens(origem, destino):
        if origem["itens"] <= 0:
            raise ValueError("A origem esta vazia; confira o banco selecionado.")
        for campo in ("itens", "pedidos"):
            if origem[campo] != destino[campo]:
                raise ValueError(
                    f"Conexoes OK, mas ha divergencia de {campo}: "
                    f"origem={origem[campo]}, DW={destino[campo]}."
                )
        if destino["itens"] != destino["itens_distintos"]:
            raise ValueError("Existem IDs de detalhe repetidos ou nulos na fato.")
        print(
            "VALIDACAO CONCLUIDA: duas Connections utilizadas pelos Hooks; "
            f"{destino['itens']} itens e {destino['pedidos']} pedidos no DW. "
            "Nenhum dado foi alterado por este teste."
        )

    comparar_contagens(testar_sqlserver(), testar_postgres())


validar_conexoes_aw()
