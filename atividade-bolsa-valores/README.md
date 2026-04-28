# Atividade Avaliativa — Negociações na Bolsa de Valores

Modelagem completa (conceitual → lógico → físico) de um sistema de negociações em bolsa para uma corretora.

**Disciplina:** Transformando Dados em Percepção (TDP) — Prof. Anderson Nascimento
**Prazo:** 01/12
**SGBD-alvo:** PostgreSQL 13+

Enunciado completo em [`enunciado.md`](enunciado.md).

---

## Estrutura

```
atividade-bolsa-valores/
├── enunciado.md                  # transcrição do enunciado (Google Doc)
├── conceitual/
│   ├── modelo.md                 # especificação textual do modelo conceitual ✓
│   ├── modelo.brM3               # arquivo BrModelo (a gerar)
│   └── modelo.png                # print do diagrama (a gerar)
├── logico/
│   ├── modelo.md                 # esquema relacional textual ✓
│   ├── modelo.brM3               # arquivo BrModelo (a gerar)
│   └── modelo.png                # print (a gerar)
└── fisico/
    ├── ddl.sql                   # CREATE TABLE, constraints, trigger ✓
    ├── dml.sql                   # INSERTs cobrindo todas as entidades ✓
    └── dql.sql                   # 8 consultas que validam o modelo ✓
```

---

## Como rodar o físico

```bash
# Em um banco PostgreSQL 13+ recém-criado
psql -d minha_base -f fisico/ddl.sql
psql -d minha_base -f fisico/dml.sql
psql -d minha_base -f fisico/dql.sql
```

`ddl.sql` é **idempotente** — começa com `DROP ... IF EXISTS` em ordem inversa de dependência, então pode ser reexecutado.

---

## Decisões de modelagem (resumo)

Detalhes em [`conceitual/modelo.md`](conceitual/modelo.md). Síntese:

| ID | Decisão |
|---|---|
| **D1** | Investidor com PK *surrogate* + `documento` único (CPF/CNPJ); `tipo` discrimina PF/PJ. |
| **D2** | Empresa e Ação separadas em 1:N (PETR3 e PETR4 são da mesma Petrobras). |
| **D4** | `SaldoCarteira` é tabela materializada, atualizada por *trigger* `AFTER INSERT` em `Negociacao`. |
| — | Validação de SQL feita com `pglast` (parser oficial do Postgres) — 52 statements OK. |

---

## Cobertura da DML

A massa de teste em [`fisico/dml.sql`](fisico/dml.sql) inclui:

- **4 investidores** — 2 PF (CPF) e 2 PJ (CNPJ).
- **3 empresas, 5 ações** — Petrobras (PETR3 + PETR4), Vale (VALE3), Itaú (ITUB3 + ITUB4).
- **12 negociações** — compras e vendas, datadas entre 20 e 24/abr/2026.
- **16 pontos de cotação** distribuídos entre as 5 ações para gerar séries temporais.
- O *trigger* popula `SaldoCarteira` automaticamente — não é preciso `INSERT`-ar manualmente.

---

## Cobertura da DQL

8 consultas em [`fisico/dql.sql`](fisico/dql.sql):

| # | Consulta |
|---|---|
| Q1 | Posição atual da carteira por investidor (valida o *trigger*). |
| Q2 | Patrimônio atual de cada investidor (carteira × última cotação). |
| Q3 | Histórico de negociações de uma ação ordenado por data. |
| Q4 | Top investidores por volume financeiro negociado. |
| Q5 | Série temporal de cotação com variação absoluta e percentual (`LAG`). |
| Q6 | Volume diário negociado por ação. |
| Q7 | Empresas com mais de uma ação listada (valida a decisão D2). |
| Q8 | Patrimônio retrospectivo em uma data D (carteira × cotação histórica). |

---

## Roadmap

- [x] Transcrever enunciado
- [x] Modelo conceitual em texto (especificação para o BrModelo)
- [x] Modelo lógico textual (esquema relacional)
- [x] Modelo físico — DDL + DML + DQL (PostgreSQL)
- [x] Validar sintaxe SQL com parser oficial do Postgres
- [ ] Construir o conceitual no **BrModelo** (`.brM3` + `.png`)
- [ ] Construir o lógico no **BrModelo** (`.brM3` + `.png`)
- [ ] *Smoke test* dos `.sql` em uma instância PostgreSQL real
- [ ] Documento Word consolidado (conceitual + lógico) — sugestão da entrega
- [ ] Anexar `.SQL` à parte
- [ ] Submeter via Classroom
