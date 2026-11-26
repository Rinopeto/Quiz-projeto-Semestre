-- Passo 8 — Carga de teste e consultas (M4)
-- Equipe: DevClash
-- Rode depois de 04-ddl.sql, em banco vazio:
--   psql -d devclash -v ON_ERROR_STOP=1 -f 04-ddl.sql
--   psql -d devclash -v ON_ERROR_STOP=1 -f 05-dml-consultas.sql
-- Nomes de tabelas e colunas são os do dicionário (03-logico.md).
--
-- A massa abaixo é um recorte REAL do conteúdo do jogo (mesmos textos, mesmos ids de
-- pergunta e mesmas alternativas de devclash/backend/seed.sql). O jogo completo tem
-- 50 perguntas (40 de SQL/PostgreSQL + 10 bônus de história da tecnologia), 8 categorias
-- e 47 fontes; a carga completa é feita por devclash/backend/seed.sql (npm run db:init).
--
-- Adaptação ao DevClash: o modelo não tem "publicador" nem "idioma" (a fonte guarda só
-- nome e URL) e a pergunta não tem título separado do enunciado. Por isso RA05 e RA06
-- usam a fonte (nome e URL) no lugar de publicador/idioma.

BEGIN;

-- Massa mínima, nesta ordem: categoria, fonte, pergunta, alternativas, depois jogador,
-- partida e respostas. Cobre:
--   6 perguntas (ids 1, 3, 17, 23, 24, 44 — os mesmos do jogo real)
--   3 categorias; "Modelagem e DDL" e "Ferramentas" com 3 e 2 perguntas
--   4 fontes; a URL de ddl-constraints é citada por 3 perguntas (1, 23 e 24)
--   uma pergunta bônus cuja correta é "Falsa" (44) e perguntas de 4 alternativas
--   3 jogadores e 4 partidas (acertos, erros e tempo esgotado), p/ ranking

-- 1) Categorias (nome único)
INSERT INTO categorias_perguntas (nome) VALUES
  ('Ferramentas'),
  ('História da tecnologia'),
  ('Modelagem e DDL');

-- 2) Fontes (cada URL entra uma vez)
INSERT INTO fontes (nome, url) VALUES
  ('Educa Mais Brasil', 'https://www.educamaisbrasil.com.br/educacao/dicas/o-que-e-bug-qual-a-origem-da-expressao'),
  ('pgAdmin', 'https://www.pgadmin.org/'),
  ('Documentação do pgAdmin: Query Tool', 'https://www.pgadmin.org/docs/pgadmin4/latest/query_tool.html'),
  ('Documentação do PostgreSQL: Constraints', 'https://www.postgresql.org/docs/current/ddl-constraints.html');

