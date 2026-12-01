BEGIN;

ALTER TABLE stg.detalhe_pedido_venda
    ALTER COLUMN numero_linha_pedido TYPE INTEGER;

ALTER TABLE dw.fato_vendas
    ALTER COLUMN numero_linha_pedido TYPE INTEGER;

COMMIT;

SELECT table_schema, table_name, column_name, data_type
FROM information_schema.columns
WHERE column_name = 'numero_linha_pedido'
  AND table_schema IN ('stg', 'dw');
