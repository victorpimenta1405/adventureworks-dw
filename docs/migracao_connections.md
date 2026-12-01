# Migracao da ETL para Airflow Connections

A DAG principal mantem o ID adventureworks_dw_incremental e as tarefas carregar_calendario, executar_etl_incremental e validar_carga, nesta ordem. O agendamento permanece manual (schedule=None), sem catchup, com uma execucao e uma tarefa ativas por vez.

As Connections aw_sqlserver (ODBC) e dw_postgres (Postgres) sao cadastradas na interface do Airflow. OdbcHook e PostgresHook recuperam essas Connections durante a execucao das tarefas. As senhas ficam no banco de metadados do Airflow, criptografadas com Fernet. A chave deve ser preservada ao recriar o ambiente.

Os modulos da ETL recebem engines fornecidos pelos Hooks, por parametros explicitos. Nao constroem URLs, nao leem SRC_CONN_STR/DW_CONN_STR e nao criam engines ao serem importados. SQLAlchemy continua sendo usado para consultas e transacoes sobre os engines fornecidos pelo Airflow. Usar SQLAlchemy desta forma nao significa manter uma segunda configuracao de credenciais.

O codigo das consultas, watermark, SCD1, SCD2 e upsert da fato e preservado pela transformacao. Permanecem as correcoes anteriores: CAST do watermark para DATETIME na origem e DEFAULT para data_fim em novas versoes SCD2. O calendario insere datas ausentes com ON CONFLICT DO NOTHING. Esta migracao nao redefine as marcas de extracao e nao solicita carga completa.

## Aplicacao

Execute python migrar_para_connections.py na raiz do projeto. O instalador verifica os arquivos e a ausencia de execucoes ativas, faz backup, pausa a DAG, modifica os arquivos e copia os dois modulos ETL para o container atual. O DAG usa a pasta dags ja montada no container. Nao e necessario instalar novas bibliotecas ou reconstruir a imagem neste passo.

O Dockerfile atualizado remove o ambiente virtual separado e usa as dependencias da imagem apache/airflow:3.1.3-python3.11. A imagem local antiga ainda existe: uma futura build deve utilizar esse Dockerfile e preservar previamente as configuracoes privadas do Airflow.

## Validacao pendente no ambiente do estudante

Apos a atualizacao ser reconhecida, ative a DAG principal e acione uma execucao manual. Verifique as tres tarefas, as contagens de 121317 itens e 31465 pedidos, os logs de extracao e a ausencia de novas vendas quando a origem nao mudou.

O sucesso anterior da DAG validar_conexoes_aw demonstra acesso pelos Hooks e concordancia das contagens. Nao substitui o teste de ponta a ponta desta nova versao da ETL.

## Proxima etapa de limpeza

O arquivo .env.etl e as variaveis legadas do container atual ainda existem durante esta transicao. Retira-los exige finalizar o teste, preservar a chave Fernet e a configuracao do Airflow e revisar a inicializacao do container. Scripts antigos de tests/ que usam SRC_CONN_STR ou DW_CONN_STR tambem devem ser adaptados ou substituidos por tarefas de teste do Airflow antes da entrega. Nao apresentar a migracao de credenciais como concluida antes dessa limpeza.

A credencial de inicializacao do banco de metadados do proprio Airflow e uma configuracao de infraestrutura, separada das Connections da ETL. Deve ser protegida fora do codigo versionado; ela nao pode depender de consultar uma Connection no banco que ainda precisa ser aberto.

O backup local fica em backup/migracao_connections/, ignorado pelo Git, incluindo uma copia privada de airflow.cfg para recuperar a chave Fernet. Nao publique essa pasta.
