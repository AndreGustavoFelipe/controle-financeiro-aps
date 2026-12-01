# Domínio do app (extraído do documento A3, texto literal)

Fonte: docs/APS_Controle_Financeiro_A3.docx. Este arquivo copia, sem alterar, os requisitos, regras,
casos de uso e o dicionário de dados. Onde o documento descreve a versão cliente-servidor (API, PostgreSQL,
JWT, bcrypt), vale a decisão D1 de ops/DECISOES.md para o protótipo.

## Requisitos funcionais

- RF01: O sistema deve permitir ao usuário cadastrar uma conta informando nome, e-mail e senha, mediante aceite do termo de consentimento.
- RF02: O sistema deve permitir ao usuário autenticar-se informando e-mail e senha.
- RF03: O sistema deve permitir ao usuário encerrar a sessão.
- RF04: O sistema deve permitir ao usuário cadastrar uma categoria personalizada informando nome e tipo (receita ou despesa).
- RF05: O sistema deve permitir ao usuário desativar uma categoria.
- RF06: O sistema deve permitir ao usuário registrar um lançamento informando tipo (receita ou despesa), valor, data, categoria e descrição opcional.
- RF07: O sistema deve permitir ao usuário editar um lançamento.
- RF08: O sistema deve permitir ao usuário excluir um lançamento, após confirmação.
- RF09: O sistema deve permitir ao usuário consultar o histórico de lançamentos em ordem decrescente de data.
- RF10: O sistema deve permitir ao usuário filtrar o histórico de lançamentos por período.
- RF11: O sistema deve permitir ao usuário filtrar o histórico de lançamentos por categoria.
- RF12: O sistema deve permitir ao usuário cadastrar uma recorrência de receita ou de despesa com periodicidade mensal, semestral ou anual.
- RF13: O sistema deve permitir ao usuário encerrar uma recorrência.
- RF14: O sistema deve permitir ao usuário confirmar uma ocorrência recorrente pendente, ajustando valor e data, se necessário.
- RF15: O sistema deve permitir ao usuário definir o limite de gastos de cada categoria de despesa para um mês.
- RF16: O sistema deve permitir ao usuário acompanhar o valor gasto e o percentual consumido do limite de cada categoria no mês.
- RF17: O sistema deve permitir ao usuário acompanhar o valor gasto e o percentual consumido do limite total do mês.
- RF18: O sistema deve permitir ao usuário visualizar alertas quando o consumo atingir 80% e 100% de um limite.
- RF19: O sistema deve permitir ao usuário cadastrar uma meta financeira informando título, valor-alvo e prazo opcional.
- RF20: O sistema deve permitir ao usuário registrar um aporte em uma meta.
- RF21: O sistema deve permitir ao usuário acompanhar o valor acumulado e o percentual atingido de cada meta.
- RF22: O sistema deve permitir ao usuário visualizar o saldo atual.
- RF23: O sistema deve permitir ao usuário visualizar os totais de receitas e de despesas do mês.
- RF24: O sistema deve permitir ao usuário visualizar um gráfico das despesas do mês por categoria.
- RF25: O sistema deve permitir ao usuário comparar as despesas de cada categoria com as do mês anterior, em valor e em variação percentual.
- RF26: O sistema deve permitir ao usuário visualizar a evolução de receitas e despesas dos últimos seis meses.

## Requisitos não funcionais

- RNF01: O sistema deve ser executado como aplicativo móvel nas plataformas Android e iOS, desenvolvido em Dart com o framework Flutter.
- RNF02: O sistema deve disponibilizar seus serviços por meio de uma API REST desenvolvida com o framework Dart Frog, trocando dados no formato JSON.
- RNF03: O sistema deve armazenar os dados em um SGBD relacional PostgreSQL.
- RNF04: O sistema deve trafegar os dados entre o aplicativo e a API exclusivamente por HTTPS.
- RNF05: O sistema deve armazenar as senhas somente como hash gerado pelo algoritmo bcrypt.
- RNF06: O sistema deve exigir um token JWT válido, com expiração de 24 horas, em todas as requisições, exceto cadastro e autenticação.
- RNF07: O sistema deve retornar, em cada requisição, somente os registros do usuário identificado no token.
- RNF08: O sistema deve registrar a data e a hora do aceite do termo de consentimento e impedir o cadastro sem esse aceite.
- RNF09: O sistema deve armazenar valores monetários com o tipo NUMERIC(12,2), sem uso de ponto flutuante.
- RNF10: O sistema deve apresentar contraste mínimo de 4,5:1 entre texto e fundo, conforme o nível AA da WCAG 2.1.
- RNF11: O sistema deve apresentar rótulos de acessibilidade em todos os campos e botões das telas.