-- 3) Perguntas. categoria_id e fonte_id são buscados pelo nome e pela URL já gravados
--    (não se repete categoria nem URL). nome_fonte/url_fonte são as cópias legadas da tabela.
INSERT INTO questao_quiz (id, categoria_id, pergunta, explicacao, nome_fonte, url_fonte, fonte_id, dificuldade_pergunta, pergunta_bonus)
VALUES
  (1,
   (SELECT id FROM categorias_perguntas WHERE nome = 'Modelagem e DDL'),
   'Qual restrição (constraint) garante que cada linha da tabela seja identificada de forma única e não aceita valores nulos?',
   'A `PRIMARY KEY` é a combinação de `UNIQUE` com `NOT NULL`: os valores não podem se repetir nem ser nulos. Uma tabela pode ter no máximo uma chave primária, formada por uma ou mais colunas. Já a `FOREIGN KEY` referencia outra tabela, a `CHECK` valida uma condição e a `DEFAULT` define um valor padrão.',
   'Documentação do PostgreSQL: Constraints', 'https://www.postgresql.org/docs/current/ddl-constraints.html',
   (SELECT id FROM fontes WHERE url = 'https://www.postgresql.org/docs/current/ddl-constraints.html'),
   'facil', FALSE),
  (3,
   (SELECT id FROM categorias_perguntas WHERE nome = 'Ferramentas'),
   'Qual ferramenta é a plataforma open source de administração e desenvolvimento mais usada com o PostgreSQL?',
   'O pgAdmin permite navegar pelos objetos do banco, executar consultas e administrar servidores PostgreSQL. O phpMyAdmin é voltado ao MySQL e ao MariaDB, o SQL Server Management Studio ao SQL Server e o MongoDB Compass ao MongoDB. As cores deste quiz vêm do tema do pgAdmin.',
   'pgAdmin', 'https://www.pgadmin.org/',
   (SELECT id FROM fontes WHERE url = 'https://www.pgadmin.org/'),
   'facil', FALSE),
  (17,
   (SELECT id FROM categorias_perguntas WHERE nome = 'Ferramentas'),
   'No pgAdmin, qual ferramenta permite escrever e executar comandos SQL em um banco de dados?',
   'O Query Tool é o editor SQL do pgAdmin: você escreve as consultas, executa e vê os resultados em uma grade, além de poder ver o plano de execução. O ERD Tool desenha diagramas, o Grant Wizard gerencia permissões e o Schema Diff compara esquemas.',
   'Documentação do pgAdmin: Query Tool', 'https://www.pgadmin.org/docs/pgadmin4/latest/query_tool.html',
   (SELECT id FROM fontes WHERE url = 'https://www.pgadmin.org/docs/pgadmin4/latest/query_tool.html'),
   'facil', FALSE),
  (23,
   (SELECT id FROM categorias_perguntas WHERE nome = 'Modelagem e DDL'),
   'Qual restrição impede valores repetidos em uma coluna, mas, diferente da chave primária, aceita valores nulos?',
   '`UNIQUE` garante que os valores não se repitam, mas não exige preenchimento. No PostgreSQL, valores nulos não são considerados iguais entre si, então a coluna pode ter vários `NULL`. Já a `PRIMARY KEY` exige valores únicos e não nulos.',
   'Documentação do PostgreSQL: Constraints', 'https://www.postgresql.org/docs/current/ddl-constraints.html',
   (SELECT id FROM fontes WHERE url = 'https://www.postgresql.org/docs/current/ddl-constraints.html'),
   'medio', FALSE),
  (24,
   (SELECT id FROM categorias_perguntas WHERE nome = 'Modelagem e DDL'),
   'Em uma chave estrangeira, o que faz a opção `ON DELETE CASCADE`?',
   'Com `ON DELETE CASCADE`, ao excluir a linha referenciada, as linhas que dependem dela são excluídas junto. O comportamento padrão (`NO ACTION`) rejeita a exclusão, e o `SET NULL` apenas zera a coluna filha.',
   'Documentação do PostgreSQL: Constraints', 'https://www.postgresql.org/docs/current/ddl-constraints.html',
   (SELECT id FROM fontes WHERE url = 'https://www.postgresql.org/docs/current/ddl-constraints.html'),
   'medio', FALSE),
  (44,
   (SELECT id FROM categorias_perguntas WHERE nome = 'História da tecnologia'),
   'O termo "bug" na computação se popularizou quando Grace Hopper documentou uma lagartixa real presa em um relé do computador Harvard Mark II. Essa afirmação é verdadeira ou falsa?',
   'Falsa. O inseto encontrado em 9 de setembro de 1947 no Harvard Mark II era uma mariposa, e não uma lagartixa. Ela foi colada no diário de operações da equipe. O termo "bug" já era usado para falhas técnicas antes disso; o episódio ficou famoso e Grace Hopper ajudou a divulgar a história.',
   'Educa Mais Brasil', 'https://www.educamaisbrasil.com.br/educacao/dicas/o-que-e-bug-qual-a-origem-da-expressao',
   (SELECT id FROM fontes WHERE url = 'https://www.educamaisbrasil.com.br/educacao/dicas/o-que-e-bug-qual-a-origem-da-expressao'),
   'dificil', TRUE);

