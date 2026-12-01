from contextlib import ExitStack
import os
from sqlalchemy import text


def limpar(origem, dw):
    parametros = {"v1": "ETL_TESTE_INCREMENTAL_V1", "v2": "ETL_TESTE_INCREMENTAL_V2"}
    with origem.begin() as src, dw.begin() as destino:
        candidatos = src.execute(text("""
            SELECT ShipMethodID FROM Purchasing.ShipMethod WHERE Name IN (:v1, :v2)
        """), parametros).all()
        candidatos += destino.execute(text("""
            SELECT id_metodo_envio FROM dw.dim_metodo_envio WHERE nome IN (:v1, :v2)
        """), parametros).all()
        candidatos += destino.execute(text("""
            SELECT id_metodo_envio FROM stg.metodo_envio WHERE nome IN (:v1, :v2)
        """), parametros).all()
        ids = {int(registro[0]) for registro in candidatos}
        contagem = text("SELECT COUNT(*), COUNT(DISTINCT numero_pedido_venda) FROM dw.fato_vendas")
        antes = tuple(destino.execute(contagem).one())
        if not ids:
            print(f"Nenhum registro de teste encontrado. Vendas: {antes[0]} itens e {antes[1]} pedidos.")
            return
        if len(ids) != 1:
            raise RuntimeError("Foram encontrados IDs diferentes para o teste. Nenhum registro foi removido.")
        parametros["id"] = ids.pop()
        referencias_origem = src.execute(text("""
            SELECT COUNT(*) FROM Sales.SalesOrderHeader WHERE ShipMethodID = :id
        """), parametros).scalar_one()
        referencias_dw = destino.execute(text("""
            SELECT COUNT(*) FROM dw.fato_vendas f
            JOIN dw.dim_metodo_envio m ON m.chave_metodo_envio = f.chave_metodo_envio
            WHERE m.id_metodo_envio = :id
        """), parametros).scalar_one()
        if referencias_origem or referencias_dw:
            raise RuntimeError("O metodo esta associado a vendas. Nenhum registro foi removido.")
        destino.execute(text("""
            DELETE FROM stg.metodo_envio
            WHERE id_metodo_envio = :id AND nome IN (:v1, :v2)
        """), parametros)
        removidos_dw = destino.execute(text("""
            DELETE FROM dw.dim_metodo_envio
            WHERE id_metodo_envio = :id AND nome IN (:v1, :v2)
            RETURNING id_metodo_envio
        """), parametros).all()
        removidos_origem = src.execute(text("""
            DELETE FROM Purchasing.ShipMethod
            OUTPUT DELETED.ShipMethodID
            WHERE ShipMethodID = :id AND Name IN (:v1, :v2)
        """), parametros).all()
        depois = tuple(destino.execute(contagem).one())
        if antes != depois:
            raise RuntimeError("As contagens das vendas mudaram. As transacoes serao revertidas.")
    print(f"Registro de teste ID={parametros['id']}; removidos: origem={len(removidos_origem)}, DW={len(removidos_dw)}.")
    print(f"Vendas preservadas: {depois[0]} itens e {depois[1]} pedidos.")


def main():
    os.environ["_AIRFLOW_PROCESS_CONTEXT"] = "server"
    from airflow.providers.odbc.hooks.odbc import OdbcHook
    from airflow.providers.postgres.hooks.postgres import PostgresHook

    with ExitStack() as recursos:
        origem = OdbcHook(
            odbc_conn_id="aw_sqlserver",
            driver="ODBC Driver 18 for SQL Server",
            connect_kwargs={"timeout": 15},
        ).get_sqlalchemy_engine(engine_kwargs={"pool_pre_ping": True})
        recursos.callback(origem.dispose)
        dw = PostgresHook(postgres_conn_id="dw_postgres").get_sqlalchemy_engine(
            engine_kwargs={"pool_pre_ping": True}
        )
        recursos.callback(dw.dispose)
        limpar(origem, dw)


if __name__ == "__main__":
    main()
