# Passos 1 a 3 — Contexto, minimundo e requisitos

Marco M1. Projeto DevClash, equipe DevClash.

## 1. Introdução e contexto

O DevClash é a versão do Tech Trivia desta equipe: um quiz educativo sobre SQL, PostgreSQL, modelagem de dados, ferramentas e história da tecnologia. O jogador informa um nome, responde a perguntas de múltipla escolha com cronômetro de 50 segundos, recebe a explicação e a fonte de cada resposta e, ao final, vê sua pontuação e um ranking. O jogo tem 50 perguntas (40 sobre SQL, PostgreSQL, modelagem e ferramentas e 10 bônus de história da tecnologia), com 3 níveis de dificuldade. O objetivo do banco de dados é guardar o conteúdo do quiz (perguntas, categorias, fontes e alternativas) e o histórico de jogo (jogadores, partidas e a resposta dada a cada pergunta), de modo que o ranking possa ser calculado a partir das partidas gravadas. O front-end (HTML, CSS e JavaScript puros) e a API (Node.js + Express) consultam esse banco em PostgreSQL; se a API estiver fora do ar, o jogo continua com as perguntas locais.

Escopo. O que o banco faz e o que fica de fora:

| O banco faz | O banco não faz |
| --- | --- |
| Guarda perguntas com enunciado, explicação, dificuldade e indicação de bônus | Não guarda senha, sessão nem conta verificada de jogador |
| Guarda categorias e fontes (nome e URL) sem repeti-las em cada pergunta | Não tem tabela de ranking: o ranking é calculado a partir das partidas |
| Guarda as alternativas de cada pergunta e marca qual é a correta | Não guarda ranking temporário nem preferência de som (ficam no navegador) |
| Guarda jogadores identificados só pelo nome | Não tem publicador, idioma nem tradução das perguntas |
| Guarda cada partida (pontuação total, tempo total, início e término) | Não garante antitrapaça: a pontuação por tempo é calculada no navegador |
| Guarda cada resposta da partida (alternativa escolhida, status, pontos e tempo gasto) | Não tem tela de cadastro de perguntas nem painel administrativo |

Usuários. Quem usa o sistema e o que cada um faz com os dados:

| Usuário | O que faz |
| --- | --- |
| Jogador | Informa o nome, lê a pergunta, escolhe uma alternativa dentro de 50 segundos, vê a explicação e a fonte e consulta o ranking. Suas partidas e respostas são gravadas pela API. O nome identifica o jogador, sem senha |
| Quem cadastra perguntas | Inclui perguntas, categorias, fontes e alternativas pelo script de carga (`devclash/backend/seed.sql`, executado por `npm run db:init`) ou por SQL no pgAdmin. Não há tela de cadastro; a ausência da tela não muda o fato de que esses dados entram no banco |
| Professor/avaliador | Consulta o banco e a API para avaliar a integração entre interface, API e modelo relacional. Não escreve dados |

Não há tabela de usuário além de `jogadores`: nenhum requisito pede cadastro com senha, login ou sessão, e o nome do jogador é só um identificador público.

## 2. Minimundo

> O DevClash é um quiz de conhecimentos técnicos. Quem joga se identifica apenas por um nome, de 1 a 20 caracteres, que não pode se repetir entre jogadores. Um mesmo jogador pode fazer várias partidas, mas cada partida pertence a um único jogador. Em cada partida o jogador responde a várias perguntas, e o sistema registra, para cada pergunta respondida ou expirada, a alternativa escolhida (que fica vazia quando o tempo acaba), se a resposta foi correta, incorreta ou fora do tempo, os pontos ganhos (de 0 a 10) e o tempo gasto. Uma pergunta não pode ser respondida duas vezes na mesma partida. Cada partida guarda a pontuação total, o tempo total, o horário de início e o de término.
>
> Cada pergunta tem enunciado, explicação, nível de dificuldade (fácil, médio ou difícil), indicação de bônus e se está ativa para sorteio. Toda pergunta pertence a exatamente uma categoria, e não existem duas categorias com o mesmo nome. Toda pergunta cita uma fonte de referência, com nome e endereço (URL), e a mesma fonte pode amparar várias perguntas sem ser cadastrada de novo. Cada pergunta tem várias alternativas, numeradas por posição a partir de 0, com o texto de cada uma; no máximo uma delas é a correta, e a posição não se repete dentro da mesma pergunta. A alternativa escolhida numa resposta tem de ser uma das alternativas da própria pergunta. O ranking não é cadastrado: considera a melhor partida de cada jogador, ordenada por maior pontuação, depois menor tempo total e, por fim, partida mais antiga.

