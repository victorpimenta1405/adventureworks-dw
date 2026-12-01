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
    nome = "ETL_TESTE_INCREMENTAL_V1"
    try:
        with engine.begin() as conn:
            existente = conn.execute(text("""
                SELECT ShipMethodID FROM Purchasing.ShipMethod
                WHERE Name IN ('ETL_TESTE_INCREMENTAL_V1', 'ETL_TESTE_INCREMENTAL_V2')
            """)).first()
            if existente:
                raise SystemExit(f"O registro de teste ja existe: ID {existente[0]}.")
            identificador = conn.execute(text("""
                INSERT INTO Purchasing.ShipMethod
                    (Name, ShipBase, ShipRate, rowguid, ModifiedDate)
                OUTPUT INSERTED.ShipMethodID
                VALUES (:nome, 1.00, 1.00, NEWID(), GETDATE())
            """), {"nome": nome}).scalar_one()
        print(f"Criado na origem: ID={identificador}, nome={nome}")
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
