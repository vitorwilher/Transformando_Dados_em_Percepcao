# Atividade Avaliativa — Negociações na Bolsa de Valores

Modelagem completa (conceitual → lógico → físico) de um sistema de negociações em bolsa para uma corretora.

**Disciplina:** Transformando Dados em Percepção (TDP) — Prof. Anderson Nascimento
**Prazo:** 01/12

Enunciado completo em [`enunciado.md`](enunciado.md).

---

## Estrutura

```
atividade-bolsa-valores/
├── enunciado.md                # transcrição do enunciado (Google Doc)
├── conceitual/
│   ├── modelo.md               # especificação textual do modelo conceitual
│   ├── modelo.brM3             # arquivo BrModelo (a gerar)
│   └── modelo.png              # print do diagrama (a gerar)
├── logico/
│   ├── modelo.md               # esquema relacional textual (a gerar)
│   ├── modelo.brM3             # arquivo BrModelo (a gerar)
│   └── modelo.png              # print (a gerar)
└── fisico/
    ├── ddl.sql                 # CREATE TABLE, constraints, triggers (a gerar)
    ├── dml.sql                 # INSERTs de exemplo (a gerar)
    └── dql.sql                 # SELECTs de validação (a gerar)
```

---

## Roadmap

- [x] Transcrever enunciado
- [x] Modelo conceitual em texto (especificação para o BrModelo)
- [ ] Construir conceitual no BrModelo (`.brM3` + `.png`)
- [ ] Modelo lógico (mapeamento ER → relacional)
- [ ] Modelo físico — DDL com constraints e *triggers*
- [ ] DML com massa de teste cobrindo todas as entidades
- [ ] DQL — consultas que validam o modelo:
  - posição atual de carteira por investidor
  - série temporal de cotação de uma ação
  - top investidores por volume negociado
  - evolução do patrimônio de um investidor (carteira × cotação)
- [ ] Documento Word consolidado (conceitual + lógico) — sugestão da entrega
- [ ] Anexar `.SQL` à parte
- [ ] Submeter via Classroom
