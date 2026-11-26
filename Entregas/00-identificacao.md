# DevClash — Identificação do projeto

Aqui ficam os dados da equipe e um resumo de como a entrega está organizada.

| Campo | Preenchimento |
| --- | --- |
| Equipe | DevClash |
| Integrantes | Bruno Seiti, Enrico Monteiro, Eduardo Elioterio e Matheus Alves |
| Repositório | https://github.com/Rinopeto/Quiz-projeto-Semestre/tree/main |

## Sobre o projeto

O DevClash é o nosso quiz de SQL e bancos de dados (a nossa versão do Tech Trivia). O banco guarda perguntas, categorias, fontes, alternativas, jogadores, partidas e a resposta dada em cada pergunta. Usamos PostgreSQL porque a API em Node.js e o Supabase já trabalham com ele, e porque ele tem tudo que a gente precisou: CHECK, chave estrangeira composta e índice único parcial.

## O que tem na pasta

```text
entregas/
  00-identificacao.md
  01-contexto.md
  02-conceitual.pdf
  03-logico.pdf
  03-logico.md
  04-ddl.sql
  05-dml-consultas.sql
  06-testes.sql
```

| Marco | Arquivos |
| --- | --- |
| M1 | `01-contexto.md` e `02-conceitual.pdf` |
| M2 | `03-logico.pdf` e `03-logico.md` |
| M3 | `04-ddl.sql` |
| M4 | `05-dml-consultas.sql` e `06-testes.sql` |

Para rodar tudo do zero num banco vazio, nessa ordem:

```text
createdb devclash
psql -d devclash -v ON_ERROR_STOP=1 -f 04-ddl.sql
psql -d devclash -v ON_ERROR_STOP=1 -f 05-dml-consultas.sql
psql -d devclash -f 06-testes.sql
```

O `06-testes.sql` roda sem `ON_ERROR_STOP` de propósito: cada bloco tem que dar erro, e o erro de cada um já está colado no arquivo.

## Algumas observações

- **Nomes das tabelas:** mantivemos os nomes que o aplicativo já usa (`categorias_perguntas`, `questao_quiz`, `opcoes_perguntas`, `jogadores`, `dados_partidas` e `registro_perguntas`, com chave primária `id`). A API consulta esses nomes, então mudar quebraria o jogo.
- **Carga de teste:** o `05-dml-consultas.sql` usa só um pedaço do jogo (6 perguntas reais). O jogo completo, com 50 perguntas, é carregado pelo `devclash/backend/seed.sql`.
- **Publicador e idioma:** o nosso modelo não tem essas duas coisas. A fonte guarda só nome e URL, então as consultas de fonte usam isso.