## 3. Requisitos e regras de negócio

Requisitos de dados e regras que o modelo precisa sustentar (derivados do minimundo):

| Código | Texto do requisito | Tipo |
| --- | --- | --- |
| RD01 | Um jogador pode realizar várias partidas; cada partida pertence a exatamente um jogador. | regra de negócio |
| RD02 | Toda pergunta pertence a exatamente uma categoria. Não há duas categorias com o mesmo nome. | regra de negócio |
| RD03 | Toda pergunta cita exatamente uma fonte, com nome e URL. A mesma fonte pode ser citada por várias perguntas. | regra de negócio |
| RD04 | Uma pergunta tem várias alternativas, numeradas por posição a partir de 0, com no máximo uma correta. A posição não se repete na mesma pergunta. | regra de negócio |
| RD05 | Uma partida registra respostas a várias perguntas; cada resposta pertence a uma partida e a uma pergunta. | regra de negócio |
| RD06 | Uma pergunta não pode ser respondida duas vezes na mesma partida. | regra de negócio |
| RD07 | A alternativa escolhida numa resposta pertence à própria pergunta; em tempo esgotado a escolha é nula. | regra de negócio |
| RD08 | Toda resposta tem status (correta, incorreta ou tempo esgotado), pontos de 0 a 10 e tempo gasto maior ou igual a zero. | regra de negócio |
| RD09 | O nome do jogador é único e tem de 1 a 20 caracteres. | regra de negócio |
| RD10 | Enunciado, explicação e dados da fonte são obrigatórios; a dificuldade é fácil, média ou difícil (padrão médio). | regra de negócio |
| RD11 | O ranking não é tabela: é calculado a partir da melhor partida de cada jogador (maior pontuação, menor tempo total, partida mais antiga). | regra de negócio |

Consultas que o banco precisa responder (as do aplicativo; RA05 e RA06 foram adaptadas porque o DevClash não tem publicador nem idioma, e usam a fonte):

| Código | Texto do requisito | Tipo |
| --- | --- | --- |
| RA01 | Listar as categorias em ordem alfabética, com a quantidade de perguntas. | funcional |
| RA02 | Sortear uma pergunta ativa de qualquer categoria ou de uma categoria escolhida. | funcional |
| RA03 | Exibir o enunciado e as alternativas de uma pergunta. | funcional |
| RA04 | Dizer se a alternativa escolhida é a correta. | funcional |
| RA05 | Exibir a explicação e a fonte (nome e URL) de uma pergunta. | funcional |
| RA06 | Listar as fontes mais citadas, com o número de perguntas. | funcional |
| RA07 | Listar as fontes citadas por mais de uma pergunta. | funcional |

Requisitos funcionais do aplicativo (como implementados):

