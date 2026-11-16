# Modelagem do Banco de Dados — DevClash

> Documentação técnica do modelo de dados do **DevClash**, um quiz educacional sobre SQL, bancos de dados e história da tecnologia.
>
> **SGBD:** PostgreSQL (compatível com hospedagem no Supabase)  
> **Referência da implementação:** [`devclash/backend/schema.sql`](devclash/backend/schema.sql)  
> **Carga inicial:** [`devclash/backend/seed.sql`](devclash/backend/seed.sql)  
> **Data da revisão:** 15/11/2026

## 1. Objetivo

O banco de dados do DevClash foi projetado para armazenar o conteúdo das questões, suas categorias, fontes de pesquisa e alternativas, além de registrar jogadores, partidas e respostas individuais. A modelagem relacional permite consultar resultados, manter a integridade dos dados e calcular um ranking baseado nas partidas realizadas.

A aplicação possui duas formas de disponibilizar perguntas: consulta à API integrada ao PostgreSQL e carregamento de questões locais no navegador em caso de indisponibilidade da API. Os dados persistidos de jogadores e partidas são administrados no banco relacional quando a integração está disponível.

## 2. Minimundo e regras do domínio

O **jogador** se identifica por um nome e pode realizar diferentes **partidas**. Cada partida registra a pontuação total, o tempo de execução e as **respostas** dadas às **questões**. Cada questão pertence a uma **categoria**, possui uma **fonte** de referência e conta com várias **alternativas**.

As principais regras representadas pelo modelo são:

1. Um jogador pode realizar muitas partidas, mas cada partida pertence a um único jogador.
2. Cada questão pertence a uma categoria e aponta para uma fonte de referência.
3. Uma questão pode ter várias alternativas, com **no máximo uma** marcada como correta pela restrição atual do banco.
4. Uma partida pode ter vários registros de resposta, mas uma mesma questão não pode ser registrada duas vezes na mesma partida.
5. Uma resposta selecionada deve corresponder a uma alternativa **da própria questão**; em caso de tempo esgotado, a seleção pode ficar nula.
6. Cada registro de resposta possui status (`correct`, `incorrect` ou `timeout`), pontuação e tempo gasto.
7. O ranking é **calculado a partir das partidas armazenadas**; não existe uma tabela física exclusiva para o ranking.

> **Importante:** a regra desejada é ter uma alternativa correta por questão. Entretanto, o índice único parcial existente assegura somente **no máximo uma**, não a existência obrigatória de uma alternativa correta.

## 3. Níveis da modelagem

### 3.1. Modelo conceitual

O modelo conceitual identifica as entidades e seus relacionamentos, independentemente de tipos de dados e comandos SQL.

As sete entidades são: **Categoria**, **Fonte**, **Questão**, **Alternativa**, **Jogador**, **Partida** e **Registro de Resposta**.

### 3.2. Modelo lógico — DER

O diagrama a seguir usa os nomes reais das tabelas e campos de ligação do projeto. O GitHub renderiza diagramas Mermaid diretamente em arquivos Markdown.

```mermaid
erDiagram
    categorias_perguntas ||--o{ questao_quiz : classifica
    fontes ||--o{ questao_quiz : referencia
    questao_quiz ||--o{ opcoes_perguntas : possui
    jogadores ||--o{ dados_partidas : realiza
    dados_partidas ||--o{ registro_perguntas : contem
    questao_quiz ||--o{ registro_perguntas : respondida_em
    opcoes_perguntas o|--o{ registro_perguntas : selecionada_em

    categorias_perguntas {
        int id PK
        text nome UK
    }
    fontes {
        int id PK
        text nome
        text url
    }
    questao_quiz {
        int id PK
        int categoria_id FK
        int fonte_id FK
        text pergunta
        text explicacao
        text dificuldade_pergunta
        boolean pergunta_bonus
        boolean ativo
        timestamp criado_em
    }
    opcoes_perguntas {
        int id PK
        int id_pergunta FK
        smallint posicao_pergunta
        text alternativas
        boolean esta_correto
    }
    jogadores {
        int id PK
        text nome UK
        timestamp criado_em
    }
    dados_partidas {
        int id PK
        int jogador_id FK
        text nome_jogador
        int pontuacao_total
        numeric tempo_total
        timestamp comeco_em
        timestamp terminou_em
    }
    registro_perguntas {
        int id PK
        int id_partida FK
        int pergunta_id FK
        smallint posicao_selecionada FK
        text status
        smallint pontos
        numeric tempo_gasto
    }
```

