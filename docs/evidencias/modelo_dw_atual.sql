--
-- PostgreSQL database dump
--

\restrict lPprsCRKa3CFgZpLfvwjHVqOXmOk82KzN68lOdIuyJ3rGKC8epbyj1Ds1hvfZP3

-- Dumped from database version 16.16 (Debian 16.16-1.pgdg13+1)
-- Dumped by pg_dump version 16.16 (Debian 16.16-1.pgdg13+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: dw; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA dw;


--
-- Name: SCHEMA dw; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON SCHEMA dw IS 'Data Warehouse dimensional - modelo estrela de Vendas AdventureWorks';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: dim_cliente; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.dim_cliente (
    chave_cliente integer NOT NULL,
    id_cliente integer NOT NULL,
    nome_cliente character varying(150),
    tipo_cliente character varying(20),
    cidade character varying(100),
    estado_provincia character varying(100),
    pais_regiao character varying(100),
    codigo_postal character varying(20),
    data_efetiva date DEFAULT '1900-01-01'::date NOT NULL,
    data_fim date DEFAULT '9999-12-31'::date NOT NULL,
    eh_vigente boolean DEFAULT true NOT NULL,
    hash_linha character varying(64)
);


--
-- Name: dim_cliente_chave_cliente_seq; Type: SEQUENCE; Schema: dw; Owner: -
--

CREATE SEQUENCE dw.dim_cliente_chave_cliente_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_cliente_chave_cliente_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: -
--

ALTER SEQUENCE dw.dim_cliente_chave_cliente_seq OWNED BY dw.dim_cliente.chave_cliente;


--
-- Name: dim_data; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.dim_data (
    chave_data integer NOT NULL,
    data_completa date NOT NULL,
    dia_mes smallint NOT NULL,
    nome_dia character varying(15) NOT NULL,
    dia_semana smallint NOT NULL,
    numero_mes smallint NOT NULL,
    nome_mes character varying(15) NOT NULL,
    trimestre smallint NOT NULL,
    ano smallint NOT NULL,
    eh_fim_de_semana boolean NOT NULL,
    ano_fiscal smallint NOT NULL,
    trimestre_fiscal smallint NOT NULL
);


--
-- Name: dim_metodo_envio; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.dim_metodo_envio (
    chave_metodo_envio integer NOT NULL,
    id_metodo_envio integer NOT NULL,
    nome character varying(100),
    base_envio numeric(10,2),
    taxa_envio numeric(10,2)
);


--
-- Name: dim_metodo_envio_chave_metodo_envio_seq; Type: SEQUENCE; Schema: dw; Owner: -
--

CREATE SEQUENCE dw.dim_metodo_envio_chave_metodo_envio_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_metodo_envio_chave_metodo_envio_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: -
--

ALTER SEQUENCE dw.dim_metodo_envio_chave_metodo_envio_seq OWNED BY dw.dim_metodo_envio.chave_metodo_envio;


--
-- Name: dim_produto; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.dim_produto (
    chave_produto integer NOT NULL,
    id_produto integer NOT NULL,
    nome_produto character varying(150),
    numero_produto character varying(30),
    cor character varying(30),
    tamanho character varying(10),
    nome_subcategoria character varying(100),
    nome_categoria character varying(100),
    custo_padrao numeric(12,4),
    preco_tabela numeric(12,4),
    data_efetiva date DEFAULT '1900-01-01'::date NOT NULL,
    data_fim date DEFAULT '9999-12-31'::date NOT NULL,
    eh_vigente boolean DEFAULT true NOT NULL,
    hash_linha character varying(64)
);


--
-- Name: dim_produto_chave_produto_seq; Type: SEQUENCE; Schema: dw; Owner: -
--

CREATE SEQUENCE dw.dim_produto_chave_produto_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_produto_chave_produto_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: -
--

ALTER SEQUENCE dw.dim_produto_chave_produto_seq OWNED BY dw.dim_produto.chave_produto;


--
-- Name: dim_promocao; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.dim_promocao (
    chave_promocao integer NOT NULL,
    id_oferta_especial integer NOT NULL,
    descricao character varying(255),
    percentual_desconto numeric(5,4),
    tipo_promocao character varying(50),
    categoria_promocao character varying(50),
    data_inicio date,
    data_fim date
);


--
-- Name: dim_promocao_chave_promocao_seq; Type: SEQUENCE; Schema: dw; Owner: -
--

CREATE SEQUENCE dw.dim_promocao_chave_promocao_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_promocao_chave_promocao_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: -
--

ALTER SEQUENCE dw.dim_promocao_chave_promocao_seq OWNED BY dw.dim_promocao.chave_promocao;


--
-- Name: dim_territorio; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.dim_territorio (
    chave_territorio integer NOT NULL,
    id_territorio integer NOT NULL,
    nome_territorio character varying(100),
    codigo_pais_regiao character varying(10),
    grupo_territorio character varying(50)
);


--
-- Name: dim_territorio_chave_territorio_seq; Type: SEQUENCE; Schema: dw; Owner: -
--

CREATE SEQUENCE dw.dim_territorio_chave_territorio_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_territorio_chave_territorio_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: -
--

ALTER SEQUENCE dw.dim_territorio_chave_territorio_seq OWNED BY dw.dim_territorio.chave_territorio;


--
-- Name: dim_vendedor; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.dim_vendedor (
    chave_vendedor integer NOT NULL,
    id_funcionario integer NOT NULL,
    nome_completo character varying(150),
    cargo character varying(100),
    data_efetiva date DEFAULT '1900-01-01'::date NOT NULL,
    data_fim date DEFAULT '9999-12-31'::date NOT NULL,
    eh_vigente boolean DEFAULT true NOT NULL,
    hash_linha character varying(64)
);


--
-- Name: dim_vendedor_chave_vendedor_seq; Type: SEQUENCE; Schema: dw; Owner: -
--

CREATE SEQUENCE dw.dim_vendedor_chave_vendedor_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_vendedor_chave_vendedor_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: -
--

ALTER SEQUENCE dw.dim_vendedor_chave_vendedor_seq OWNED BY dw.dim_vendedor.chave_vendedor;


--
-- Name: fato_vendas; Type: TABLE; Schema: dw; Owner: -
--

CREATE TABLE dw.fato_vendas (
    chave_venda bigint NOT NULL,
    chave_data_pedido integer NOT NULL,
    chave_data_envio integer,
    chave_data_vencimento integer,
    chave_cliente integer NOT NULL,
    chave_produto integer NOT NULL,
    chave_vendedor integer NOT NULL,
    chave_territorio integer NOT NULL,
    chave_promocao integer NOT NULL,
    chave_metodo_envio integer NOT NULL,
    numero_pedido_venda character varying(20) NOT NULL,
    numero_linha_pedido integer NOT NULL,
    id_detalhe_pedido integer NOT NULL,
    quantidade_pedido integer NOT NULL,
    preco_unitario numeric(12,4) NOT NULL,
    desconto_preco_unitario numeric(6,4) DEFAULT 0 NOT NULL,
    valor_desconto numeric(14,4) DEFAULT 0 NOT NULL,
    total_linha numeric(14,4) NOT NULL,
    custo_padrao numeric(14,4) NOT NULL,
    valor_imposto numeric(14,4) DEFAULT 0 NOT NULL,
    frete numeric(14,4) DEFAULT 0 NOT NULL,
    data_modificacao_origem timestamp without time zone NOT NULL,
    marca_tempo_carregamento timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: fato_vendas_chave_venda_seq; Type: SEQUENCE; Schema: dw; Owner: -
--

CREATE SEQUENCE dw.fato_vendas_chave_venda_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fato_vendas_chave_venda_seq; Type: SEQUENCE OWNED BY; Schema: dw; Owner: -
--

ALTER SEQUENCE dw.fato_vendas_chave_venda_seq OWNED BY dw.fato_vendas.chave_venda;


--
-- Name: dim_cliente chave_cliente; Type: DEFAULT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_cliente ALTER COLUMN chave_cliente SET DEFAULT nextval('dw.dim_cliente_chave_cliente_seq'::regclass);


--
-- Name: dim_metodo_envio chave_metodo_envio; Type: DEFAULT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_metodo_envio ALTER COLUMN chave_metodo_envio SET DEFAULT nextval('dw.dim_metodo_envio_chave_metodo_envio_seq'::regclass);


--
-- Name: dim_produto chave_produto; Type: DEFAULT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_produto ALTER COLUMN chave_produto SET DEFAULT nextval('dw.dim_produto_chave_produto_seq'::regclass);


--
-- Name: dim_promocao chave_promocao; Type: DEFAULT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_promocao ALTER COLUMN chave_promocao SET DEFAULT nextval('dw.dim_promocao_chave_promocao_seq'::regclass);


--
-- Name: dim_territorio chave_territorio; Type: DEFAULT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_territorio ALTER COLUMN chave_territorio SET DEFAULT nextval('dw.dim_territorio_chave_territorio_seq'::regclass);


--
-- Name: dim_vendedor chave_vendedor; Type: DEFAULT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_vendedor ALTER COLUMN chave_vendedor SET DEFAULT nextval('dw.dim_vendedor_chave_vendedor_seq'::regclass);


--
-- Name: fato_vendas chave_venda; Type: DEFAULT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas ALTER COLUMN chave_venda SET DEFAULT nextval('dw.fato_vendas_chave_venda_seq'::regclass);


--
-- Name: dim_cliente dim_cliente_id_cliente_data_efetiva_key; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_cliente
    ADD CONSTRAINT dim_cliente_id_cliente_data_efetiva_key UNIQUE (id_cliente, data_efetiva);


--
-- Name: dim_cliente dim_cliente_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_cliente
    ADD CONSTRAINT dim_cliente_pkey PRIMARY KEY (chave_cliente);


--
-- Name: dim_data dim_data_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_data
    ADD CONSTRAINT dim_data_pkey PRIMARY KEY (chave_data);


--
-- Name: dim_metodo_envio dim_metodo_envio_id_metodo_envio_key; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_metodo_envio
    ADD CONSTRAINT dim_metodo_envio_id_metodo_envio_key UNIQUE (id_metodo_envio);


--
-- Name: dim_metodo_envio dim_metodo_envio_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_metodo_envio
    ADD CONSTRAINT dim_metodo_envio_pkey PRIMARY KEY (chave_metodo_envio);


--
-- Name: dim_produto dim_produto_id_produto_data_efetiva_key; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_produto
    ADD CONSTRAINT dim_produto_id_produto_data_efetiva_key UNIQUE (id_produto, data_efetiva);


--
-- Name: dim_produto dim_produto_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_produto
    ADD CONSTRAINT dim_produto_pkey PRIMARY KEY (chave_produto);


--
-- Name: dim_promocao dim_promocao_id_oferta_especial_key; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_promocao
    ADD CONSTRAINT dim_promocao_id_oferta_especial_key UNIQUE (id_oferta_especial);


--
-- Name: dim_promocao dim_promocao_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_promocao
    ADD CONSTRAINT dim_promocao_pkey PRIMARY KEY (chave_promocao);


--
-- Name: dim_territorio dim_territorio_id_territorio_key; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_territorio
    ADD CONSTRAINT dim_territorio_id_territorio_key UNIQUE (id_territorio);


--
-- Name: dim_territorio dim_territorio_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_territorio
    ADD CONSTRAINT dim_territorio_pkey PRIMARY KEY (chave_territorio);


--
-- Name: dim_vendedor dim_vendedor_id_funcionario_data_efetiva_key; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_vendedor
    ADD CONSTRAINT dim_vendedor_id_funcionario_data_efetiva_key UNIQUE (id_funcionario, data_efetiva);


--
-- Name: dim_vendedor dim_vendedor_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.dim_vendedor
    ADD CONSTRAINT dim_vendedor_pkey PRIMARY KEY (chave_vendedor);


--
-- Name: fato_vendas fato_vendas_id_detalhe_pedido_key; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_id_detalhe_pedido_key UNIQUE (id_detalhe_pedido);


--
-- Name: fato_vendas fato_vendas_pkey; Type: CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_pkey PRIMARY KEY (chave_venda);


--
-- Name: ix_dim_cliente_bk_vigente; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_dim_cliente_bk_vigente ON dw.dim_cliente USING btree (id_cliente) WHERE eh_vigente;


--
-- Name: ix_dim_produto_bk_vigente; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_dim_produto_bk_vigente ON dw.dim_produto USING btree (id_produto) WHERE eh_vigente;


--
-- Name: ix_dim_vendedor_bk_vigente; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_dim_vendedor_bk_vigente ON dw.dim_vendedor USING btree (id_funcionario) WHERE eh_vigente;


--
-- Name: ix_fato_vendas_cliente; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_fato_vendas_cliente ON dw.fato_vendas USING btree (chave_cliente);


--
-- Name: ix_fato_vendas_data_pedido; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_fato_vendas_data_pedido ON dw.fato_vendas USING btree (chave_data_pedido);


--
-- Name: ix_fato_vendas_produto; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_fato_vendas_produto ON dw.fato_vendas USING btree (chave_produto);


--
-- Name: ix_fato_vendas_territorio; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_fato_vendas_territorio ON dw.fato_vendas USING btree (chave_territorio);


--
-- Name: ix_fato_vendas_vendedor; Type: INDEX; Schema: dw; Owner: -
--

CREATE INDEX ix_fato_vendas_vendedor ON dw.fato_vendas USING btree (chave_vendedor);


--
-- Name: fato_vendas fato_vendas_chave_cliente_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_cliente_fkey FOREIGN KEY (chave_cliente) REFERENCES dw.dim_cliente(chave_cliente);


--
-- Name: fato_vendas fato_vendas_chave_data_envio_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_data_envio_fkey FOREIGN KEY (chave_data_envio) REFERENCES dw.dim_data(chave_data);


--
-- Name: fato_vendas fato_vendas_chave_data_pedido_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_data_pedido_fkey FOREIGN KEY (chave_data_pedido) REFERENCES dw.dim_data(chave_data);


--
-- Name: fato_vendas fato_vendas_chave_data_vencimento_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_data_vencimento_fkey FOREIGN KEY (chave_data_vencimento) REFERENCES dw.dim_data(chave_data);


--
-- Name: fato_vendas fato_vendas_chave_metodo_envio_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_metodo_envio_fkey FOREIGN KEY (chave_metodo_envio) REFERENCES dw.dim_metodo_envio(chave_metodo_envio);


--
-- Name: fato_vendas fato_vendas_chave_produto_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_produto_fkey FOREIGN KEY (chave_produto) REFERENCES dw.dim_produto(chave_produto);


--
-- Name: fato_vendas fato_vendas_chave_promocao_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_promocao_fkey FOREIGN KEY (chave_promocao) REFERENCES dw.dim_promocao(chave_promocao);


--
-- Name: fato_vendas fato_vendas_chave_territorio_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_territorio_fkey FOREIGN KEY (chave_territorio) REFERENCES dw.dim_territorio(chave_territorio);


--
-- Name: fato_vendas fato_vendas_chave_vendedor_fkey; Type: FK CONSTRAINT; Schema: dw; Owner: -
--

ALTER TABLE ONLY dw.fato_vendas
    ADD CONSTRAINT fato_vendas_chave_vendedor_fkey FOREIGN KEY (chave_vendedor) REFERENCES dw.dim_vendedor(chave_vendedor);


--
-- PostgreSQL database dump complete
--

\unrestrict lPprsCRKa3CFgZpLfvwjHVqOXmOk82KzN68lOdIuyJ3rGKC8epbyj1Ds1hvfZP3

