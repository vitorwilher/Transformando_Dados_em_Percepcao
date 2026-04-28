-- =====================================================================
-- DQL — Consultas que validam e exploram o modelo
-- SGBD: PostgreSQL 13+
-- Pré-requisito: rodar ddl.sql e dml.sql antes.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Q1. Posição atual da carteira por investidor
--     (valida o trigger: o saldo deve refletir a soma das compras
--      menos as vendas)
-- ---------------------------------------------------------------------
SELECT i.nome,
       i.tipo,
       sc.ticker,
       sc.quantidade
  FROM SaldoCarteira sc
  JOIN Investidor i ON i.id_investidor = sc.id_investidor
 ORDER BY i.nome, sc.ticker;

-- ---------------------------------------------------------------------
-- Q2. Patrimônio atual de cada investidor
--     (valoriza a carteira pela cotação mais recente de cada ação)
-- ---------------------------------------------------------------------
WITH ultima_cotacao AS (
    SELECT DISTINCT ON (ticker)
           ticker,
           valor       AS preco_atual,
           data_hora   AS data_cotacao
      FROM HistoricoCotacao
     ORDER BY ticker, data_hora DESC
)
SELECT i.nome,
       i.tipo,
       SUM(sc.quantidade * uc.preco_atual)   AS patrimonio_brl,
       COUNT(*)                              AS ativos_distintos
  FROM SaldoCarteira sc
  JOIN Investidor    i  ON i.id_investidor = sc.id_investidor
  JOIN ultima_cotacao uc ON uc.ticker      = sc.ticker
 GROUP BY i.nome, i.tipo
 ORDER BY patrimonio_brl DESC;

-- ---------------------------------------------------------------------
-- Q3. Histórico de negociações de uma ação específica (PETR4)
--     ordenado por data
-- ---------------------------------------------------------------------
SELECT n.data_hora,
       i.nome                AS investidor,
       n.tipo_operacao,
       n.quantidade,
       n.valor_unitario,
       (n.quantidade * n.valor_unitario)::NUMERIC(18,2) AS valor_total
  FROM Negociacao n
  JOIN Investidor i ON i.id_investidor = n.id_investidor
 WHERE n.ticker = 'PETR4'
 ORDER BY n.data_hora;

-- ---------------------------------------------------------------------
-- Q4. Top investidores por volume financeiro negociado
--     (independente de compra/venda)
-- ---------------------------------------------------------------------
SELECT i.nome,
       i.tipo,
       COUNT(*)                                                    AS qtd_negociacoes,
       SUM(n.quantidade * n.valor_unitario)::NUMERIC(18,2)         AS volume_brl
  FROM Negociacao n
  JOIN Investidor i ON i.id_investidor = n.id_investidor
 GROUP BY i.nome, i.tipo
 ORDER BY volume_brl DESC;

-- ---------------------------------------------------------------------
-- Q5. Série temporal de cotação de uma ação com variação
--     (LAG calcula a variação contra o ponto anterior)
-- ---------------------------------------------------------------------
SELECT data_hora,
       valor,
       LAG(valor) OVER (ORDER BY data_hora)                      AS valor_anterior,
       (valor - LAG(valor) OVER (ORDER BY data_hora))::NUMERIC(18,4) AS variacao,
       ROUND( ( (valor / NULLIF(LAG(valor) OVER (ORDER BY data_hora), 0)) - 1 ) * 100, 2 ) AS variacao_pct
  FROM HistoricoCotacao
 WHERE ticker = 'PETR4'
 ORDER BY data_hora;

-- ---------------------------------------------------------------------
-- Q6. Volume diário negociado por ação
--     (agregação por dia e ticker)
-- ---------------------------------------------------------------------
SELECT DATE(data_hora)                                            AS dia,
       ticker,
       COUNT(*)                                                   AS qtd_negociacoes,
       SUM(quantidade)                                            AS qtd_acoes,
       SUM(quantidade * valor_unitario)::NUMERIC(18,2)            AS volume_brl
  FROM Negociacao
 GROUP BY DATE(data_hora), ticker
 ORDER BY dia, ticker;

-- ---------------------------------------------------------------------
-- Q7. Empresas com mais de uma ação listada
--     (valida a decisão D2: Empresa 1:N Ação)
-- ---------------------------------------------------------------------
SELECT e.nome_empresa,
       e.setor,
       COUNT(a.ticker)                       AS qtd_acoes,
       STRING_AGG(a.ticker, ', ' ORDER BY a.ticker) AS tickers
  FROM Empresa e
  JOIN Acao    a ON a.id_empresa = e.id_empresa
 GROUP BY e.nome_empresa, e.setor
HAVING COUNT(a.ticker) > 1
 ORDER BY qtd_acoes DESC;

-- ---------------------------------------------------------------------
-- Q8. Patrimônio retrospectivo de um investidor (Vitor) em uma data D
--     Reconstrói a posição até D somando negociações até essa data,
--     e valoriza pela cotação mais recente até D.
-- ---------------------------------------------------------------------
WITH parametros AS (
    SELECT TIMESTAMP '2026-04-22 23:59:59' AS data_corte,
           '12345678901'::VARCHAR          AS doc_investidor
),
posicao_em_d AS (
    SELECT n.ticker,
           SUM(CASE WHEN n.tipo_operacao = 'COMPRA' THEN  n.quantidade
                    WHEN n.tipo_operacao = 'VENDA'  THEN -n.quantidade END) AS quantidade
      FROM Negociacao n
      JOIN Investidor i ON i.id_investidor = n.id_investidor
      JOIN parametros p ON TRUE
     WHERE i.documento = p.doc_investidor
       AND n.data_hora <= p.data_corte
     GROUP BY n.ticker
    HAVING SUM(CASE WHEN n.tipo_operacao = 'COMPRA' THEN  n.quantidade
                    WHEN n.tipo_operacao = 'VENDA'  THEN -n.quantidade END) > 0
),
cotacao_em_d AS (
    SELECT DISTINCT ON (hc.ticker)
           hc.ticker,
           hc.valor,
           hc.data_hora
      FROM HistoricoCotacao hc
      JOIN parametros p ON TRUE
     WHERE hc.data_hora <= p.data_corte
     ORDER BY hc.ticker, hc.data_hora DESC
)
SELECT pd.ticker,
       pd.quantidade,
       cd.valor                                        AS preco_em_d,
       (pd.quantidade * cd.valor)::NUMERIC(18,2)       AS posicao_brl,
       cd.data_hora                                    AS cotacao_referencia
  FROM posicao_em_d pd
  JOIN cotacao_em_d cd ON cd.ticker = pd.ticker
 ORDER BY pd.ticker;