**Notas do DER:** `PK` indica chave primária; `FK`, chave estrangeira; `UK`, valor único. A ligação de `registro_perguntas` com as alternativas é implementada por uma **chave estrangeira composta** (`pergunta_id`, `posicao_selecionada`), e a posição selecionada pode ser `NULL`. Para facilitar a leitura, o DER omite os campos legados `questao_quiz.nome_fonte` e `questao_quiz.url_fonte`, que são documentados abaixo.

### 3.3. Cardinalidades

| Entidade de origem | Entidade relacionada | Cardinalidade | Explicação |
|---|---|---|---|
| `categorias_perguntas` | `questao_quiz` | 1:N | Uma categoria classifica várias questões. |
| `fontes` | `questao_quiz` | 1:N | Uma fonte pode ser usada por várias questões. |
| `questao_quiz` | `opcoes_perguntas` | 1:N | Uma questão possui alternativas. |
| `jogadores` | `dados_partidas` | 1:N | Um jogador pode realizar diversas partidas. |
| `dados_partidas` | `registro_perguntas` | 1:N | Uma partida pode conter diversas respostas. |
| `questao_quiz` | `registro_perguntas` | 1:N | A mesma questão pode aparecer em partidas diferentes. |
| `opcoes_perguntas` | `registro_perguntas` | 1:N, escolha opcional | Uma alternativa pode ser escolhida várias vezes; uma resposta pode não selecionar alternativa. |

## 4. Modelo físico — dicionário de dados

A estrutura é definida no PostgreSQL por meio do arquivo `devclash/backend/schema.sql`. Os tipos descritos a seguir correspondem à implementação desse arquivo.

### 4.1. `categorias_perguntas`

Armazena as categorias usadas para organizar o conteúdo do quiz.

| Campo | Tipo | Regras |
|---|---|---|
| `id` | `SERIAL` | Chave primária. |
| `nome` | `TEXT` | Obrigatório e único. |

### 4.2. `fontes`

Armazena referências utilizadas na elaboração das questões.

| Campo | Tipo | Regras |
|---|---|---|
| `id` | `SERIAL` | Chave primária. |
| `nome` | `TEXT` | Obrigatório. |
| `url` | `TEXT` | Obrigatório. |

### 4.3. `questao_quiz`

Armazena o enunciado e os metadados de cada questão.

| Campo | Tipo | Regras |
|---|---|---|
| `id` | `SERIAL` | Chave primária. |
| `categoria_id` | `INTEGER` | FK obrigatória para `categorias_perguntas(id)`. |
| `pergunta` | `TEXT` | Enunciado obrigatório. |
| `explicacao` | `TEXT` | Explicação obrigatória da resposta. |
| `nome_fonte` | `TEXT` | Nome da fonte, armazenado também de forma redundante. |
| `url_fonte` | `TEXT` | URL da fonte, armazenada também de forma redundante. |
| `dificuldade_pergunta` | `TEXT` | `facil`, `medio` ou `dificil`; padrão `medio`. |
| `pergunta_bonus` | `BOOLEAN` | Identifica bônus; padrão `FALSE`. |
| `ativo` | `BOOLEAN` | Indica disponibilidade da pergunta; padrão `TRUE`. |
| `criado_em` | `TIMESTAMPTZ` | Data e hora de criação; padrão `now()`. |
| `fonte_id` | `INTEGER` | FK obrigatória para `fontes(id)`. |

### 4.4. `opcoes_perguntas`

Armazena alternativas de resposta. A posição é um índice iniciado em zero.

| Campo | Tipo | Regras |
|---|---|---|
| `id` | `SERIAL` | Chave primária. |
| `id_pergunta` | `INTEGER` | FK obrigatória para `questao_quiz(id)`; exclusão em cascata. |
| `posicao_pergunta` | `SMALLINT` | Obrigatório e maior ou igual a zero. |
| `alternativas` | `TEXT` | Texto obrigatório da opção. |
| `esta_correto` | `BOOLEAN` | Identifica a opção correta; padrão `FALSE`. |

A combinação `(id_pergunta, posicao_pergunta)` é única. O índice parcial `opcoes_uma_correta_por_pergunta` impede marcar mais de uma alternativa correta por questão.