| Código | Texto do requisito | Tipo |
| --- | --- | --- |
| RF01 | Exigir um nome de até 20 caracteres para começar a partida. | funcional |
| RF02 | Carregar as perguntas da API e usar as locais (`js/questions.js`) se a API falhar. | funcional |
| RF03 | Sortear até 50 perguntas por partida e apresentá-las da mais fácil para a mais difícil, com as bônus depois das normais. | funcional |
| RF04 | Embaralhar as alternativas sem perder a referência da correta. | funcional |
| RF05 | Permitir trocar a alternativa antes de confirmar. | funcional |
| RF06 | Aplicar um cronômetro de 50 segundos a cada pergunta. | funcional |
| RF07 | Calcular os pontos pelo tempo restante ao confirmar. | funcional |
| RF08 | Mostrar a explicação, a resposta correta quando necessário e o link da fonte. | funcional |
| RF09 | Exibir total de pontos, acertos, erros e tempos esgotados ao final. | funcional |
| RF10 | Salvar a partida pela API e mostrar o ranking geral quando possível. | funcional |
| RF11 | Mostrar o ranking da sessão se a API falhar. | funcional |
| RF12 | Permitir jogar de novo e encerrar a partida antes do fim. | funcional |
| RF13 | Animar o mascote Claudinho de acordo com os eventos do jogo. | funcional |
| RF14 | Permitir ligar e desligar a voz do Claudinho e lembrar a preferência. | funcional |

Regras de negócio do jogo:

| Código | Texto do requisito | Tipo |
| --- | --- | --- |
| RN01 | O nome do jogador é obrigatório e tem de 1 a 20 caracteres. | regra de negócio |
| RN02 | Cada pergunta aceita uma alternativa por vez, que pode ser trocada antes de confirmar. | regra de negócio |
| RN03 | Cada pergunta dispõe de 50 segundos. | regra de negócio |
| RN04 | Acerto vale de 3 a 10 pontos conforme o tempo restante (10 com 40 s ou mais; 8 de 35 a 40 s; 6 de 25 a 35 s; 4 de 15 a 25 s; 3 abaixo de 15 s); erro confirmado vale 1; tempo esgotado vale 0. | regra de negócio |
| RN05 | A dificuldade é fácil, média ou difícil e o jogo apresenta as perguntas em ordem crescente. | regra de negócio |
| RN06 | Perguntas bônus mostram um selo e vêm depois das normais, mas valem os mesmos pontos. | regra de negócio |
| RN07 | O ranking geral usa a melhor partida de cada jogador, não a soma das partidas. | regra de negócio |
| RN08 | Desempate do ranking: maior pontuação, depois menor tempo total e, por fim, partida mais antiga. | regra de negócio |
| RN09 | O ranking da sessão existe mesmo sem banco remoto (ficam só nome e pontos, no navegador). | regra de negócio |
| RN10 | Uma pergunta não se repete na mesma partida. | regra de negócio |
| RN11 | O jogador pode encerrar antes do fim; as perguntas não alcançadas não geram registro de resposta. | regra de negócio |

Requisitos não funcionais:

| Código | Texto do requisito | Tipo |
| --- | --- | --- |
| RNF01 | O SGBD é PostgreSQL (compatível com Supabase), acessado por uma API Node.js (>= 18) com Express e o pacote `pg`. | não funcional |
| RNF02 | Integridade: nome de categoria único, nome de jogador único (1 a 20 caracteres), no máximo uma alternativa correta por pergunta, uma resposta por pergunta em cada partida, enunciado, explicação e fonte obrigatórios, toda chave estrangeira do núcleo preenchida (exceto a alternativa escolhida, que é nula no tempo esgotado). | não funcional |
| RNF03 | Gravar jogador, partida e respostas numa transação (`BEGIN`/`COMMIT`/`ROLLBACK`). | não funcional |
| RNF04 | Front-end em HTML, CSS e JavaScript puros, separado da API para publicação independente (GitHub Pages e Render). | não funcional |
| RNF05 | Interface responsiva, navegável por teclado, com identificação textual além das cores e respeito à preferência de movimento reduzido. | não funcional |
| RNF06 | A API restringe as origens autorizadas por `CORS_ORIGIN` e valida o corpo da partida (nome, quantidade de respostas, status, pontos, tempos e soma da pontuação). | não funcional |
| RNF07 | Falha da API não impede o quiz local. | não funcional |

Limitações conhecidas (fora do escopo, registradas para transparência): sem autenticação (qualquer pessoa pode usar o nome de outra); a API envia o gabarito ao navegador e aceita os pontos calculados pelo front-end, então não há mecanismo antitrapaça; sem limite de requisições.
