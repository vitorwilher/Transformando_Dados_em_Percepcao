# Modelo Lógico — Negociação de Bolsa de Valores

> Esquema relacional textual derivado do [modelo conceitual](../conceitual/modelo.md).
> Notação: `Tabela (atributo PK, atributo, atributo FK → TabelaReferenciada)`.
> Esta versão serve como **referência** para o BrModelo gerar o `.brM3` lógico e o `.png`.

---

## 1. Esquema relacional

```
Investidor (
    id_investidor       PK,
    documento           UNIQUE NOT NULL,
    tipo                NOT NULL CHECK IN ('PF','PJ'),
    nome                NOT NULL,
    email,
    telefone
)

Empresa (
    id_empresa          PK,
    nome_empresa        NOT NULL,
    setor,
    valor_mercado       CHECK >= 0
)

Acao (
    ticker              PK,
    id_empresa          NOT NULL FK → Empresa(id_empresa)
)

Negociacao (
    id_negociacao       PK,
    id_investidor       NOT NULL FK → Investidor(id_investidor),
    ticker              NOT NULL FK → Acao(ticker),
    data_hora           NOT NULL,
    tipo_operacao       NOT NULL CHECK IN ('COMPRA','VENDA'),
    quantidade          NOT NULL CHECK > 0,
    valor_unitario      NOT NULL CHECK > 0
)

HistoricoCotacao (
    ticker              PK FK → Acao(ticker),
    data_hora           PK,
    valor               NOT NULL CHECK > 0
)

SaldoCarteira (
    id_investidor       PK FK → Investidor(id_investidor),
    ticker              PK FK → Acao(ticker),
    quantidade          NOT NULL CHECK >= 0
)
```

---

## 2. Mapeamento ER → Relacional

| Construto conceitual | Tradução lógica |
|---|---|
| Entidade **Investidor** | Tabela `Investidor` com PK surrogate. |
| Entidade **Empresa** | Tabela `Empresa` com PK surrogate. |
| Entidade **Ação** | Tabela `Acao` com PK natural (`ticker`). |
| Relacionamento R1 (Empresa 1:N Ação) | FK `Acao.id_empresa → Empresa(id_empresa)`. |
| Entidade associativa **Negociação** (R2 + R3) | Tabela `Negociacao` com PK surrogate e duas FKs (`id_investidor`, `ticker`) + atributos próprios. |
| Entidade fraca **Histórico de Cotação** (R4) | Tabela `HistoricoCotacao` com **PK composta** `(ticker, data_hora)`; `ticker` é FK. |
| Relacionamento N:M com atributo **Saldo de Carteira** (R5 + R6) | Tabela `SaldoCarteira` com PK composta `(id_investidor, ticker)`, ambas FKs. |

---

## 3. Índices propostos (otimização)

Além dos índices implícitos das PKs e da `UNIQUE` de `Investidor.documento`, planejamos:

| Índice | Tabela | Colunas | Justificativa |
|---|---|---|---|
| `idx_negociacao_investidor` | Negociacao | `id_investidor` | *Joins* frequentes para extrato/posição. |
| `idx_negociacao_ticker_data` | Negociacao | `ticker, data_hora` | Histórico de negociações por ação. |
| `idx_cotacao_data` | HistoricoCotacao | `data_hora` | Consultas "última cotação até X". |
| `idx_acao_empresa` | Acao | `id_empresa` | *Join* Empresa × Ação. |

---

## 4. Diferenças entre conceitual e lógico

- **PK natural vs. surrogate:** Investidor e Empresa ganharam PK artificial; Ação manteve `ticker` por ser único e curto.
- **Cardinalidades como FKs:** todos os relacionamentos 1:N viraram FK na entidade do lado N. Os N:M com atributo viraram tabelas próprias.
- **Domínios fechados:** atributos `tipo` e `tipo_operacao` documentados como `CHECK IN (...)` — podem virar `ENUM` no PostgreSQL, mas mantemos `CHECK` por portabilidade.

---

## 5. Próximo passo

Implementar o esquema acima como [`../fisico/ddl.sql`](../fisico/ddl.sql) em PostgreSQL, com *trigger* de manutenção do `SaldoCarteira`.
