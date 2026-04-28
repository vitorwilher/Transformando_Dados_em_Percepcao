# Modelo Conceitual — Negociação de Bolsa de Valores

> Documento textual descritivo do modelo conceitual (entidades, atributos e relacionamentos).
> Esta versão serve como **especificação** para construção do diagrama no **BrModelo** (`modelo.brM3` + `modelo.png`).

---

## 0. Diagrama de referência (Mermaid)

Diagrama ER em Mermaid para servir de **guia visual** ao desenhar no BrModelo. Renderiza nativamente no GitHub e em qualquer visualizador Markdown com suporte a Mermaid.

```mermaid
erDiagram
    EMPRESA ||--o{ ACAO : emite
    INVESTIDOR ||--o{ NEGOCIACAO : realiza
    ACAO ||--o{ NEGOCIACAO : negociada
    ACAO ||--o{ HISTORICO_COTACAO : tem
    INVESTIDOR ||--o{ SALDO_CARTEIRA : possui
    ACAO ||--o{ SALDO_CARTEIRA : compoe

    INVESTIDOR {
        bigint id_investidor PK
        string documento UK
        string tipo
        string nome
        string email
        string telefone
    }
    EMPRESA {
        bigint id_empresa PK
        string nome_empresa
        string setor
        decimal valor_mercado
    }
    ACAO {
        string ticker PK
        bigint id_empresa FK
    }
    NEGOCIACAO {
        bigint id_negociacao PK
        bigint id_investidor FK
        string ticker FK
        timestamp data_hora
        string tipo_operacao
        int quantidade
        decimal valor_unitario
    }
    HISTORICO_COTACAO {
        string ticker PK
        timestamp data_hora PK
        decimal valor
    }
    SALDO_CARTEIRA {
        bigint id_investidor PK
        string ticker PK
        int quantidade
    }
```

> **Notas de leitura do diagrama:**
> - Todas as relações são `1:N` (cardinalidade `||--o{` em Mermaid).
> - Em `HISTORICO_COTACAO` e `SALDO_CARTEIRA`, os atributos marcados como `PK` formam **chave composta** e também são `FK` para a entidade-origem da seta. (O Mermaid não suporta `PK+FK` simultâneos no mesmo atributo — a FK é inferida do relacionamento.)
> - Domínios dos enums: `INVESTIDOR.tipo ∈ {PF, PJ}`; `NEGOCIACAO.tipo_operacao ∈ {COMPRA, VENDA}`. Detalhes na tabela de cada entidade abaixo.
>
> **Como usar no BrModelo:** abrir este arquivo no VS Code (com a extensão *Markdown Preview Mermaid Support*) ou no GitHub lado a lado com o BrModelo, e transcrever cada caixa/relacionamento.

---

## 1. Entidades

### 1.1 Investidor

Pessoa física ou jurídica que negocia ações.

| Atributo | Domínio | Observações |
|---|---|---|
| `id_investidor` *(PK)* | inteiro | Chave artificial (surrogate). Ver decisão D1 abaixo. |
| `documento` | string(14) | CPF (11 dígitos) ou CNPJ (14 dígitos), conforme `tipo`. **Único**. |
| `tipo` | enum {`PF`, `PJ`} | Discriminador entre pessoa física e jurídica. |
| `nome` | string(120) | Nome completo (PF) ou razão social (PJ). |
| `email` | string(120) | Contato. |
| `telefone` | string(20) | Contato. |

### 1.2 Empresa

Empresa listada na bolsa que emite ações.

| Atributo | Domínio | Observações |
|---|---|---|
| `id_empresa` *(PK)* | inteiro | Chave artificial. |
| `nome_empresa` | string(120) | Razão social ou nome de pregão. |
| `setor` | string(60) | Setor de atuação (ex.: "Financeiro", "Energia"). |
| `valor_mercado` | decimal(18,2) | Valor de mercado em R$. Ver decisão D3. |

### 1.3 Ação

Papel emitido por uma Empresa, identificado pelo *ticker*.

| Atributo | Domínio | Observações |
|---|---|---|
| `ticker` *(PK)* | string(10) | Código de negociação (ex.: `PETR4`, `VALE3`). PK natural. |
| `id_empresa` *(FK)* | inteiro | Empresa emissora. |

> **Decisão D2:** o enunciado é ambíguo sobre se Empresa e Ação são entidades distintas ou um único conceito. Optamos por **separar**, porque uma mesma empresa pode emitir múltiplas classes de ações (ex.: PETR3 ON e PETR4 PN). Mantém o modelo flexível.

### 1.4 Negociação

Operação de compra ou venda de uma ação por um investidor.

| Atributo | Domínio | Observações |
|---|---|---|
| `id_negociacao` *(PK)* | inteiro | Chave artificial. |
| `id_investidor` *(FK)* | inteiro | Quem negociou. |
| `ticker` *(FK)* | string(10) | Ação negociada. |
| `data_hora` | timestamp | Momento da transação. |
| `tipo_operacao` | enum {`COMPRA`, `VENDA`} | |
| `quantidade` | inteiro | Número de ações (ações brasileiras são inteiras). |
| `valor_unitario` | decimal(18,4) | Preço unitário no momento da negociação. |

