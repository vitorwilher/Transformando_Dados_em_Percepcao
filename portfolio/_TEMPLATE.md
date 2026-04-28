# Template `portfolio/` — Estrutura Padrão para Projetos do Portfólio

Esta pasta segue o **template padrão de divulgação** do portfólio pessoal de Vitor Wilher, replicado de `Sentimento_COPOM/portfolio/` (caso pioneiro, abr/2026).

O propósito é separar três camadas do mesmo projeto:

1. **Código e dados** (raiz do projeto) — implementação técnica.
2. **Divulgação no portfólio** (esta pasta) — documentação CRISP-DM em `.qmd` que vai para `Github_Portfolio/projetos/`.
3. **Repositório GitHub** (`README.md` na raiz) — README do repositório do projeto.

## Arquivos obrigatórios

| Arquivo | Função |
|---|---|
| `<slug>.qmd` | Documentação CRISP-DM completa, copiada para `Github_Portfolio/projetos/` |
| `README.md` | README adaptado do `.qmd`, usado na raiz do repositório GitHub |
| `<slug>_*.png` | Imagens de capa e diagramas referenciados no `.qmd` e no README |

## Subpasta opcional `research/` (quando o projeto vira paper)

Quando o projeto produz um *working paper* destinado a `https://vitorwilher.github.io/research/`, criar `research/` aqui. Vai apenas o **PDF da edição do leitor** + página HTML com abstract bilíngue + histórico de versões + BibTeX + contato. **Nunca o `.qmd` fonte do paper**. Repositório do projeto continua privado.

Ver detalhes completos em `Sentimento_COPOM/portfolio/_TEMPLATE.md`.

## Convenções

- **`.qmd`**: kebab-case, minúsculo (ex.: `transformando-dados-em-percepcao.qmd`).
- **YAML do `.qmd`**: deve ter `title`, `date`, `categories`, `description`, `image`, `execute: { eval: false, echo: true }`.
- **Estrutura CRISP-DM**: 6 fases (Entendimento do Negócio, Entendimento dos Dados, Preparação, Modelagem, Avaliação, Deployment) viram seções numeradas no `.qmd`.
- **README.md**: versão enxuta do `.qmd` — abre com tese central, mostra arquitetura/estrutura, foca em "como rodar".

## Fluxo de divulgação

```
Transformando_Dados_em_Percepcao/
└── portfolio/
    ├── transformando-dados-em-percepcao.qmd ──► Github_Portfolio/projetos/transformando-dados-em-percepcao.qmd
    ├── README.md                              ──► raiz do repositório GitHub do projeto
    ├── *.png                                  ──► copiadas junto com o .qmd
    └── research/   (opcional, se virar paper)
        ├── transformando-dados-em-percepcao.qmd
        ├── transformando-dados-em-percepcao_publico.pdf
        └── transformando-dados-em-percepcao_indice.png
```

## Frase-gatilho para sincronização

- `publica transformando-dados-em-percepcao no portfólio` — copia este `.qmd` + imagens para `Github_Portfolio/projetos/`, commit + push.
- `transformando-dados-em-percepcao vai virar paper` — cria subpasta `research/` (requer PDF público renderizado).
- `fechar vX.Y de transformando-dados-em-percepcao` — workflow de release.
