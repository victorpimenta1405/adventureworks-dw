
from datetime import date, timedelta

import pandas as pd
from sqlalchemy import text







DIAS_SEMANA = ["Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira",
               "Sexta-feira", "Sábado", "Domingo"]
MESES = ["Janeiro", "Fevereiro", "Março", "Abril", "Maio", "Junho", "Julho",
         "Agosto", "Setembro", "Outubro", "Novembro", "Dezembro"]


def fiscal_year_quarter(d: date):
    
    if d.month >= 7:
        fy = d.year + 1
        fq = ((d.month - 7) // 3) + 1
    else:
        fy = d.year
        fq = ((d.month + 5) // 3) + 1
    return fy, fq


def build_calendar(start: date, end: date) -> pd.DataFrame:
    rows = []
    d = start
    while d <= end:
        fy, fq = fiscal_year_quarter(d)
        rows.append({
            "chave_data": int(d.strftime("%Y%m%d")),
            "data_completa": d,
            "dia_mes": d.day,
            "nome_dia": DIAS_SEMANA[d.weekday()],
            "dia_semana": d.weekday() + 1,
            "numero_mes": d.month,
            "nome_mes": MESES[d.month - 1],
            "trimestre": (d.month - 1) // 3 + 1,
            "ano": d.year,
            "eh_fim_de_semana": d.weekday() >= 5,
            "ano_fiscal": fy,
            "trimestre_fiscal": fq,
        })
        d += timedelta(days=1)
    return pd.DataFrame(rows)





def run(*, dw_engine, start="2005-01-01", end="2030-12-31"):
    """Insere somente datas ausentes, usando a conexao fornecida pelo Airflow."""
    from sqlalchemy import MetaData, Table
    from sqlalchemy.dialects.postgresql import insert

    inicio = date.fromisoformat(start)
    fim = date.fromisoformat(end)
    if inicio > fim:
        raise ValueError("A data inicial deve ser menor ou igual a final.")
    df = build_calendar(inicio, fim)
    with dw_engine.begin() as conn:
        tabela = Table("dim_data", MetaData(), schema="dw", autoload_with=conn)
        comando = insert(tabela).on_conflict_do_nothing(index_elements=["chave_data"])
        conn.execute(comando, df.to_dict(orient="records"))
    print(f"Calendario verificado: {len(df)} datas entre {start} e {end}.")


if __name__ == "__main__":
    raise SystemExit("Execute a tarefa carregar_calendario pelo Airflow.")