## Regras de negócio

- RN01: Os valores de lançamentos, recorrências, limites e aportes devem ser maiores que zero.
- RN02: A categoria de um lançamento ou de uma recorrência deve pertencer ao usuário, estar ativa e ser do mesmo tipo (receita ou despesa).
- RN03: Ao criar a conta, o sistema disponibiliza categorias padrão de receitas e de despesas. Categorias não são excluídas, apenas desativadas, e continuam exibidas nos registros existentes.
- RN04: O saldo corresponde às receitas menos as despesas com data até o dia atual. O mês de um lançamento é definido pela data informada, e os totais do painel consideram o mês selecionado.
- RN05: Cada categoria de despesa possui no máximo um limite por mês, e o limite total do mês é a soma dos limites das categorias.
- RN06: O sistema gera um alerta ao atingir 80% e 100% do limite de uma categoria ou do total do mês, uma única vez por faixa. Quando uma despesa ou um limite é alterado, o consumo é recalculado, e o alerta de uma faixa que deixou de ser atingida é removido.
- RN07: As ocorrências de uma recorrência são geradas a cada 1, 6 ou 12 meses a partir da data de início, conforme a periodicidade, até a data atual.
- RN08: Uma ocorrência só gera lançamento após a confirmação do usuário; a ocorrência ignorada não gera lançamento, e a recorrência encerrada não gera novas ocorrências.
- RN09: O progresso de uma meta é a soma de seus aportes dividida pelo valor-alvo. Aportes não alteram o saldo.
- RN10: A variação de uma categoria é (valor do mês − valor do mês anterior) ÷ valor do mês anterior × 100; sem despesas no mês anterior, o sistema informa que não há base de comparação.

## Casos de uso

Ator único: Usuário. Todos, exceto UC01 e UC02, exigem usuário autenticado (pré-condição).
«include» para UC09 (Verificar limites do orçamento) a partir de UC04, UC05, UC08 e UC10. UC09 não é iniciado pelo usuário.

- UC01 Cadastrar conta: RF01
- UC02 Acessar conta: RF02, RF03
- UC03 Gerenciar categorias: RF04, RF05
- UC04 Registrar lançamento: RF06
- UC05 Alterar lançamento: RF07, RF08
- UC06 Consultar histórico: RF09, RF10, RF11
- UC07 Gerenciar recorrências: RF12, RF13
- UC08 Confirmar ocorrências recorrentes: RF14
- UC09 Verificar limites do orçamento: RF18
- UC10 Definir orçamento por categoria: RF15
- UC11 Acompanhar orçamento: RF16, RF17, RF18
- UC12 Gerenciar metas: RF19, RF20, RF21
- UC13 Visualizar painel: RF22, RF23, RF24
- UC14 Consultar análise de gastos: RF25, RF26

### Expansão UC04 – Registrar lançamento

- Requisitos e regras: RF06 e RF18; RN01, RN02, RN04 e RN06
- Pré-condição: Usuário autenticado e com ao menos uma categoria ativa.
- Pós-condição: Lançamento registrado; consumo do orçamento e alertas atualizados.
- Fluxo principal: 1. O usuário escolhe registrar um lançamento. 2. O sistema apresenta os campos tipo, valor, data, categoria e descrição. 3. O usuário preenche os campos. 4. O sistema valida os dados (RN01 e RN02) e salva o lançamento. 5. Se for despesa, o sistema executa Verificar limites do orçamento (UC09). 6. O sistema confirma o registro e exibe o alerta gerado, se houver.
- Fluxos alternativos: A1. Dados inválidos: o sistema indica o campo com erro e não salva. A2. Falha de comunicação: o sistema informa o erro e mantém os dados preenchidos.

### Expansão UC08 – Confirmar ocorrências recorrentes