-- 4) Alternativas (posição 0, 1, 2...; no máximo uma correta por pergunta)
INSERT INTO opcoes_perguntas (id_pergunta, posicao_pergunta, alternativas, esta_correto) VALUES
  (1, 0, '`PRIMARY KEY`', TRUE),
  (1, 1, '`FOREIGN KEY`', FALSE),
  (1, 2, '`CHECK`', FALSE),
  (1, 3, '`DEFAULT`', FALSE),
  (3, 0, 'pgAdmin', TRUE),
  (3, 1, 'phpMyAdmin', FALSE),
  (3, 2, 'SQL Server Management Studio', FALSE),
  (3, 3, 'MongoDB Compass', FALSE),
  (17, 0, 'ERD Tool', FALSE),
  (17, 1, 'Grant Wizard', FALSE),
  (17, 2, 'Schema Diff', FALSE),
  (17, 3, 'Query Tool', TRUE),
  (23, 0, '`PRIMARY KEY`', FALSE),
  (23, 1, '`NOT NULL`', FALSE),
  (23, 2, '`UNIQUE`', TRUE),
  (23, 3, '`CHECK`', FALSE),
  (24, 0, 'Impede a exclusão da linha referenciada', FALSE),
  (24, 1, 'Define as colunas filhas como `NULL`', FALSE),
  (24, 2, 'Apaga automaticamente as linhas que referenciam a linha excluída', TRUE),
  (24, 3, 'Copia a linha excluída para uma tabela de histórico', FALSE),
  (44, 0, 'Falsa', TRUE),
  (44, 1, 'Verdadeira', FALSE);

-- 5) Jogadores (nome único)
INSERT INTO jogadores (nome) VALUES ('Ana'), ('Bruno'), ('Carla');

-- 6) Partidas. pontuacao_total = soma dos pontos das respostas; tempo_total = soma dos tempos.
INSERT INTO dados_partidas (id, nome_jogador, jogador_id, pontuacao_total, tempo_total, comeco_em, terminou_em) VALUES
  (1, 'Ana',   (SELECT id FROM jogadores WHERE nome = 'Ana'),   41, 119.20, '2026-11-20 19:00:00+00', '2026-11-20 19:02:00+00'),
  (2, 'Bruno', (SELECT id FROM jogadores WHERE nome = 'Bruno'), 12,  84.00, '2026-11-20 19:10:00+00', '2026-11-20 19:11:30+00'),
  (3, 'Ana',   (SELECT id FROM jogadores WHERE nome = 'Ana'),   17,  76.00, '2026-11-21 20:00:00+00', '2026-11-21 20:01:20+00'),
  (4, 'Carla', (SELECT id FROM jogadores WHERE nome = 'Carla'), 12,  24.00, '2026-11-22 18:30:00+00', '2026-11-22 18:30:30+00');

-- 7) Respostas por partida (posicao_selecionada NULL = tempo esgotado)
INSERT INTO registro_perguntas (id_partida, pergunta_id, posicao_selecionada, status, pontos, tempo_gasto) VALUES
  (1,  1, 0, 'correct',   10,  3.20),
  (1,  3, 0, 'correct',    8, 12.40),
  (1, 17, 3, 'correct',    6, 22.00),
  (1, 23, 2, 'correct',   10,  4.10),
  (1, 24, 2, 'correct',    4, 30.00),
  (1, 44, 0, 'correct',    3, 47.50),
  (2,  1, 0, 'correct',   10,  5.00),
  (2,  3, 1, 'incorrect',  1,  9.00),
  (2, 23, NULL, 'timeout', 0, 50.00),
  (2, 44, 1, 'incorrect',  1, 20.00),
  (3,  1, 0, 'correct',    8, 12.00),
  (3, 17, 3, 'correct',    6, 20.00),
  (3, 24, 2, 'correct',    3, 44.00),
  (4,  1, 0, 'correct',   10,  6.00),
  (4,  3, 1, 'incorrect',  1,  8.00),
  (4, 44, 1, 'incorrect',  1, 10.00);

-- Realinha as sequências, pois questao_quiz e dados_partidas receberam ids explícitos.
SELECT setval(pg_get_serial_sequence('questao_quiz', 'id'),   (SELECT MAX(id) FROM questao_quiz));
SELECT setval(pg_get_serial_sequence('dados_partidas', 'id'), (SELECT MAX(id) FROM dados_partidas));

COMMIT;

-- RA01. Categorias em ordem alfabética, com a quantidade de perguntas.
-- Resultado:
--        categoria        | qtd_perguntas 
-- ------------------------+---------------
--  Ferramentas            |             2
--  História da tecnologia |             1
--  Modelagem e DDL        |             3
-- (3 rows)
SELECT c.nome AS categoria, COUNT(q.id) AS qtd_perguntas
FROM categorias_perguntas c
LEFT JOIN questao_quiz q ON q.categoria_id = c.id AND q.ativo
GROUP BY c.id, c.nome
ORDER BY c.nome;

