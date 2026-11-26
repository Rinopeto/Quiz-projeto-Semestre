-- Passo 9 — Testes das regras de negócio
-- Equipe: DevClash
-- Rode depois da carga (04-ddl.sql e 05-dml-consultas.sql). Cada bloco deve falhar.
--   psql -d devclash -f 06-testes.sql      (sem ON_ERROR_STOP, senão para no 1º erro)
-- O erro de cada INSERT está colado no comentário Resultado.
-- Obs.: fontes.url NÃO tem UNIQUE neste banco, então "duas fontes com a mesma URL" não
-- falha aqui (o seed.sql evita repetir com WHERE NOT EXISTS). Por isso não tem teste dela.

-- Regra: não existem duas categorias com o mesmo nome.
-- Resultado:
-- ERROR:  duplicate key value violates unique constraint "categorias_perguntas_nome_key"
-- DETAIL:  Key (nome)=(Ferramentas) already exists.
INSERT INTO categorias_perguntas (nome) VALUES ('Ferramentas');

-- Regra: pergunta sem enunciado, explicação ou fonte não entra.
-- Resultado:
-- ERROR:  null value in column "pergunta" of relation "questao_quiz" violates not-null constraint
-- DETAIL:  Failing row contains (999, 1, null, explicacao, fonte, https://exemplo.com, medio, f, t, 2026-11-26 21:10:59.225527+00, 1).
INSERT INTO questao_quiz (id, categoria_id, pergunta, explicacao, nome_fonte, url_fonte, fonte_id)
VALUES (999, 1, NULL, 'explicacao', 'fonte', 'https://exemplo.com', 1);

-- Regra: a dificuldade só pode ser facil, medio ou dificil.
-- Resultado:
-- ERROR:  new row for relation "questao_quiz" violates check constraint "questao_quiz_dificuldade_pergunta_check"
-- DETAIL:  Failing row contains (998, 1, enunciado, explicacao, fonte, https://exemplo.com, impossivel, f, t, 2026-11-26 21:10:59.252517+00, 1).
INSERT INTO questao_quiz (id, categoria_id, pergunta, explicacao, nome_fonte, url_fonte, fonte_id, dificuldade_pergunta)
VALUES (998, 1, 'enunciado', 'explicacao', 'fonte', 'https://exemplo.com', 1, 'impossivel');

-- Regra: uma pergunta não tem duas alternativas na mesma posição.
-- Resultado:
-- ERROR:  duplicate key value violates unique constraint "opcoes_perguntas_id_pergunta_posicao_pergunta_key"
-- DETAIL:  Key (id_pergunta, posicao_pergunta)=(1, 0) already exists.
INSERT INTO opcoes_perguntas (id_pergunta, posicao_pergunta, alternativas, esta_correto)
VALUES (1, 0, 'alternativa repetida', FALSE);

-- Regra: uma pergunta não tem duas alternativas corretas.
-- Resultado:
-- ERROR:  duplicate key value violates unique constraint "opcoes_uma_correta_por_pergunta"
-- DETAIL:  Key (id_pergunta)=(1) already exists.
INSERT INTO opcoes_perguntas (id_pergunta, posicao_pergunta, alternativas, esta_correto)
VALUES (1, 9, 'outra correta', TRUE);

-- Regra: não existem dois jogadores com o mesmo nome.
-- Resultado:
-- ERROR:  duplicate key value violates unique constraint "jogadores_nome_key"
-- DETAIL:  Key (nome)=(Ana) already exists.
INSERT INTO jogadores (nome) VALUES ('Ana');

-- Regra: o nome do jogador tem no máximo 20 caracteres.
-- Resultado:
-- ERROR:  new row for relation "jogadores" violates check constraint "jogadores_nome_check"
-- DETAIL:  Failing row contains (5, nome com mais de vinte caracteres, 2026-11-26 21:10:59.353557+00).
INSERT INTO jogadores (nome) VALUES ('nome com mais de vinte caracteres');

-- Regra: uma partida não pode ter jogador inexistente.
-- Resultado:
-- ERROR:  insert or update on table "dados_partidas" violates foreign key constraint "dados_partidas_jogador_id_fkey"
-- DETAIL:  Key (jogador_id)=(9999) is not present in table "jogadores".
INSERT INTO dados_partidas (nome_jogador, jogador_id, pontuacao_total, tempo_total)
VALUES ('Fantasma', 9999, 0, 0);

-- Regra: a mesma pergunta não é respondida duas vezes na mesma partida.
-- Resultado:
-- ERROR:  duplicate key value violates unique constraint "registro_perguntas_id_partida_pergunta_id_key"
-- DETAIL:  Key (id_partida, pergunta_id)=(1, 1) already exists.
INSERT INTO registro_perguntas (id_partida, pergunta_id, posicao_selecionada, status, pontos, tempo_gasto)
VALUES (1, 1, 0, 'correct', 10, 3.00);

-- Regra: a alternativa escolhida tem de ser da própria pergunta.
-- Resultado:
-- ERROR:  insert or update on table "registro_perguntas" violates foreign key constraint "registro_perguntas_pergunta_id_posicao_selecionada_fkey"
-- DETAIL:  Key (pergunta_id, posicao_selecionada)=(17, 7) is not present in table "opcoes_perguntas".
INSERT INTO registro_perguntas (id_partida, pergunta_id, posicao_selecionada, status, pontos, tempo_gasto)
VALUES (2, 17, 7, 'incorrect', 1, 5.00);

-- Regra: o status da resposta só pode ser correct, incorrect ou timeout.
-- Resultado:
-- ERROR:  new row for relation "registro_perguntas" violates check constraint "registro_perguntas_status_check"
-- DETAIL:  Failing row contains (19, 2, 17, 0, talvez, 1, 5.00).
INSERT INTO registro_perguntas (id_partida, pergunta_id, posicao_selecionada, status, pontos, tempo_gasto)
VALUES (2, 17, 0, 'talvez', 1, 5.00);

-- Regra: os pontos de uma resposta vão de 0 a 10.
-- Resultado:
-- ERROR:  new row for relation "registro_perguntas" violates check constraint "registro_perguntas_pontos_check"
-- DETAIL:  Failing row contains (20, 2, 17, 0, correct, 11, 5.00).
INSERT INTO registro_perguntas (id_partida, pergunta_id, posicao_selecionada, status, pontos, tempo_gasto)
VALUES (2, 17, 0, 'correct', 11, 5.00);
