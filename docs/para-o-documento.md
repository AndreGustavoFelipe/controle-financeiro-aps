# Material para o documento A3

Situação em 02/12/2026. Fluxo principal funcionando: conta → lançamento → histórico → limites com alertas → painel.
Também funcionam editar, excluir e filtrar lançamentos, criar e desativar categorias e as recorrências (cadastrar,
encerrar e confirmar ou ignorar as pendências) e a análise de gastos (gráfico do mês por categoria, comparação com o mês
anterior e evolução de seis meses) e as metas (criar, registrar aportes e acompanhar o progresso). Todos os RF do
protótipo funcionam e nenhuma tela ficou "em breve".

## Rastreabilidade (RF → protótipo)

| RF | Situação | Tela / rota | Service | Testes |
|---|---|---|---|---|
| RF01 Cadastrar conta | funcional | Criar conta `/cadastro` | `ContaService.cadastrar` | conta_service_test, cadastro_view_model_test, app_test |
| RF02 Autenticar | funcional | Entrar `/entrar` | `ContaService.entrar`, `SessaoService` | conta_service_test, entrar_view_model_test, app_test |
| RF03 Encerrar sessão | funcional | Mais `/mais` → Sair | `ContaService.sair` | conta_service_test, mais_view_model_test, app_test |
| RF04 Cadastrar categoria | funcional | Nova categoria `/categorias/nova` | `CategoriaService.criar` | categoria_service_test, nova_categoria_view_model_test, app_test |
| RF05 Desativar categoria | funcional | Categorias `/categorias` → Desativar | `CategoriaService.desativar` | categoria_service_test, categorias_view_model_test, app_test |
| RF06 Registrar lançamento | funcional | Novo lançamento `/lancamentos/novo` | `LancamentoService.registrar` | lancamento_service_test, lancamento_view_model_test, app_test |
| RF07 Editar lançamento | funcional | Editar lançamento `/lancamentos/:id` | `LancamentoService.editar` | lancamento_service_test, lancamento_view_model_test, app_test |
| RF08 Excluir lançamento | funcional | Editar lançamento `/lancamentos/:id` → Excluir | `LancamentoService.excluir` | lancamento_service_test, lancamento_view_model_test, app_test |
| RF09 Histórico | funcional | Lançamentos `/lancamentos` | `LancamentoService.historico` | lancamento_service_test, lancamento_view_model_test, app_test |
| RF10 Filtro por período | funcional | Lançamentos `/lancamentos` (Período) | `LancamentoService.historico` | lancamento_service_test, lancamentos_view_model_test |
| RF11 Filtro por categoria | funcional | Lançamentos `/lancamentos` (Categoria) | `LancamentoService.historico` | lancamento_service_test, lancamentos_view_model_test, app_test |
| RF12 Cadastrar recorrência | funcional | Nova recorrência `/recorrencias/nova` | `RecorrenciaService.cadastrar` | recorrencia_service_test, nova_recorrencia_view_model_test, app_test |
| RF13 Encerrar recorrência | funcional | Recorrências `/recorrencias` → Encerrar | `RecorrenciaService.encerrar` | recorrencia_service_test, recorrencias_view_model_test, app_test |
| RF14 Confirmar ocorrência | funcional | Pendências `/recorrencias/pendencias` → tocar na ocorrência | `RecorrenciaService.pendentes`, `confirmar`, `ignorar` | datas_previstas_test, recorrencia_service_test, pendencias_view_model_test, mais_view_model_test, app_test |
| RF15 Definir limite | funcional | Limites do mês `/orcamento/limites` | `OrcamentoService.definirLimites` | orcamento_service_test, limites_view_model_test, app_test |
| RF16 Acompanhar categoria | funcional | Orçamento `/orcamento` | `OrcamentoService.acompanhamento` | orcamento_service_test, orcamento_view_model_test, consumo_test |
| RF17 Acompanhar total | funcional | Orçamento `/orcamento` (Total do mês) | `OrcamentoService.acompanhamento` | orcamento_service_test, orcamento_view_model_test |
| RF18 Alertas 80% e 100% | funcional | Orçamento (Alertas do mês), mensagem ao salvar e ao confirmar ocorrência, Painel | `OrcamentoService.verificarLimites` | orcamento_service_test, consumo_test, lancamento_service_test, lancamento_view_model_test, limites_view_model_test, recorrencia_service_test, app_test |
| RF19 Cadastrar meta | funcional | Nova meta `/metas/nova` | `MetaService.criar` | meta_service_test, nova_meta_view_model_test, app_test |
| RF20 Aporte em meta | funcional | Meta `/metas/:id` → "Registrar aporte" | `MetaService.registrarAporte` | meta_service_test, meta_view_model_test, app_test |
| RF21 Acompanhar meta | funcional | Metas `/metas` e Meta `/metas/:id` | `MetaService.listar`, `detalhe` | progresso_meta_test, meta_service_test, meta_view_model_test, app_test |
| RF22 Saldo atual | funcional | Painel `/painel` | `AnaliseService.painel` | analise_service_test, analise_gastos_test, painel_view_model_test, app_test |
| RF23 Totais do mês | funcional | Painel `/painel` | `AnaliseService.painel` | analise_service_test, analise_gastos_test, painel_view_model_test, app_test |
| RF24 Gráfico por categoria | funcional | Painel `/painel` (Despesas por categoria) | `AnaliseService.painel` | analise_service_test, analise_gastos_test, painel_view_model_test, app_test |
| RF25 Comparação com o mês anterior | funcional | Análise de gastos `/analise` | `AnaliseService.comparacao` | analise_service_test, analise_gastos_test, analise_view_model_test, app_test |
| RF26 Evolução de seis meses | funcional | Análise de gastos `/analise` | `AnaliseService.evolucao` | analise_service_test, analise_gastos_test, analise_view_model_test, app_test |

