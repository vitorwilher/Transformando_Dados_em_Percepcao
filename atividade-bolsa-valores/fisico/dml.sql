-- =====================================================================
-- DML — Massa de teste para o modelo de Negociação de Bolsa de Valores
-- SGBD: PostgreSQL 13+
-- Pré-requisito: rodar ddl.sql antes.
-- =====================================================================
-- Cobertura:
--   - Investidores PF e PJ
--   - Empresa com 1 ação e Empresa com 2 ações (ON e PN)
--   - Negociações de COMPRA e VENDA
--   - Histórico de cotação com vários pontos por ação
--   - SaldoCarteira é populado automaticamente pelo trigger.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Investidores
-- ---------------------------------------------------------------------
INSERT INTO Investidor (documento, tipo, nome, email, telefone) VALUES
    ('12345678901',   'PF', 'Vitor Wilher',          'vitor@example.com',     '+5521999990001'),
    ('98765432100',   'PF', 'Maria Souza',           'maria@example.com',     '+5521999990002'),
    ('12345678000199','PJ', 'Análise Macro Ltda',    'contato@analisemacro.com.br', '+5521999990003'),
    ('98765432000188','PJ', 'Investimentos Alpha SA','contato@alpha.com.br',  '+5521999990004');

-- ---------------------------------------------------------------------
-- Empresas
-- ---------------------------------------------------------------------
INSERT INTO Empresa (nome_empresa, setor, valor_mercado) VALUES
    ('Petróleo Brasileiro S.A. — Petrobras', 'Energia',    520000000000.00),
    ('Vale S.A.',                            'Mineração',  340000000000.00),
    ('Itaú Unibanco Holding S.A.',           'Financeiro', 310000000000.00);

-- ---------------------------------------------------------------------
-- Ações (mostra que uma Empresa pode ter várias Ações: PETR3 e PETR4, ITUB3 e ITUB4)
-- ---------------------------------------------------------------------
INSERT INTO Acao (ticker, id_empresa) VALUES
    ('PETR3', (SELECT id_empresa FROM Empresa WHERE nome_empresa LIKE 'Petróleo%')),
    ('PETR4', (SELECT id_empresa FROM Empresa WHERE nome_empresa LIKE 'Petróleo%')),
    ('VALE3', (SELECT id_empresa FROM Empresa WHERE nome_empresa = 'Vale S.A.')),
    ('ITUB3', (SELECT id_empresa FROM Empresa WHERE nome_empresa LIKE 'Itaú%')),
    ('ITUB4', (SELECT id_empresa FROM Empresa WHERE nome_empresa LIKE 'Itaú%'));

-- ---------------------------------------------------------------------
-- Histórico de Cotação (séries temporais)
-- ---------------------------------------------------------------------
INSERT INTO HistoricoCotacao (ticker, data_hora, valor) VALUES
    ('PETR4', '2026-04-20 10:00:00', 38.5000),
    ('PETR4', '2026-04-20 14:00:00', 39.1000),
    ('PETR4', '2026-04-21 10:00:00', 39.4000),
    ('PETR4', '2026-04-22 10:00:00', 40.0000),
    ('PETR4', '2026-04-23 10:00:00', 39.8000),
    ('PETR4', '2026-04-24 10:00:00', 40.5000),
    ('PETR3', '2026-04-20 10:00:00', 41.2000),
    ('PETR3', '2026-04-22 10:00:00', 42.1000),
    ('PETR3', '2026-04-24 10:00:00', 42.9000),
    ('VALE3', '2026-04-20 10:00:00', 65.0000),
    ('VALE3', '2026-04-22 10:00:00', 66.5000),
    ('VALE3', '2026-04-24 10:00:00', 67.2000),
    ('ITUB4', '2026-04-20 10:00:00', 32.0000),
    ('ITUB4', '2026-04-22 10:00:00', 32.8000),
    ('ITUB4', '2026-04-24 10:00:00', 33.5000),
    ('ITUB3', '2026-04-22 10:00:00', 30.4000);

-- ---------------------------------------------------------------------
-- Negociações (o trigger atualiza SaldoCarteira automaticamente)
-- ---------------------------------------------------------------------
-- Vitor (PF) compra ações
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'PETR4', '2026-04-20 10:15:00', 'COMPRA', 100, 38.5000 FROM Investidor WHERE documento = '12345678901';
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'PETR4', '2026-04-22 10:30:00', 'COMPRA', 200, 40.0000 FROM Investidor WHERE documento = '12345678901';
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'VALE3', '2026-04-22 11:00:00', 'COMPRA', 50,  66.5000 FROM Investidor WHERE documento = '12345678901';
-- Vitor vende parte da PETR4
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'PETR4', '2026-04-24 11:00:00', 'VENDA',  100, 40.5000 FROM Investidor WHERE documento = '12345678901';
-- Saldo final esperado de Vitor: PETR4 = 200, VALE3 = 50

-- Maria (PF) compra ações
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'ITUB4', '2026-04-20 11:00:00', 'COMPRA', 300, 32.0000 FROM Investidor WHERE documento = '98765432100';
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'PETR3', '2026-04-22 11:30:00', 'COMPRA', 100, 42.1000 FROM Investidor WHERE documento = '98765432100';
-- Saldo final esperado de Maria: ITUB4 = 300, PETR3 = 100

-- Análise Macro (PJ) compra e vende
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'VALE3', '2026-04-20 12:00:00', 'COMPRA', 500, 65.0000 FROM Investidor WHERE documento = '12345678000199';
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'VALE3', '2026-04-24 12:00:00', 'VENDA',  200, 67.2000 FROM Investidor WHERE documento = '12345678000199';
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'PETR4', '2026-04-21 10:30:00', 'COMPRA', 1000, 39.4000 FROM Investidor WHERE documento = '12345678000199';
-- Saldo final esperado de Análise Macro: VALE3 = 300, PETR4 = 1000

-- Alpha (PJ) compra
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'ITUB3', '2026-04-22 14:00:00', 'COMPRA', 800, 30.4000 FROM Investidor WHERE documento = '98765432000188';
INSERT INTO Negociacao (id_investidor, ticker, data_hora, tipo_operacao, quantidade, valor_unitario)
SELECT id_investidor, 'PETR3', '2026-04-24 14:30:00', 'COMPRA', 250, 42.9000 FROM Investidor WHERE documento = '98765432000188';
-- Saldo final esperado de Alpha: ITUB3 = 800, PETR3 = 250