-- RA02a. Uma pergunta aleatória, de qualquer categoria (só perguntas ativas).
-- Resultado:
--  id |       categoria        |                                                                                      pergunta                                                                                      
-- ----+------------------------+------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
--  44 | História da tecnologia | O termo "bug" na computação se popularizou quando Grace Hopper documentou uma lagartixa real presa em um relé do computador Harvard Mark II. Essa afirmação é verdadeira ou falsa?
-- (1 row)
SELECT q.id, c.nome AS categoria, q.pergunta
FROM questao_quiz q
JOIN categorias_perguntas c ON c.id = q.categoria_id
WHERE q.ativo
ORDER BY random()
LIMIT 1;

-- RA02b. Uma pergunta aleatória de uma categoria recebida por parâmetro (:categoria).
-- Resultado:
--  id |  categoria  |                                          pergunta                                          
-- ----+-------------+--------------------------------------------------------------------------------------------
--  17 | Ferramentas | No pgAdmin, qual ferramenta permite escrever e executar comandos SQL em um banco de dados?
-- (1 row)
\set categoria 'Ferramentas'
SELECT q.id, c.nome AS categoria, q.pergunta
FROM questao_quiz q
JOIN categorias_perguntas c ON c.id = q.categoria_id
WHERE q.ativo AND c.nome = :'categoria'
ORDER BY random()
LIMIT 1;

-- RA03. Enunciado e alternativas de uma pergunta (:pergunta). O DevClash não tem título à parte.
-- Resultado:
-- -[ RECORD 1 ]+-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- id           | 44
-- enunciado    | O termo "bug" na computação se popularizou quando Grace Hopper documentou uma lagartixa real presa em um relé do computador Harvard Mark II. Essa afirmação é verdadeira ou falsa?
-- alternativas | 0) Falsa  |  1) Verdadeira
\set pergunta 44
\x on
SELECT q.id, q.pergunta AS enunciado,
       string_agg(o.posicao_pergunta || ') ' || o.alternativas, '  |  ' ORDER BY o.posicao_pergunta) AS alternativas
FROM questao_quiz q
JOIN opcoes_perguntas o ON o.id_pergunta = q.id
WHERE q.id = :pergunta
GROUP BY q.id, q.pergunta;
\x off

-- RA04-acerto. Dada a pergunta e a alternativa escolhida, se acertou. Caso 1: alternativa correta (posição 0).
-- Resultado:
--  id_pergunta | escolhida | acertou 
-- -------------+-----------+---------
--            1 |         0 | t
-- (1 row)
\set pergunta 1
\set escolhida 0
SELECT o.id_pergunta, o.posicao_pergunta AS escolhida, o.esta_correto AS acertou
FROM opcoes_perguntas o
WHERE o.id_pergunta = :pergunta AND o.posicao_pergunta = :escolhida;

-- RA04-erro. Caso 2: alternativa errada (posição 1) da mesma pergunta.
-- Resultado:
--  id_pergunta | escolhida | acertou 
-- -------------+-----------+---------
--            1 |         1 | f
-- (1 row)
\set pergunta 1
\set escolhida 1
SELECT o.id_pergunta, o.posicao_pergunta AS escolhida, o.esta_correto AS acertou
FROM opcoes_perguntas o
WHERE o.id_pergunta = :pergunta AND o.posicao_pergunta = :escolhida;

-- RA05. Explicação e fonte da pergunta (:pergunta): nome e URL da fonte (sem publicador/idioma no modelo).
-- Resultado:
-- -[ RECORD 1 ]+-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- id           | 44
-- explicacao   | Falsa. O inseto encontrado em 9 de setembro de 1947 no Harvard Mark II era uma mariposa, e não uma lagartixa. Ela foi colada no diário de operações da equipe. O termo "bug" já era usado para falhas técnicas antes disso; o episódio ficou famoso e Grace Hopper ajudou a divulgar a história.
-- fonte_titulo | Educa Mais Brasil
-- fonte_url    | https://www.educamaisbrasil.com.br/educacao/dicas/o-que-e-bug-qual-a-origem-da-expressao
\set pergunta 44
\x on
SELECT q.id, q.explicacao,
       COALESCE(f.nome, q.nome_fonte) AS fonte_titulo,
       COALESCE(f.url,  q.url_fonte)  AS fonte_url
