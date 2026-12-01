import os
from sqlalchemy import text


def main():
    os.environ["_AIRFLOW_PROCESS_CONTEXT"] = "server"
    from airflow.providers.odbc.hooks.odbc import OdbcHook

    engine = OdbcHook(
        odbc_conn_id="aw_sqlserver",
        driver="ODBC Driver 18 for SQL Server",
        connect_kwargs={"timeout": 15},
    ).get_sqlalchemy_engine(engine_kwargs={"pool_pre_ping": True})
    try:
        with engine.begin() as conn:
            registro = conn.execute(text("""
                UPDATE Purchasing.ShipMethod
                SET Name = 'ETL_TESTE_INCREMENTAL_V2',
                    ShipBase = 2.50,
                    ModifiedDate = GETDATE()
                OUTPUT INSERTED.ShipMethodID, INSERTED.Name, INSERTED.ShipBase
                WHERE Name = 'ETL_TESTE_INCREMENTAL_V1'
            """)).one()
        print(f"Atualizado na origem: ID={registro[0]}, nome={registro[1]}, base={registro[2]}")
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
