-- =====================================================================
-- DDL — Negociação de Bolsa de Valores
-- SGBD: PostgreSQL 13+
-- Disciplina: Transformando Dados em Percepção (TDP) — Prof. Anderson Nascimento
-- Autor: Vitor Wilher
-- =====================================================================
-- Este script é idempotente: pode ser reexecutado sem erros.
-- Drops em ordem inversa de dependência.
-- =====================================================================

DROP TRIGGER IF EXISTS trg_atualiza_saldo_carteira ON Negociacao;
DROP FUNCTION IF EXISTS fn_atualiza_saldo_carteira();

DROP TABLE IF EXISTS SaldoCarteira;
DROP TABLE IF EXISTS HistoricoCotacao;
DROP TABLE IF EXISTS Negociacao;
DROP TABLE IF EXISTS Acao;
DROP TABLE IF EXISTS Empresa;
DROP TABLE IF EXISTS Investidor;

-- ---------------------------------------------------------------------
-- Investidor
-- ---------------------------------------------------------------------
CREATE TABLE Investidor (
    id_investidor   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    documento       VARCHAR(14)  NOT NULL UNIQUE,
    tipo            CHAR(2)      NOT NULL,
    nome            VARCHAR(120) NOT NULL,
    email           VARCHAR(120),
    telefone        VARCHAR(20),
    CONSTRAINT chk_investidor_tipo
        CHECK (tipo IN ('PF','PJ')),
    CONSTRAINT chk_investidor_documento_tamanho
        CHECK ( (tipo = 'PF' AND CHAR_LENGTH(documento) = 11)
             OR (tipo = 'PJ' AND CHAR_LENGTH(documento) = 14) )
);

COMMENT ON TABLE  Investidor             IS 'Pessoa física ou jurídica que negocia ações.';
COMMENT ON COLUMN Investidor.documento   IS 'CPF (11 dígitos) se tipo=PF; CNPJ (14 dígitos) se tipo=PJ.';

-- ---------------------------------------------------------------------
-- Empresa
-- ---------------------------------------------------------------------
CREATE TABLE Empresa (
    id_empresa      BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nome_empresa    VARCHAR(120)   NOT NULL,
    setor           VARCHAR(60),
    valor_mercado   NUMERIC(18,2)  CHECK (valor_mercado IS NULL OR valor_mercado >= 0)
);

COMMENT ON TABLE  Empresa               IS 'Empresa listada na bolsa que emite ações.';
COMMENT ON COLUMN Empresa.valor_mercado IS 'Snapshot atual do valor de mercado em R$. Histórico de preços fica em HistoricoCotacao.';

-- ---------------------------------------------------------------------
-- Acao
-- ---------------------------------------------------------------------
CREATE TABLE Acao (
    ticker          VARCHAR(10)  PRIMARY KEY,
    id_empresa      BIGINT       NOT NULL,
    CONSTRAINT fk_acao_empresa
        FOREIGN KEY (id_empresa) REFERENCES Empresa(id_empresa)
);

CREATE INDEX idx_acao_empresa ON Acao(id_empresa);

COMMENT ON TABLE  Acao         IS 'Papel emitido por uma empresa, identificado pelo ticker.';
COMMENT ON COLUMN Acao.ticker  IS 'Código de negociação na bolsa (ex.: PETR4, VALE3).';

-- ---------------------------------------------------------------------
-- Negociacao
-- ---------------------------------------------------------------------
CREATE TABLE Negociacao (
    id_negociacao   BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_investidor   BIGINT         NOT NULL,
    ticker          VARCHAR(10)    NOT NULL,
    data_hora       TIMESTAMP      NOT NULL,
    tipo_operacao   VARCHAR(7)     NOT NULL,
    quantidade      INTEGER        NOT NULL,
    valor_unitario  NUMERIC(18,4)  NOT NULL,
    CONSTRAINT fk_negociacao_investidor
        FOREIGN KEY (id_investidor) REFERENCES Investidor(id_investidor),
    CONSTRAINT fk_negociacao_acao
        FOREIGN KEY (ticker) REFERENCES Acao(ticker),
    CONSTRAINT chk_negociacao_tipo
        CHECK (tipo_operacao IN ('COMPRA','VENDA')),
    CONSTRAINT chk_negociacao_quantidade
        CHECK (quantidade > 0),
    CONSTRAINT chk_negociacao_valor
        CHECK (valor_unitario > 0)
);