### 4.5. `jogadores`

Mantém um cadastro simples de nomes usados nas partidas.

| Campo | Tipo | Regras |
|---|---|---|
| `id` | `SERIAL` | Chave primária. |
| `nome` | `TEXT` | Obrigatório, único e com 1 a 20 caracteres. |
| `criado_em` | `TIMESTAMPTZ` | Data e hora; padrão `now()`. |

O nome não constitui autenticação de identidade; jogadores não possuem senhas nesse modelo.

### 4.6. `dados_partidas`

Armazena os dados gerais de cada partida realizada.

| Campo | Tipo | Regras |
|---|---|---|
| `id` | `SERIAL` | Chave primária. |
| `nome_jogador` | `TEXT` | Cópia obrigatória do nome (1 a 20 caracteres). |
| `jogador_id` | `INTEGER` | FK obrigatória para `jogadores(id)`. |
| `pontuacao_total` | `INTEGER` | Valor não negativo; padrão `0`. |
| `tempo_total` | `NUMERIC` | Valor não negativo; padrão `0`. |
| `comeco_em` | `TIMESTAMPTZ` | Data de início, opcional. |
| `terminou_em` | `TIMESTAMPTZ` | Data de término, obrigatória; padrão `now()`. |

### 4.7. `registro_perguntas`

Armazena uma resposta de uma questão dentro de uma partida.

| Campo | Tipo | Regras |
|---|---|---|
| `id` | `SERIAL` | Chave primária. |
| `id_partida` | `INTEGER` | FK obrigatória para `dados_partidas(id)`; exclusão em cascata. |
| `pergunta_id` | `INTEGER` | FK obrigatória para `questao_quiz(id)`. |
| `posicao_selecionada` | `SMALLINT` | Opcional; pode ser `NULL` em timeout. |
| `status` | `TEXT` | `correct`, `incorrect` ou `timeout`. |
| `pontos` | `SMALLINT` | Entre `0` e `10`. |
| `tempo_gasto` | `NUMERIC(5,2)` | Valor não negativo. |

A restrição `UNIQUE (id_partida, pergunta_id)` impede que a mesma questão seja registrada duas vezes na mesma partida. A FK composta `(pergunta_id, posicao_selecionada)` evita vincular a resposta à alternativa de outra questão.

## 5. Integridade e restrições

O esquema utiliza mecanismos nativos do PostgreSQL:

- **`PRIMARY KEY`:** identificação única de registros.
- **`FOREIGN KEY`:** relacionamento consistente entre tabelas.
- **`NOT NULL`:** exigência de preenchimento de campos essenciais.
- **`UNIQUE`:** prevenção de duplicidade em nomes, posições de alternativas e respostas na mesma partida.
- **`CHECK`:** validação de dificuldade, status, intervalo de pontos, tamanho de nome e valores não negativos.
- **`ON DELETE CASCADE`:** exclusão de alternativas ao excluir sua questão e de registros de resposta ao excluir sua partida.
- **Índices:** apoio às consultas por categoria, fonte, jogador, partida e questão.

O esquema é definido com `CREATE TABLE IF NOT EXISTS`. Isso ajuda na inicialização, mas **não realiza migrações** de tabelas já existentes quando sua estrutura muda.

## 6. Normalização

A estrutura aplica princípios da modelagem relacional e da normalização:

**Primeira Forma Normal (1FN):** questões, alternativas, partidas e respostas são armazenadas em linhas próprias, evitando listas de respostas dentro de uma única coluna.

**Segunda Forma Normal (2FN):** dados de entidades distintas ficam separados, e as informações de uma questão não precisam ser repetidas em cada registro de resposta.

**Terceira Forma Normal (3FN):** a separação entre categoria, fonte, questão, jogador e partida reduz dependências desnecessárias e inconsistências. **Não se afirma que o banco inteiro esteja rigorosamente em 3FN**, pois há redundâncias nos campos `questao_quiz.nome_fonte`, `questao_quiz.url_fonte` e `dados_partidas.nome_jogador`.

Essas duplicações existem no esquema atual e exigem atenção: se uma fonte ou um nome for alterado em uma tabela, as cópias podem não ser atualizadas automaticamente. A API prioriza os valores da tabela `fontes` quando consulta a origem das questões.

## 7. Operações e exemplos SQL

### 7.1. Consultar questões com categoria e fonte

