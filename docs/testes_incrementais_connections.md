# Testes incrementais via Airflow Connections

Os tres scripts usam aw_sqlserver e dw_postgres por Hooks. Execute-os dentro do
container Airflow; nao instale o Airflow no computador apenas para esses testes.
O contexto de servidor e definido nesses processos administrativos para que o
Airflow 3.1.3 consulte suas Connections no banco de metadados.

Execute uma operacao por vez, com as DAGs de carga ociosas:

```bash
docker exec -i airflow-aw python - < tests/inserir_metodo_teste.py
```

Acione adventureworks_dw_incremental e aguarde o sucesso. Confira o metodo V1 no DW.

```bash
docker exec -i airflow-aw python - < tests/atualizar_metodo_teste.py
```

Acione a mesma DAG incremental, aguarde e confira V2 e o valor base 2.50.

```bash
docker exec -i airflow-aw python - < tests/limpar_metodo_teste.py
```

A limpeza localiza o ID pelo nome reservado V1/V2. Se encontrar IDs conflitantes
ou vendas usando o metodo, para antes de excluir. As vendas devem conservar suas
contagens. A limpeza e explicita nas duas bases; ela nao demonstra propagacao
automatica de DELETE pelo ETL. Como sao dois bancos, nao existe uma unica transacao
distribuida: em caso de falha parcial, confira o resultado e repita a limpeza.

O instalador somente verifica Connections com SELECTs e atualiza os arquivos;
nao executa esses tres testes. O .env.airflow continua guardando o login da interface.
O .env.etl e retirado apenas depois da verificacao de conexoes e das atualizacoes.
As variaveis legadas na configuracao do container existente exigem outra etapa:
preservar o banco de metadados, a chave Fernet, o login e os arquivos antes de
recriar o container sem essas variaveis. Esta atualizacao nao recria containers.