CREATE INDEX idx_negociacao_investidor       ON Negociacao(id_investidor);
CREATE INDEX idx_negociacao_ticker_data      ON Negociacao(ticker, data_hora);

COMMENT ON TABLE Negociacao IS 'Operação de compra ou venda de uma ação por um investidor (entidade associativa).';

-- ---------------------------------------------------------------------
-- HistoricoCotacao
-- ---------------------------------------------------------------------
CREATE TABLE HistoricoCotacao (
    ticker          VARCHAR(10)    NOT NULL,
    data_hora       TIMESTAMP      NOT NULL,
    valor           NUMERIC(18,4)  NOT NULL,
    CONSTRAINT pk_historico_cotacao
        PRIMARY KEY (ticker, data_hora),
    CONSTRAINT fk_historico_acao
        FOREIGN KEY (ticker) REFERENCES Acao(ticker),
    CONSTRAINT chk_historico_valor
        CHECK (valor > 0)
);

CREATE INDEX idx_cotacao_data ON HistoricoCotacao(data_hora);

COMMENT ON TABLE HistoricoCotacao IS 'Snapshots do preço de cada ação ao longo do tempo (séries temporais).';

-- ---------------------------------------------------------------------
-- SaldoCarteira
-- ---------------------------------------------------------------------
CREATE TABLE SaldoCarteira (
    id_investidor   BIGINT       NOT NULL,
    ticker          VARCHAR(10)  NOT NULL,
    quantidade      INTEGER      NOT NULL,
    CONSTRAINT pk_saldo_carteira
        PRIMARY KEY (id_investidor, ticker),
    CONSTRAINT fk_saldo_investidor
        FOREIGN KEY (id_investidor) REFERENCES Investidor(id_investidor),
    CONSTRAINT fk_saldo_acao
        FOREIGN KEY (ticker) REFERENCES Acao(ticker),
    CONSTRAINT chk_saldo_quantidade
        CHECK (quantidade >= 0)
);

COMMENT ON TABLE SaldoCarteira IS 'Posição atual (quantidade) de cada investidor por ação. Atualizado automaticamente via trigger em Negociacao.';

-- =====================================================================
-- Trigger de manutenção automática do Saldo de Carteira
-- =====================================================================
-- Decisão D4 do conceitual: SaldoCarteira é tabela materializada.
-- A cada nova Negociacao:
--   COMPRA → soma quantidade ao saldo (UPSERT)
--   VENDA  → subtrai quantidade do saldo
-- Se a venda deixaria o saldo negativo, levanta exceção.
-- =====================================================================

CREATE OR REPLACE FUNCTION fn_atualiza_saldo_carteira()
RETURNS TRIGGER AS $$
DECLARE
    qtd_atual INTEGER;
BEGIN
    IF NEW.tipo_operacao = 'COMPRA' THEN
        INSERT INTO SaldoCarteira (id_investidor, ticker, quantidade)
        VALUES (NEW.id_investidor, NEW.ticker, NEW.quantidade)
        ON CONFLICT (id_investidor, ticker)
        DO UPDATE SET quantidade = SaldoCarteira.quantidade + EXCLUDED.quantidade;

    ELSIF NEW.tipo_operacao = 'VENDA' THEN
        SELECT quantidade INTO qtd_atual
          FROM SaldoCarteira
         WHERE id_investidor = NEW.id_investidor
           AND ticker        = NEW.ticker;

        IF qtd_atual IS NULL OR qtd_atual < NEW.quantidade THEN
            RAISE EXCEPTION
              'Venda inválida: investidor % não possui % ações de % (saldo atual = %)',
              NEW.id_investidor, NEW.quantidade, NEW.ticker, COALESCE(qtd_atual, 0);
        END IF;

        UPDATE SaldoCarteira
           SET quantidade = quantidade - NEW.quantidade
         WHERE id_investidor = NEW.id_investidor
           AND ticker        = NEW.ticker;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_atualiza_saldo_carteira
AFTER INSERT ON Negociacao
FOR EACH ROW
EXECUTE FUNCTION fn_atualiza_saldo_carteira();