Funcionais: 26 de 26 (RF01–RF26). As categorias padrão (RN03) são criadas no cadastro; a
categoria não é excluída, só desativada, e continua nos lançamentos já feitos (RN03).

## 3.3.6 Operacionalidade

Rodar no ambiente demo: `flutter run --dart-define=AMBIENTE=demo` e criar uma conta nova (o cadastro grava 21
lançamentos dos 2 últimos meses e limites em Alimentação, Transporte e Lazer, com 5 alertas). Tema claro.

| # | Tela | Rota | RF | Como chegar | Print |
|---|---|---|---|---|---|
| 1 | Entrar | `/entrar` | RF02 | abrir o app sem sessão | tela vazia |
| 2 | Criar conta | `/cadastro` | RF01 | Entrar → "Criar conta" | campos preenchidos e o termo marcado; um segundo print com o texto do termo ("Ler o termo") |
| 3 | Painel | `/painel` | RF22, RF23, RF18, RF24 | abre após criar a conta | (a) saldo atual, receitas e despesas do mês e "5 alertas neste mês"; (b) rolando: o gráfico de rosca "Despesas por categoria" com a legenda (categoria, valor e %) |
| 4 | Lançamentos | `/lancamentos` | RF09, RF10, RF11 | aba Lançamentos | (a) lista em ordem decrescente de data, receitas em verde e despesas em vermelho; (b) filtrada: período do mês anterior no chip "Período" e categoria Alimentação |
| 5 | Novo lançamento | `/lancamentos/novo` | RF06 | Lançamentos → "Novo lançamento" | (a) "Salvar" vazio com as marcas dos campos; (b) despesa de R$ 180,00 em Lazer e Salvar: a mensagem traz "Lazer atingiu 80% do limite." |
| 6 | Editar lançamento | `/lancamentos/:id` | RF07, RF08 | Lançamentos → tocar num lançamento | (a) campos preenchidos com o lançamento; (b) lixeira no topo: o diálogo "Excluir este lançamento?" |
| 7 | Orçamento | `/orcamento` | RF16, RF17, RF18 | aba Orçamento | barras das categorias e do total, seção "Alertas do mês" |
| 8 | Limites do mês | `/orcamento/limites` | RF15 | Orçamento → "Definir limites" | campos por categoria e o total no rodapé |
| 9 | Categorias | `/categorias` | RF05 | aba Mais → Categorias | (a) lista de despesas por nome, com "Desativar"; (b) "Desativar" numa categoria: o diálogo "Desativar a categoria ...?"; (c) depois, a marca "Desativada" |
| 10 | Nova categoria | `/categorias/nova` | RF04 | Categorias → "Nova categoria" | (a) tipo e nome preenchidos; (b) nome repetido ("alimentação" em Despesa) com a marca "Já existe com esse nome" |
| 11 | Recorrências | `/recorrencias` | RF13 | aba Mais → Recorrências | (a) lista com descrição, valor, categoria, periodicidade e início; (b) "Encerrar": o diálogo "Encerrar a recorrência ...?"; (c) depois, a marca "Encerrada" |
| 12 | Nova recorrência | `/recorrencias/nova` | RF12 | Recorrências → "Nova recorrência" | despesa mensal "Aluguel" em Moradia, R$ 1.200,00, início há 3 meses |
| 13 | Pendências | `/recorrencias/pendencias` | RF14 | aba Mais → Pendências (com a contagem ao lado) | (a) as 4 ocorrências do Aluguel; (b) tocar numa: a folha com valor e data, "Confirmar" e "Ignorar"; (c) "Ocorrência confirmada." depois de ajustar o valor |
| 14 | Análise de gastos | `/analise` | RF25, RF26 | Painel → "Ver análise de gastos" (ou aba Mais → Análise de gastos) | (a) comparação com o mês anterior: categoria, este mês, mês anterior e a variação com a seta; (b) rolando: as barras de receitas x despesas dos 6 meses e a lista em texto; (c) "Mês anterior" no seletor: "Sem base de comparação" (o demo não tem gastos dois meses atrás) |
| 15 | Mais / Sair | `/mais` | RF03 | aba Mais → Sair | o diálogo "Sair da conta?" |
| 16 | Metas | `/metas` | RF21 | aba Metas | cartões com título, "R$ ... de R$ ...", percentual, barra e prazo (o demo não cria metas: antes, crie duas pela tela 17) |
| 17 | Nova meta | `/metas/nova` | RF19 | Metas → "Nova meta" | (a) "Reformar a cozinha", R$ 5.000,00, prazo escolhido no calendário; (b) "Salvar" vazio com as marcas |
| 18 | Meta | `/metas/:id` | RF20, RF21 | Metas → tocar numa meta | (a) percentual, barra, "Faltam R$ ..." e a lista de aportes (data, valor); (b) "Registrar aporte": a folha com valor e data; (c) aporte que passa do valor-alvo: mais de 100% e "Meta atingida" |