FROM questao_quiz q
LEFT JOIN fontes f ON f.id = q.fonte_id
WHERE q.id = :pergunta;
\x off

-- RA06. Fontes mais citadas, com o número de perguntas (no lugar de "publicadores").
-- Resultado:
--                   fonte                  |                                           url                                            | qtd_perguntas 
-- -----------------------------------------+------------------------------------------------------------------------------------------+---------------
--  Documentação do PostgreSQL: Constraints | https://www.postgresql.org/docs/current/ddl-constraints.html                             |             3
--  Documentação do pgAdmin: Query Tool     | https://www.pgadmin.org/docs/pgadmin4/latest/query_tool.html                             |             1
--  Educa Mais Brasil                       | https://www.educamaisbrasil.com.br/educacao/dicas/o-que-e-bug-qual-a-origem-da-expressao |             1
--  pgAdmin                                 | https://www.pgadmin.org/                                                                 |             1
-- (4 rows)
SELECT f.nome AS fonte, f.url, COUNT(q.id) AS qtd_perguntas
FROM fontes f
JOIN questao_quiz q ON q.fonte_id = f.id
GROUP BY f.id, f.nome, f.url
ORDER BY qtd_perguntas DESC, f.nome;

-- RA07. Fontes citadas por mais de uma pergunta.
-- Resultado:
--                   fonte                  |                             url                              | qtd_perguntas | perguntas 
-- -----------------------------------------+--------------------------------------------------------------+---------------+-----------
--  Documentação do PostgreSQL: Constraints | https://www.postgresql.org/docs/current/ddl-constraints.html |             3 | 1, 23, 24
-- (1 row)
SELECT f.nome AS fonte, f.url, COUNT(q.id) AS qtd_perguntas,
       string_agg(q.id::text, ', ' ORDER BY q.id) AS perguntas
FROM fontes f
JOIN questao_quiz q ON q.fonte_id = f.id
GROUP BY f.id, f.nome, f.url
HAVING COUNT(q.id) > 1
ORDER BY qtd_perguntas DESC, f.nome;

-- EX1. Extra: a pontuação gravada em cada partida confere com a soma dos pontos das respostas.
-- Resultado:
--  partida | nome_jogador | pontuacao_total | soma_respostas | confere 
-- ---------+--------------+-----------------+----------------+---------
--        1 | Ana          |              41 |             41 | t
--        2 | Bruno        |              12 |             12 | t
--        3 | Ana          |              17 |             17 | t
--        4 | Carla        |              12 |             12 | t
-- (4 rows)
SELECT p.id AS partida, p.nome_jogador, p.pontuacao_total,
       SUM(r.pontos) AS soma_respostas,
       p.pontuacao_total = SUM(r.pontos) AS confere
FROM dados_partidas p
JOIN registro_perguntas r ON r.id_partida = p.id
GROUP BY p.id, p.nome_jogador, p.pontuacao_total
ORDER BY p.id;

-- EX2. Extra: ranking geral — melhor partida de cada jogador; desempate por menor tempo (mesma lógica de GET /api/ranking).
-- Resultado:
--  posicao | nome  | pontos | tempo_total 
-- ---------+-------+--------+-------------
--        1 | Ana   |     41 |      119.20
--        2 | Carla |     12 |       24.00
--        3 | Bruno |     12 |       84.00
-- (3 rows)
WITH melhor AS (
  SELECT DISTINCT ON (d.jogador_id)
         j.nome, d.pontuacao_total, d.tempo_total, d.terminou_em, d.id
  FROM dados_partidas d
  JOIN jogadores j ON j.id = d.jogador_id
  ORDER BY d.jogador_id, d.pontuacao_total DESC, d.tempo_total ASC, d.terminou_em ASC, d.id ASC
)
SELECT ROW_NUMBER() OVER (ORDER BY pontuacao_total DESC, tempo_total ASC, terminou_em ASC, id ASC) AS posicao,
       nome, pontuacao_total AS pontos, tempo_total
FROM melhor
ORDER BY posicao;
