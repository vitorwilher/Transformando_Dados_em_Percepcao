# TDP — Atividade Avaliativa

**Disciplina:** Transformando Dados em Percepção (TDP)
**Professor:** Anderson Nascimento — `prof.anderson@ica.ele.puc-rio.br` — `profandersonnascimento`
**Fonte:** [Google Docs do enunciado](https://docs.google.com/document/d/1wvDD9X0lVacqsWUONt-CXYqQBNWBT406qhYJsgzb0eQ/edit?usp=sharing)

---

## Objetivo

Implementar o **modelo conceitual, lógico e físico** do Case *Negociação de Bolsa de Valores*.

---

## Case — Negociações na Bolsa de Valores

Uma corretora deseja criar um sistema para gerenciar **Investidores**, **Ações** e suas **Negociações** na bolsa de valores.

- Cada **Investidor** deve ser identificado por um **CPF ou CNPJ**, além de possuir nome completo, **tipo de investidor** (pessoa física ou jurídica), e-mail e telefone.
- Cada **Ação** pertence a uma **Empresa** listada na bolsa, identificada por seu **ticker** (código de negociação), além de atributos como nome da empresa, setor de atuação e valor de mercado.

Os investidores podem realizar diversas **Negociações** (compra ou venda de ações). Para cada negociação, é necessário registrar:

- data e hora da transação,
- tipo de operação (compra ou venda),
- quantidade de ações,
- valor unitário no momento da negociação.

Como um mesmo investidor pode negociar várias ações diferentes ao longo do tempo, e uma ação pode ser negociada por vários investidores, **esse relacionamento precisa ser bem estruturado**.

Além das negociações, a corretora deseja manter o **Histórico de Cotações** das Ações, pois o preço de uma ação varia constantemente ao longo do dia. Esse histórico deve armazenar **data, hora e valor da cotação** para cada ação em determinado momento, permitindo análises de séries temporais e estudos de comportamento do mercado.

Por fim, a corretora deseja acompanhar o **Saldo de Carteira** de cada investidor, que representa a posição atual (quantidade de ações mantidas). Esse saldo deve ser **atualizado a partir das negociações realizadas**, mas o sistema também deve permitir análises retrospectivas usando o histórico de cotações.

---

## Entregas

- **Atividades**
  - Modelo Conceitual no **BrModelo** (incluir arquivo e *print*).
  - Modelo Lógico textual ou gráfico (incluir arquivo e *print*).
  - Modelo Físico (incluir arquivo `.SQL` com as DDLs, DMLs e DQLs).
- **Entrega**
  - Via Classroom.
  - Atividade pode ser feita em **equipes de até 10 alunos**.
  - Sugestão: arquivo Word com conceitual e lógico, e o `.SQL` anexado à parte.
- **Data de entrega**
  - Até **01/12**.
  - Possível negociar prazo adicional com o professor.

---

## Bibliografia

**Links**
- Ferramenta BrModelo — http://www.sis4.com/brModelo/
- *Dado, Informação, Conhecimento e Sabedoria* — https://www.insightdataservices.com.br/dados-informacao-conhecimento-e-sabedoria-como-funciona-o-processo-de-transformacao-do-conhecimento/
- DB-Engines Ranking — https://db-engines.com/en/ranking

**Livros**
- DAMAS, Luís. *SQL — Structured Query Language*. 6ª ed. Rio de Janeiro: LTC, 2007.
- ELMASRI, Ramez; NAVATHE, Shamkant. *Sistemas de Banco de Dados*. 7ª ed. São Paulo: Pearson, 2018.