- Requisitos e regras: RF14 e RF18; RN01, RN07 e RN08
- Pré-condição: Usuário autenticado e com ao menos uma recorrência ativa.
- Pós-condição: Ocorrências tratadas ficam confirmadas ou ignoradas; as confirmadas geram lançamentos.
- Fluxo principal: 1. O usuário acessa a área de pendências. 2. O sistema gera as ocorrências até a data atual (RN07) e lista as pendentes. 3. O usuário seleciona uma ocorrência, ajusta valor e data, se necessário, e confirma. 4. O sistema cria o lançamento, marca a ocorrência como confirmada e, se for despesa, executa UC09. 5. O sistema atualiza a lista de pendências.
- Fluxos alternativos: A1. No passo 3, o usuário ignora a ocorrência: o sistema a marca como ignorada, sem gerar lançamento. A2. Não há pendências: o sistema informa que não existem ocorrências a confirmar.

## Classes de domínio (diagrama de classes do A3)

- Usuario (nome, email, senhaHash, consentimentoEm); calcularSaldo(data): RF22, RN04.
- Categoria (nome, tipo, ativa); desativar(): RF05, RN03.
- Lancamento (valor, data, descricao); pertence a exatamente uma Categoria, da qual obtém o tipo; validar(): RN01, RN02.
- Recorrencia (descricao, valor, periodicidade, dataInicio, ativa); gerarOcorrencias(ate): RN07.
- OcorrenciaRecorrencia; confirmar(valor, data): associa-se a zero ou um Lancamento (RN08).
- LimiteOrcamento (competencia, limite); liga uma Categoria de despesa a um mês; percentualConsumido(): RF15 a RF17.
- Alerta (competencia, faixa, geradoEm); zero ou uma Categoria (sem categoria = total do mês, RN06).
- MetaFinanceira (titulo, valorAlvo, prazo) com 0..* AporteMeta (valor, data); progresso(): RN09.
- AnaliseGastos: sem dados persistidos; compararComMesAnterior(mes), evolucaoMensal(meses): RF25, RF26.
- Enumerações: TipoLancamento (RECEITA, DESPESA), Periodicidade (MENSAL, SEMESTRAL, ANUAL), StatusOcorrencia (PENDENTE, CONFIRMADA, IGNORADA), FaixaAlerta (80, 100).

## Dicionário de dados (A3, Apêndice A)

No A3: id BIGINT gerado automaticamente; FKs para usuario com exclusão em cascata; PK, FK, UQ (unicidade), NN (obrigatório).
Tradução para o drift no protótipo: ver specs/00-spec-pai.md, seção "Mapeamento de tipos".

### usuario

Dados de acesso do usuário.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| nome | Nome do usuário | VARCHAR | 120 | NN |
| email | E-mail de acesso | VARCHAR | 150 | NN, UQ |
| senha_hash | Hash bcrypt da senha | VARCHAR | 255 | NN |
| consentimento_em | Data e hora do aceite do termo | TIMESTAMP | – | NN |

### categoria

Categorias padrão e personalizadas.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| usuario_id | Dono do registro | BIGINT | – | FK → usuario, NN |
| nome | Nome da categoria | VARCHAR | 60 | NN; UQ com usuario_id e tipo |
| tipo | Receita ou despesa | VARCHAR | 7 | NN, CHECK IN ('RECEITA', 'DESPESA') |
| ativa | Indica se pode ser usada | BOOLEAN | – | NN, padrão TRUE |

### lancamento

Receitas e despesas registradas; o tipo vem da categoria.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| usuario_id | Dono do registro | BIGINT | – | FK → usuario, NN |
| categoria_id | Categoria do lançamento | BIGINT | – | FK → categoria, NN |
| valor | Valor do lançamento | NUMERIC | 12,2 | NN, CHECK > 0 |
| data_lancamento | Data informada | DATE | – | NN |
| descricao | Descrição opcional | VARCHAR | 140 | – |

### recorrencia