## 3.4.1 Testes aplicados

`flutter test`: 292 testes em 40 arquivos, todos aprovados. `flutter analyze`: nenhum problema ("No issues found!").
Os testes de service e de view model usam o SQLite em memória (`NativeDatabase.memory()`) e relógio fixo.

| Arquivo | Testes | O que verifica |
|---|---|---|
| test/data/services/conta_service_test.dart | 7 | cadastro com 13 categorias padrão (RF01, RN03), e-mail repetido, cadastro sem aceite (RNF08), entrar e sair (RF02, RF03) |
| test/ui/features/conta/cadastro_view_model_test.dart | 5 | validação dos campos e do aceite, sucesso inicia a sessão (RF01) |
| test/ui/features/conta/entrar_view_model_test.dart | 3 | campos vazios, entrar e senha errada (RF02) |
| test/ui/features/mais/mais_view_model_test.dart | 2 | sair encerra a sessão (RF03), contagem das pendências (RF14) |
| test/data/services/lancamento_service_test.dart | 23 | valor maior que zero e até 2 casas (RN01, RNF09), categoria do usuário, ativa e do tipo (RN02), histórico decrescente (RF09), registros só do usuário; editar mantendo a categoria desativada e recusando a troca para uma desativada (RF07, D10.6), excluir (RF08), alertas recalculados ao excluir e ao mudar de mês (UC09, RN06), filtros por período com as pontas inclusivas, por categoria e os dois juntos (RF10, RF11) |
| test/ui/features/lancamentos/lancamento_view_model_test.dart | 14 | formulário do lançamento (RF06): marcas, casas demais, valor inválido, troca de tipo, alerta na mensagem (RF18), falha mantém os dados; edição carrega e grava, categoria desativada continua na lista, excluir, lançamento inexistente (RF07, RF08) |
| test/ui/features/lancamentos/lancamentos_view_model_test.dart | 4 | filtros do histórico aplicados só depois da espera de 250 ms, combinados, limpar o período e filtro sem resultado (RF10, RF11) |
| test/data/services/orcamento_service_test.dart | 17 | alertas de 80% e 100% uma vez por faixa e removidos quando deixam de valer (RN06, RF18), total = soma dos limites (RN05, RF17), um limite por categoria e mês (RF15), acompanhamento (RF16) |
| test/ui/features/orcamento/limites_view_model_test.dart | 7 | definir, somar e remover limites (RF15), alerta na mensagem |
| test/ui/features/orcamento/orcamento_view_model_test.dart | 3 | troca de mês e consumo com alertas (RF16–RF18) |
| test/domain/consumo_test.dart | 7 | percentual consumido e faixas de alerta (RF16, RN06) |
| test/data/services/analise_service_test.dart | 11 | saldo até hoje e totais do mês pela data (RN04, RF22, RF23), virada de ano, só do usuário; despesas do mês por categoria com o % (RF24); comparação com atual, anterior e variação, "sem base" e −100% (RF25, RN10), janeiro comparado com dezembro, categoria desativada; evolução de 6 meses com os meses vazios (RF26) |
| test/domain/analise_gastos_test.dart | 12 | soma de receitas e despesas (RF22, RF23); variação +25%, −50%, anterior zero sem base e atual zero −100% (RN10); participação no total; últimos 6 meses virando o ano; agrupamento por categoria e por mês (RF24–RF26) |
| test/ui/features/painel/painel_view_model_test.dart | 3 | troca de mês sem mudar o saldo (RN04), despesas por categoria ao reler (RF24) |
| test/ui/features/analise/analise_view_model_test.dart | 4 | troca de mês relê a comparação e a evolução, textos da variação ("+25,0%", "-50,0%", "Sem base de comparação") (RF25, RF26, RN10) |
| test/data/services/dados_exemplo_service_test.dart | 4 | dados de exemplo só no ambiente demo |
| test/domain/senha_test.dart | 6 | hash com sal, e-mail normalizado, categorias padrão (RN03) |
| test/data/services/categoria_service_test.dart | 8 | criar categoria (RF04), nome repetido no tipo ignorando maiúsculas, mesmo nome em tipos diferentes, desativar sem excluir (RF05, RN03), listar só ativas, isolamento entre usuários |
| test/ui/features/categorias/categorias_view_model_test.dart | 3 | lista por tipo, desativar e recarregar (RF05), categoria de outro usuário vira erro |
| test/ui/features/categorias/nova_categoria_view_model_test.dart | 5 | tipo de origem, nome vazio só após a tentativa, repetido e longo demais bloqueiam na hora, salvar grava (RF04) |
| test/domain/datas_previstas_test.dart | 5 | datas das ocorrências mensal, semestral e anual, dia 31 no último dia do mês, início no futuro e até igual ao início (RN07, D10.9) |
| test/data/services/recorrencia_service_test.dart | 13 | cadastrar com valor, descrição e categoria válidos (RF12, RN01, RN02), pendências geradas uma vez só, encerrada não gera e mantém as antigas (RF13, RN08, D10.10), confirmar com valor e data ajustados e a descrição da recorrência (RF14, D10.11), confirmar duas vezes falha, ignorar sem lançamento (RN08), alerta de 80% ao confirmar despesa (UC08 inclui UC09), excluir o lançamento gerado, isolamento entre usuários |
| test/ui/features/recorrencias/nova_recorrencia_view_model_test.dart | 3 | formulário da recorrência (RF12): valores iniciais, marcas dos vazios só após a tentativa, descrição longa, salvar grava |
| test/ui/features/recorrencias/recorrencias_view_model_test.dart | 2 | encerrar e reler a lista (RF13), recorrência inexistente vira erro |
| test/ui/features/recorrencias/pendencias_view_model_test.dart | 5 | lista vazia (UC08 A2), valor e data previstos, confirmar com valor ajustado (RF14), valor apagado bloqueia, ignorar (UC08 A1) |
| test/app_test.dart | 11 | ponta a ponta na interface: entrar nos temas claro e escuro, criar conta e sair, registrar despesa e vê-la no histórico, no painel com o gráfico e na análise de gastos, limites e alerta de 80%, filtrar, editar e excluir lançamento, criar e desativar categoria, cadastrar recorrência, confirmar a pendência ajustando o valor e encerrar, criar meta e aportar até passar de 100% sem criar lançamento, análise vazia |
| test/domain/progresso_meta_test.dart | 3 | progresso 0%, 50%, 100% e 120% com 1 casa (RN09, D10.12) e o que falta nunca negativo (RF21) |
| test/data/services/meta_service_test.dart | 7 | criar com e sem prazo (RF19), valor-alvo e aporte maiores que zero (RN01), título vazio e longo, progresso de 0 a 120% (RF21, RN09), aportes do mais recente ao mais antigo (RF20), meta de outro usuário recusa aporte, aporte não cria lançamento nem muda o saldo (RN09) |
| test/ui/features/metas/nova_meta_view_model_test.dart | 4 | formulário da meta (RF19): criar com prazo, voltar a "Sem prazo", marcas dos vazios só após a tentativa, título longo e valor inválido bloqueiam na hora |
| test/ui/features/metas/meta_view_model_test.dart | 6 | lista com acumulado e percentual (RF21), detalhe sem aportes, aporte com a data de hoje relê o progresso até 120% (RF20, RN09), marcas do valor, meta inexistente |
| test/ui/core/componentes_test.dart | 5 | componentes de tela: botão bloqueado, explicação da pendência, erro com "Tentar de novo", confirmação |
| test/ui/helper/tema_test.dart | 4 | contraste mínimo de 4,5:1 das cores da marca nos temas claro e escuro (RNF10) e a tipografia da marca |
| test/acessibilidade_test.dart | 38 | as 18 telas (Entrar, Criar conta e as 16 com sessão, no ambiente demo com meta, aporte e recorrência) e o formulário de lançamento com as marcas de validação, nos temas claro e escuro: contraste de 4,5:1 do texto (`textContrastGuideline`, RNF10), rótulo em todo elemento tocável (`labeledTapTargetGuideline`, RNF11) e área de toque de 48x48 (`androidTapTargetGuideline`) |
| test/arquitetura_test.dart | 11 | travas de arquitetura: camadas, SQL só no banco, nenhum print, cores só do tema, nenhum código morto |
| test/utils/*.dart (5 arquivos) | 26 | formato de moeda, data e mês, leitura de valor, Command, Result, descarte seguro, pendências |
| test/data/local/app_database_test.dart | 1 | banco abre com as chaves estrangeiras ligadas |

## 3.3.5 Codificação (trechos sugeridos)

1. lib/data/services/lancamento_service.dart, linhas 66–91 (`registrar`, com `_validar` e `_conferirCategoria` nas
   linhas 147–189): valida o valor (RN01) e a categoria (RN02) e, numa transação só, grava o lançamento e verifica os
   limites quando é despesa (UC04 inclui UC09).
2. lib/data/services/orcamento_service.dart, linhas 124–174 (`verificarLimites`): recalcula as faixas de 80% e 100%
   de cada categoria e do total, remove o alerta que deixou de valer e grava só os novos (RN06).
3. lib/ui/features/lancamentos/lancamento_view_model.dart, linhas 190–224 (`_salvar`): o padrão MVVM + Command +
   Result, em que a tela só dispara o comando e recebe o resultado, sem regra de negócio.

## Ajustes do documento (D1 = A)

O documento mantém a API (Dart Frog, PostgreSQL, JWT, bcrypt, HTTPS) como arquitetura-alvo. Texto proposto:

- 3.3.1, depois do primeiro parágrafo: "O protótipo apresentado neste trabalho executa somente no dispositivo: os
  dados ficam em um banco SQLite local, acessado pelo pacote drift, e a API Dart Frog, o PostgreSQL e o JWT
  permanecem como arquitetura-alvo para a versão seguinte."
- Quadro 10: a linha "Riverpod e fl_chart" passa a "provider, get_it e fl_chart — Gerência de estado das telas
  (provider), injeção de dependências (get_it) e exibição dos gráficos"; nova linha "drift (SQLite) —
  Armazenamento local dos dados no protótipo, conforme o MER e o dicionário de dados". Na linha "flutter_test e
  Postman", o Postman fica para os testes da API.
- Parágrafo após o Quadro 10: "o aplicativo usa Flutter, Riverpod e fl_chart" passa a "o aplicativo usa Flutter,
  provider, get_it, drift e fl_chart". Referência: trocar RIVERPOD por PROVIDER, GET_IT e DRIFT (pub.dev).
- 3.3.2: "os view models, gerenciados pelo Riverpod" passa a "os view models, fornecidos às telas pelo provider e
  criados pelo get_it".
- 3.3.5 (abertura): "O protótipo segue a arquitetura recomendada pelo Flutter (MVVM com Command e Result) e guarda
  os dados localmente com o drift. A comunicação com a API das Figuras 6 a 10 ficará restrita à camada de serviços:
  quando a API for implementada, somente os serviços passarão a fazer as requisições HTTP, e as telas e os view
  models permanecem como estão. No protótipo, os serviços cumprem o papel dos repositórios das Figuras 8 e 10, e a
  senha é guardada como hash SHA-256 com sal; o bcrypt (RNF05) fica na API."
- RNF02 a RNF07 continuam no documento como requisitos da arquitetura-alvo; no protótipo, o isolamento por usuário
  (RNF07) é feito filtrando cada consulta pelo usuário da sessão.