> Negociação é uma **entidade associativa** que materializa o relacionamento N:M entre Investidor e Ação, com atributos próprios.

### 1.5 Histórico de Cotação

Snapshots do preço de uma ação ao longo do tempo.

| Atributo | Domínio | Observações |
|---|---|---|
| `ticker` *(PK, FK)* | string(10) | Ação. |
| `data_hora` *(PK)* | timestamp | Momento da cotação. |
| `valor` | decimal(18,4) | Preço unitário cotado. |

> **PK composta** `(ticker, data_hora)`: cada ação tem no máximo uma cotação por instante. Permite séries temporais.

### 1.6 Saldo de Carteira

Posição atual (quantidade de ações) de cada investidor por ação.

| Atributo | Domínio | Observações |
|---|---|---|
| `id_investidor` *(PK, FK)* | inteiro | |
| `ticker` *(PK, FK)* | string(10) | |
| `quantidade` | inteiro | Quantidade atual de ações na carteira (≥ 0). |

> **Decisão D4:** o enunciado diz que o saldo "deve ser atualizado a partir das negociações". Modelamos como **tabela materializada** (não *view*), atualizada por *trigger* na tabela Negociação. Justificativa: o enunciado pede o saldo como entidade observável, e a forma mais limpa em SQL acadêmico é manter a tabela com sincronização automática.

---

## 2. Relacionamentos

| # | Entidade A | Card | Verbo | Card | Entidade B | Atributos do relacionamento |
|---|---|---:|---|---:|---|---|
| R1 | Empresa | (1,1) | **emite** | (1,N) | Ação | — |
| R2 | Investidor | (1,N) | **realiza** | (1,1) | Negociação | — |
| R3 | Ação | (1,N) | **é objeto de** | (1,1) | Negociação | — |
| R4 | Ação | (1,1) | **tem** | (0,N) | Histórico de Cotação | — |
| R5 | Investidor | (1,1) | **possui** | (0,N) | Saldo de Carteira | — |
| R6 | Ação | (1,1) | **compõe** | (0,N) | Saldo de Carteira | — |

**Notas de cardinalidade:**
- R1: toda Ação pertence a exatamente uma Empresa; uma Empresa emite uma ou mais Ações (no mínimo uma para fazer sentido estar listada).
- R2 + R3: Negociação é fraca/associativa — não existe sem Investidor e Ação.
- R4: uma Ação pode existir sem cotações (recém-listada), por isso (0,N).
- R5 + R6: Saldo de Carteira só existe quando há posição — investidor pode não ter nenhuma ação ainda.

---

## 3. Decisões de modelagem

| ID | Decisão | Justificativa |
|---|---|---|
| **D1** | Investidor com PK surrogate (`id_investidor`) e `documento` como atributo único | Evita complicação de PK variável (CPF tem 11 dígitos, CNPJ tem 14). Facilita FKs em outras tabelas. Alternativa rejeitada: super/subtipo (PF/PJ) — overhead alto para o escopo da atividade. |
| **D2** | Empresa e Ação como entidades distintas (1:N) | Reflete a realidade do mercado: uma empresa pode ter várias classes de ações (ON, PN, UNIT). |
| **D3** | `valor_mercado` da Empresa como atributo simples (não histórico) | O enunciado pede "valor de mercado" sem mencionar histórico — assumimos snapshot atual. Histórico fica restrito à Cotação da Ação. |
| **D4** | Saldo de Carteira como tabela materializada com *trigger* | O enunciado quer saldo "atualizado a partir das negociações" — *trigger* mantém consistência sem responsabilizar a aplicação. |
| **D5** | `ticker` como PK natural da Ação | Curto, único, imutável e amplamente usado em consultas — evita *join* desnecessário em `Negociação` e `Cotação`. |
| **D6** | `tipo_operacao` e `tipo` (investidor) como enums | Domínios fechados — evita inconsistência por digitação livre. |
| **D7** | `quantidade` como inteiro | Ações brasileiras são negociadas em unidades inteiras (com lotes-padrão de 100). Fracionário só em ETFs/BDRs específicos — fora do escopo. |

---

## 4. Restrições de integridade adicionais (para o físico)

- `Negociacao.quantidade > 0`
- `Negociacao.valor_unitario > 0`
- `SaldoCarteira.quantidade >= 0`
- `Empresa.valor_mercado >= 0`
- `HistoricoCotacao.valor > 0`
- `Investidor.documento`: validar comprimento por `tipo` (CPF=11, CNPJ=14)
- `Negociacao.tipo_operacao IN ('COMPRA','VENDA')`
- `Investidor.tipo IN ('PF','PJ')`

---

## 5. Próximos passos

1. **Construir no BrModelo:** transferir este modelo para o `.brM3`, gerar `modelo.png`.
2. **Modelo lógico:** mapear cada entidade/relacionamento para o esquema relacional textual em [`../logico/modelo.md`](../logico/modelo.md), depois exportar do BrModelo.
3. **Modelo físico:** gerar `ddl.sql`, `dml.sql` (dados de exemplo cobrindo todos os casos), `dql.sql` (consultas que validam o modelo: posição da carteira, série temporal de cotação, top investidores por volume, etc.).