```sql
SELECT
    q.id,
    q.pergunta,
    q.dificuldade_pergunta,
    q.pergunta_bonus,
    c.nome AS categoria,
    f.nome AS fonte
FROM questao_quiz AS q
JOIN categorias_perguntas AS c ON c.id = q.categoria_id
JOIN fontes AS f ON f.id = q.fonte_id
WHERE q.ativo = TRUE
ORDER BY q.id;
```

### 7.2. Conferir o número de alternativas corretas

```sql
SELECT
    q.id,
    COUNT(o.id) AS total_alternativas,
    COUNT(o.id) FILTER (WHERE o.esta_correto) AS total_corretas
FROM questao_quiz AS q
LEFT JOIN opcoes_perguntas AS o ON o.id_pergunta = q.id
GROUP BY q.id
ORDER BY q.id;
```

Essa consulta permite identificar questões sem alternativas ou sem uma alternativa marcada como correta.

### 7.3. Consultar o histórico de partidas

```sql
SELECT
    j.nome,
    p.pontuacao_total,
    p.tempo_total,
    p.terminou_em
FROM dados_partidas AS p
JOIN jogadores AS j ON j.id = p.jogador_id
ORDER BY p.terminou_em DESC
LIMIT 20;
```

### 7.4. Obter a melhor partida de cada jogador

```sql
SELECT DISTINCT ON (p.jogador_id)
    j.nome,
    p.pontuacao_total,
    p.tempo_total,
    p.terminou_em
FROM dados_partidas AS p
JOIN jogadores AS j ON j.id = p.jogador_id
ORDER BY
    p.jogador_id,
    p.pontuacao_total DESC,
    p.tempo_total ASC,
    p.terminou_em ASC,
    p.id ASC;
```

Este exemplo escolhe a melhor partida por jogador. A aplicação utiliza essa ideia para calcular o ranking geral, ordenando os melhores resultados e aplicando critérios de desempate.

## 8. Como a aplicação utiliza o banco

1. A API consulta as questões ativas, suas categorias, fontes e alternativas.
2. O frontend apresenta as questões e registra respostas durante a partida.
3. Ao finalizar, o frontend envia o resultado para a API.
4. O backend valida os dados recebidos e salva jogador, partida e respostas em uma **transação**, permitindo reverter a operação em caso de falha.
5. O ranking é consultado a partir dos resultados já persistidos.

Os arquivos principais envolvidos são:

| Arquivo | Responsabilidade |
|---|---|
| `devclash/backend/schema.sql` | Criação de tabelas, chaves, restrições e índices. |
| `devclash/backend/seed.sql` | Carga inicial de categorias, fontes, questões e alternativas. |
| `devclash/backend/src/db.js` | Conexão com PostgreSQL. |
| `devclash/backend/src/app.js` | Rotas da API e operações de consulta e gravação. |
| `devclash/backend/scripts/init-db.js` | Inicialização do esquema e da carga inicial. |

## 9. Pontos de atenção e melhorias possíveis

- **Redundância de dados:** avaliar a manutenção dos campos de fonte duplicados e do nome copiado em partidas.
- **Validação de alternativas:** o banco impede duas corretas, mas não exige que exista exatamente uma; essa regra pode ser fortalecida.
- **Segurança do ranking:** conferir resultados exclusivamente no cliente não é uma proteção contra manipulação; validações de pontuação no servidor podem ser ampliadas.
- **Integridade histórica:** mudanças nas opções de questões já respondidas devem considerar as referências existentes em `registro_perguntas`.
- **Migrações e backups:** alterações futuras em estruturas já criadas devem utilizar scripts versionados de migração e procedimentos de backup.

Esses itens são **oportunidades de evolução**, não funcionalidades afirmadas como já implementadas.

## 10. Conclusão

A modelagem do DevClash organiza os dados em sete tabelas relacionadas. A separação entre conteúdo do quiz e execução das partidas permite reutilização de questões, registro de respostas, consulta ao histórico e classificação dos jogadores. Chaves estrangeiras, validações e índices contribuem para a consistência e a manutenção do banco. A documentação deve ser atualizada sempre que o arquivo `schema.sql` sofrer alterações.

---

**Referências internas:** `devclash/backend/schema.sql`, `devclash/backend/seed.sql` e `devclash/backend/src/app.js`.  
**Escopo da revisão:** análise estática dos arquivos do projeto; não representa teste de conexão com um banco em execução.