Receitas e despesas recorrentes.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| usuario_id | Dono do registro | BIGINT | – | FK → usuario, NN |
| categoria_id | Categoria dos lançamentos | BIGINT | – | FK → categoria, NN |
| descricao | Descrição | VARCHAR | 140 | NN |
| valor | Valor previsto | NUMERIC | 12,2 | NN, CHECK > 0 |
| periodicidade | Intervalo entre ocorrências | VARCHAR | 10 | NN, CHECK IN ('MENSAL', 'SEMESTRAL', 'ANUAL') |
| data_inicio | Data da primeira ocorrência | DATE | – | NN |
| ativa | Indica se gera ocorrências | BOOLEAN | – | NN, padrão TRUE |

### ocorrencia_recorrencia

Ocorrências geradas a partir das recorrências.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| recorrencia_id | Recorrência de origem | BIGINT | – | FK → recorrencia, NN |
| data_prevista | Data calculada (RN07) | DATE | – | NN; UQ com recorrencia_id |
| status | Situação | VARCHAR | 10 | NN, CHECK IN ('PENDENTE', 'CONFIRMADA', 'IGNORADA') |
| lancamento_id | Lançamento gerado | BIGINT | – | FK → lancamento, UQ |

### limite_orcamento

Limite de gastos de uma categoria de despesa em um mês.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| usuario_id | Dono do registro | BIGINT | – | FK → usuario, NN |
| categoria_id | Categoria limitada | BIGINT | – | FK → categoria, NN |
| competencia | Primeiro dia do mês | DATE | – | NN; UQ com usuario_id e categoria_id |
| limite | Valor máximo previsto | NUMERIC | 12,2 | NN, CHECK > 0 |

### alerta

Alertas de consumo do orçamento; sem categoria, refere-se ao total do mês.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| usuario_id | Dono do registro | BIGINT | – | FK → usuario, NN |
| categoria_id | Categoria do alerta | BIGINT | – | FK → categoria |
| competencia | Mês do alerta | DATE | – | NN |
| faixa | Percentual atingido | SMALLINT | – | NN, CHECK IN (80, 100); UQ com usuario_id, competencia e categoria_id |
| gerado_em | Data e hora de geração | TIMESTAMP | – | NN |

### meta_financeira

Metas de economia do usuário.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| usuario_id | Dono do registro | BIGINT | – | FK → usuario, NN |
| titulo | Nome da meta | VARCHAR | 100 | NN |
| valor_alvo | Valor pretendido | NUMERIC | 12,2 | NN, CHECK > 0 |
| prazo | Data desejada | DATE | – | – |

### aporte_meta

Aportes registrados em cada meta.

| Nome | Descrição | Tipo | Tamanho | Restrições |
|---|---|---|---|---|
| id | Identificador | BIGINT | – | PK, NN |
| meta_id | Meta vinculada | BIGINT | – | FK → meta_financeira, NN |
| valor | Valor aportado | NUMERIC | 12,2 | NN, CHECK > 0 |
| data_aporte | Data do aporte | DATE | – | NN |

## Visão e escopo (A3, 3.1)

- Visão: para pessoas que desejam organizar a própria vida financeira, cujo problema é não saber para onde vai o dinheiro e perceber tarde demais que gastaram além do previsto, o aplicativo é um app móvel de controle financeiro pessoal que registra receitas e despesas por categoria e transforma esses registros em comparações mensais, orçamento por categoria e alertas.
- É: aplicativo móvel para Android e iOS; ferramenta de controle financeiro pessoal; baseado no registro manual dos dados.
- Não é: aplicativo bancário ou carteira digital; ferramenta de investimentos; sistema financeiro empresarial.
- Faz: registra receitas e despesas em categorias personalizáveis; controla lançamentos recorrentes com confirmação; define limites por categoria e emite alertas; compara os gastos com o mês anterior; acompanha metas de economia.
- Não faz: integração com bancos ou Open Finance; pagamentos e transferências; recomendações de investimento; notificações push fora do aplicativo; categorização automática.
- Personas: Larissa Mendes (21, estudante e estagiária; lazer e alimentação, aviso antes de estourar; RF04–RF11, RF15–RF18); Rafael Costa (29, analista de suporte, salário fixo; contas fixas sem redigitar, comparar com mês anterior; RF12–RF14, RF25); Cláudia Ramos (41, confeiteira autônoma, renda variável; evolução de receitas e despesas, meta de reformar a cozinha; RF19–RF24, RF26).
