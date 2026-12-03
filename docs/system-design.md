# System design — Controle Financeiro

Fonte única dos padrões deste app. Resume a docs/arquitetura.md (a lei) com o que já está no código, o mapa de
tipos, as regras transversais e o mapa de telas da specs/00-spec-pai.md. Decisão nova de padrão vira uma linha no
log de decisões (fim deste arquivo) e o corpo é atualizado junto. Para reverter, linha nova citando a antiga.

## 1. Visão geral

Protótipo Flutter do "Aplicativo de Controle Financeiro Pessoal com Análise de Gastos", Android e iOS (RNF01).
Arquitetura MVVM + Command + Result (a do exemplo Compass do time do Flutter), com services que juntam as fontes
de dados. Só local: os dados ficam no SQLite do aparelho (drift). Não há servidor nem HTTP; se um dia houver,
entra `data/remote/` e só os services passam a usá-la (ADR-008).

## 2. Stack

Versões atuais no `pubspec.yaml` (adicionadas com `flutter pub add`).

- Flutter 3.50 / Dart 3.14, versão de linguagem do pacote 3.10 (ADR-005).
- `material_ui`: a biblioteca Material, separada do SDK desde o Flutter 3.47 (ADR-004).
- `drift` + `drift_flutter` (SQLite); `drift_dev` + `build_runner` no dev.
- `get_it` (service locator) + `provider` (a ViewModel na subárvore da tela).
- `go_router` (navegação).
- `logging` (todo log; nunca `print`).
- `decimal` para dinheiro (nunca `double`); `intl` para formatar.
- `shared_preferences` (preferência simples), `flutter_secure_storage` (segredo).
- Aprovados na D2: `path_provider` (pasta do log), `crypto` (hash da senha), `fl_chart`
  (só no extra x4), `flutter_localizations` (ADR-006).
- `analysis_options.yaml` estrito: `strict-casts`, `strict-inference`, `strict-raw-types`;
  `always_use_package_imports`, `prefer_single_quotes`, `require_trailing_commas`,
  `prefer_expression_function_bodies`, `avoid_dynamic_calls`, `avoid_types_on_closure_parameters`,
  `prefer_final_parameters`; `unawaited_futures` como warning e `use_build_context_synchronously` como erro.
  Exclui `.claude/**` e `**/*.g.dart` (D10.15) e o que o `flutter pub get` acrescenta (`build/`, `android/`, `ios/`).

## 3. Pastas de `lib/`

```
main.dart     ensureInitialized → AppLogger → initializeDateFormatting('pt_BR') → setupDependencies → runApp(App)
config/       dependencies.dart + dependencies/{local,platform,services,view_models}.dart (part files)
              router.dart (criarRouter, Rotas), environment.dart (Ambiente), app_logger.dart
data/
  local/      só o SQLite: app_database.dart, tables/, dao/ (os .g.dart gerados vão para o git)
  platform/   cada plugin do aparelho atrás de uma classe nossa
  services/   a regra que precisa de dados: junta local + platform; abre transação
domain/
  enums/      enums de negócio, com o rótulo de tela no próprio enum (.rotulo)
  model/      modelos e cálculos puros, sem Flutter (pendencia, senha, email, categorias_padrao, valor, consumo,
              analise_gastos, nome_da_categoria, datas_previstas, progresso_meta)
ui/
  core/       componentes canônicos, exportados por componentes.dart
  features/   uma pasta por módulo: xxx_view.dart + xxx_view_model.dart
  helper/     tema.dart (temas, cores e tipografia da marca), espacos.dart
utils/        result, command, descarte_seguro, leitura_com_erro, com_pendencias, mensagem_erro,
              conversores (DecimalConverter), formato
```

Pasta vazia não existe: nasce com o primeiro arquivo.

## 4. Camadas

| Camada | Faz | Nunca |
|---|---|---|
| View (`*_view.dart`) | desenha o estado da VM e encaminha eventos | regra de negócio; `try`; ler service ou DAO do `getIt`; montar `Pendencia` |
| ViewModel (`*_view_model.dart`, `ChangeNotifier with DescarteSeguro`) | estado + `Command`s; compõe services e o domínio | Material (no máximo `widgets.dart`, pelo `TextEditingController`); `ui/core`; SQL |
| Service (`data/services`) | regra que precisa de dados; abre transação; junta DAO + platform | importar UI ou a DI |
| DAO (`data/local/dao`) | toda consulta e gravação | regra de negócio |
| Platform (`data/platform`) | adapta um plugin | importar `local/` ou `services/` |
| Domain (`domain/`) | modelos e cálculos puros | importar Flutter (fora `services.dart`) ou services |

- Não há repositório. A VM recebe services pelo construtor e, para leitura simples, pode receber o DAO.
  Gravação composta, regra e o que junta duas fontes passam por um service.
- A classe de linha gerada pelo drift (`Usuario`, `Lancamento`...) é o modelo de UI e domínio; sem entidade espelho.
- `utils/` não importa `data/`; `data/` não importa `ui/` nem a DI.

## 5. A régua das ações

| O quê | Como |
|---|---|
| Toque que grava | `Command0`/`Command1` → `Result<T>`, criado pelo `ligar` na VM e consumido na View pelo `ouvirResultado`. Nunca `try/catch` na View; nunca `Future<String?>`. |
| Leitura ao abrir a tela | `rodarLeitura` do `LeituraComErro`: a falha vira `erroLeitura` e a tela mostra o erro com "Tentar de novo" (`ConteudoOuErro`). |
| Consulta sem efeito | método comum da VM. |
| Validação | lista de `Pendencia` recalculada por `conferir()` (síncrona, só memória). Nunca `mostrarErro` com texto de validação. |

Caminho do toque: `vm.salvar.execute()` → `Command` (running, toque duplo barrado) → `_salvar`: `tentar(acao)`;
com bloqueio, `Ok(false)` e a marca acende → service → DAO → `Result.ok | Result.error` → `ouvirResultado`
(`aoOk` ou `mostrarErro(mensagemDeErro(e))`).

## 6. Código base

Copiado da §5 da arquitetura, sem mudança de lógica.

- `Result<T>` (`Ok`/`Error`), `Command0`/`Command1` (running, result, `clearResult`; Error do Dart vira
  `FalhaInesperada`), `DescarteSeguro` (`ligar`, `descartado`), `LeituraComErro` (`rodarLeitura`, `erroLeitura`),
  `ComPendencias` (`conferir`, `tentar`, `pendenciaDe`, `bloqueioDe`, `esquecerTentativas`),
  `Pendencia` + `AntesDaTentativa` (oculta, avisa, bloqueia) + `pendenciasVisiveis` + `primeiroBloqueio`,
  `FalhaComMensagem` + `mensagemDeErro`.
- `formato.dart`: `formatarMoeda` ("R$ 1.234,56", "-R$ 1.234,56"; arredonda a centavos, sem `double`),
  `formatarData` ("01/12/2026"), `formatarMes` ("dezembro de 2026"), `lerDecimal` (formato brasileiro: o ponto só
  vale como milhar, em grupos de 3; vírgula decimal com quantas casas vierem; "10," vale 10; texto inválido ou
  sinal → nulo). O limite de valor (maior que zero, até 2 casas, até 9.999.999.999,99) é validação da VM, pelo
  `pendenciaDoValor(campo, valor, vazio:)` de `domain/model/valor.dart`, o mesmo em todo campo de valor; a View
  passa também se o campo está vazio, para a VM separar "Informe o valor" de "Valor inválido" (ADR-022).
  `formatarValor` ("1.234,56", sem o símbolo; o `lerDecimal` lê de volta, para preencher o `CampoDecimal`),
  `formatarPercentual` ("80,0%") e `formatarMesCurto` ("dez", rótulo do gráfico).
- `DecimalConverter`: `Decimal` gravado como texto. `FaixaAlertaConverter`: `FaixaAlerta` gravada como 80 ou 100.

### Componentes canônicos (`ui/core`, sempre pelo `componentes.dart`)

| Componente | Contrato |
|---|---|
| `TelaBase(titulo:, child:, rodape:, acoes:)` | Scaffold com AppBar (`acoes` = ações da AppBar, como o excluir); o rodapé (ação principal) fica fixo embaixo, sobre uma linha fina, acima do teclado |
| `BotaoAcao(rotulo:, onPressed:, ocupado:, bloqueio:, aoBloqueado:, icone:)` | pílula de 52, largura toda no rodapé; `icone` opcional à esquerda; ocupado: progresso no botão e sem toque; com `bloqueio`: aparece apagado (`surfaceContainerHighest` com texto `onSurfaceVariant`, contraste de 4,5:1) mas tocável; o toque chama `aoBloqueado` e rola até o `CampoRotulado` cuja pendência é a do bloqueio (ADR-011) |
| `ConteudoOuErro(pronto:, erro:, aoTentarDeNovo:, child:)` | erro como `EstadoVazio` de bloqueio com "Tentar de novo", senão o indicador de espera, senão o conteúdo |
| `CampoRotulado(rotulo:, pendencia:, child:)` | rótulo fora do campo, fundido ao campo para o leitor de tela; borda, ícone e frase em `bloqueio` (vermelho) ou `aviso` (âmbar); (?) "Entenda" abre a explicação e as "Possíveis soluções" |
| `CampoDecimal(controller:, aoMudar:, destaque:, autofocus:, textInputAction:)` | dinheiro: "R$ " no início e dica "0,00"; teclado numérico, só dígitos, ponto e vírgula; devolve `lerDecimal(texto)`. `destaque` troca o `bodyLarge` pelo `valorMedio` (texto, dica e "R$"); `autofocus` e `textInputAction` vão direto ao `TextField` |
| `ChipsDeCategoria(categorias:, escolhida:, aoEscolher:)` | `ChoiceChip` por categoria num `Wrap`; a extensão `RotuloDaCategoria` dá `categoria.rotulo` ("Nome (desativada)" quando desativada) (Lançamento, Lançamentos, Nova recorrência) |
| `CampoDeData(data:, aoEscolher:, abrirEm:, textoVazio:, aoLimpar:, rotuloLimpar:)` | data por calendário (2000 a 2100) aberto em `data ?? abrirEm`; sem os dois, sem toque; com `aoLimpar` e data, o X com `rotuloLimpar` |
| `SeletorDeTipo(tipo:, aoMudar:, plural:)` | Despesa/Receita em `SegmentedButton` de largura toda, com ícone; a extensão `AparenciaDoTipo` dá `tipo.icone` e `tipo.tom` |
| `mostrarErro` / `mostrarSucesso` | SnackBar flutuante com ícone (erro em `errorContainer`, com fechar) |
| `mostrarConfirmacao(context, titulo:, mensagem:, rotuloConfirmar:)` | diálogo Cancelar/confirmar; devolve `bool` |
| `ouvirResultado` / `fecharSeAtual` | consumo único do resultado do Command; pop depois de await só se a rota é a da frente |
| `SeletorDeMes(competencia:, aoAnterior:, aoProximo:)` | pílula com as setas "Mês anterior" e "Próximo mês" e o mês por extenso no meio (Painel, Orçamento, Análise) |
| `BarraDeProgresso(percentual:, cor:, rotulo:)` | barra de 10 do percentual (`Decimal?`; nulo = vazia, acima de 100% fica cheia), com o rótulo para o leitor de tela (Orçamento, Metas, Meta) |
| `LinhaDeProgresso(titulo:, percentual:, cor:, rotulo:, corDoPercentual:, destaque:, espaco:)` | `titulo` (widget) e `formatarPercentual` na mesma linha (o percentual some quando nulo; cor padrão `onSurface`), `BarraDeProgresso` embaixo (Orçamento, Metas) |
| `CartaoSecao(child:, titulo:, acao:, aoTocar:, preenchimento:)` | cartão de um bloco da tela, com `CabecalhoDeSecao` opcional; tocável com `aoTocar` |
| `CabecalhoDeSecao(titulo:, acao:)` | título de grupo (cabeçalho para o leitor de tela) com ação opcional à direita |
| `ValorEmDestaque(rotulo:, valor:, tamanho:, tom:, icone:)` | rótulo + `formatarMoeda(valor)` em `valorGrande` ou `valorMedio`, lidos juntos |
| `IconeDestacado(icone:, tom:, tamanho:)` | ícone decorativo num quadrado arredondado com as cores do `Tom` |
| `ItemDeLista(titulo:, subtitulo:, icone:, tom:, fim:, aoTocar:)` | `ListTile` com `IconeDestacado`, título, subtítulo e o `fim` (valor, etiqueta, botão) |
| `Etiqueta(texto:, tom:, icone:)` | estado curto em pílula com as cores do `Tom` |
| `ValorComSinal(valor:, tipo:, apagado:)` | "+R$" na receita e "-R$" na despesa, em `tipografia.valor` com a cor do `tipo.tom`; `apagado` em `onSurfaceVariant` (Lançamentos, Recorrências, Pendências) |
| `TextoSecundario(texto, icone:)` | `bodyMedium` em `onSurfaceVariant`; com `icone`, ícone de 16 antes (Painel, Análise, Metas, Meta, Pendências, Limites) |
| `ItemDaLegenda(cor:, rotulo:, fim:)` | bolinha de 12 da cor + rótulo; sem `fim`, `bodySmall` compacto; com `fim`, linha de largura toda em `bodyMedium`, lida junto (`MergeSemantics`) (Painel, Análise) |
| `EstadoVazio(icone:, titulo:, mensagem:, rotuloDaAcao:, aoAgir:, tom:)` | vazio e erro de leitura: ícone grande, título, explicação e o botão que resolve |

O barrel também exporta `Espacos`, `Raios` e, de `tema.dart`, `CoresDaMarca`, `TipografiaDaMarca`, `Tom` e a extensão
`TemaDaMarca` (`context.cores`, `context.tipografia`, `context.tom(Tom.x)`, `context.paletaDoGrafico`). Quando usar
cada um e os padrões de tela: docs/design.md.

### Tema (`ui/helper`)

- `temaClaro()` / `temaEscuro()`: `ColorScheme.fromSeed` (semente índigo 0xFF4338CA) com primary, superfícies,
  texto e contornos trocados pelos tons do docs/design.md; textTheme com pesos 600/700 e temas de AppBar, cartão,
  campo (preenchido, raio 12, borda `outline`), botões (pílula), chips, SegmentedButton, NavigationBar, diálogo,
  bottom sheet, SnackBar, ListTile, Divider, progresso e calendário. Fonte do sistema. `ThemeMode.system`.
- `CoresDaMarca`: `receita`, `despesa`, `aviso` (âmbar), `bloqueio` (vermelho), `progressoOk`, os fundos
  `receitaFundo`, `despesaFundo`, `avisoFundo`, `bloqueioFundo` e `grafico` (8 cores sem verde nem vermelho). Texto
  com 4,5:1 ou mais sobre as superfícies e sobre o próprio fundo nos dois temas; gráfico com 3:1 sobre o cartão
  (RNF10; teste em test/ui/helper/tema_test.dart).
- `Tom` (`neutro`, `marca`, `receita`, `despesa`, `aviso`, `bloqueio`): par frente/fundo por `context.tom(tom)`.
- `TipografiaDaMarca`: `valorGrande` (displaySmall 700), `valorMedio` (titleLarge 700), `valor` (titleMedium 600),
  todos com algarismos tabulares, `rotuloCampo` (labelLarge 600) e `tituloDeSecao` (titleMedium 600). O rótulo da
  barra de abas escala só até 1,1× (em 1,3× "Lançamentos" quebraria).
- `Espacos`: `minimo` 4, `pequeno` 8, `intermediario` 12, `medio` 16, `grande` 24, `extra` 32. `Raios`: `pequeno` 8,
  `medio` 12, `grande` 16, `extra` 24.

## 7. Molde de feature

Uma feature por vez, no molde da §6 da arquitetura: tabela → DAO → service → VM → View → DI → rota → testes.

- Tabela em `data/local/tables/`, DAO em `data/local/dao/` (`@DriftAccessor`), registrados no `@DriftDatabase`.
  Depois de mexer: `dart run build_runner build --delete-conflicting-outputs`.
- Service recebe DAO e platform pelo construtor; `agora` injetado quando usa "hoje".
- VM: `ChangeNotifier with DescarteSeguro, LeituraComErro, ComPendencias`; `Command` pelo `ligar`; enums de campo
  e de ação da tela; `ler()` por `rodarLeitura`; `conferir()` monta as pendências.
- View: `ChangeNotifierProvider(create: (_) => getIt<XxxViewModel>()..ler())` + `context.watch`; `ouvirResultado`
  no build; todo campo num `CampoRotulado`.
- DI: DAO, service e platform como `registerLazySingleton`; VM como `registerFactory`.
- Testes de VM e service com `AppDatabase(NativeDatabase.memory())`, relógio fixo,
  `SharedPreferences.setMockInitialValues` e `FlutterSecureStorage.setMockInitialValues`; `test/apoio/conta.dart`
  monta `ContaService` + `SessaoService` + `CofreSeguro` com sal e relógio fixos.

## 8. DI, navegação, log e ambiente

- `getIt` em `config/dependencies.dart`; `setupDependencies()` chama `_registrarLocal`, `_registrarPlatform`,
  `_registrarServices` e `_registrarViewModels`, um part file por camada. O banco: `AppDatabase(driftDatabase(name:
  'app'))`, fechado no dispose. Serviço global com estado é singleton; a VM o ouve e deixa de ouvir à mão.
- VM que recebe dado da rota: `registerFactoryParam<XxxViewModel, P, void>` e, na View,
  `getIt<XxxViewModel>(param1: ...)`. Hoje: `LimitesViewModel` (a competência), `LancamentoViewModel` (o id; nulo = novo),
  `NovaCategoriaViewModel` (o tipo inicial, `/categorias/nova?tipo=despesa`) e `MetaViewModel` (o id).
- `go_router`: `criarRouter()` em `config/router.dart`, caminhos em `Rotas` (constantes); proteção pelo `redirect`.
  Parâmetro de rota vai na query, montado por função em `Rotas` (`Rotas.limites(competencia)` →
  `/orcamento/limites?mes=AAAA-MM`); o `builder` da rota empilhada recebe o `GoRouterState`.
  `refreshListenable` = `SessaoService`; `redirect`: sem sessão → `/entrar` (fora `/entrar` e `/cadastro`); com sessão
  nessas duas → `Rotas.inicial`. Inicial = `/painel` (ADR-020).
- `main`: `WidgetsFlutterBinding.ensureInitialized()` → `AppLogger.configurar()` → `initializeDateFormatting('pt_BR')`
  → `setupDependencies()` → `SessaoService.carregar()` → `runApp`. `MaterialApp.router` com tema claro e escuro,
  `ThemeMode.system`, locale pt_BR e `GlobalMaterialLocalizations.delegates`.
- Log: um `Logger('NomeDaClasse')` por classe. `AppLogger`: nível ALL em debug e INFO em release; console por
  `debugPrint` em debug; arquivo por dia em `<suporte do app>/logs/AAAA-MM-DD.log`, podado para os últimos 7 dias.
  Sem pasta (plugin indisponível), fica só no console (ADR-007).
- Ambiente: `ambiente` (`Ambiente.dev` ou `Ambiente.demo`) lido de `--dart-define=AMBIENTE`, padrão dev. No demo,
  a DI passa o `DadosExemploService` ao `ContaService`, que o chama na transação do cadastro; no dev passa nulo
  (D4, ADR-021).

## 9. Banco (drift)

- `schemaVersion` + um passo de migração por versão (`onUpgrade`, "um passo por versão"); nunca editar passo antigo.
  Cada spec que cria tabela sobe a versão em 1 e acrescenta o seu `createTable`. Hoje: versão 6 (`usuario`, `categoria`,
  `lancamento`, `limite_orcamento`, `alerta`, `recorrencia`, `ocorrencia_recorrencia`, `meta_financeira`, `aporte_meta`).
- `beforeOpen`: `PRAGMA foreign_keys = ON`. SQL cru só em `data/local`.
- `Decimal` como texto pelo `DecimalConverter`; soma em Dart, nunca `SUM()`.
- Filtro no `where` do DAO, nunca `.where` em memória sobre a tabela inteira.
- Dentro de `transaction`, só banco: avisar, reler outro service ou chamar callback depois do bloco.
- Dois registros que andam juntos: uma transação só, no service.

### Mapeamento de tipos (A3 → drift)

| A3 | drift |
|---|---|
| tabela `usuario` etc. | classe plural (`Usuarios`), `@DataClassName('Usuario')`, `tableName` igual ao A3 |
| id BIGINT gerado | `integer().autoIncrement()()` |
| FK → usuario (cascata) | `integer().references(Usuarios, #id, onDelete: KeyAction.cascade)()` |
| outras FK | `integer().references(...)()` sem cascata, salvo indicação na spec |
| `ocorrencia_recorrencia.lancamento_id` | `integer().nullable().unique().references(Lancamentos, #id, onDelete: KeyAction.setNull)()` (ADR-025) |
| NUMERIC(12,2) | `text().map(const DecimalConverter())()` |
| DATE / TIMESTAMP | `dateTime()()` |
| VARCHAR(n) NN | `text().withLength(min: 1, max: n)()`; opcional: `text().withLength(max: n).nullable()()` |
| BOOLEAN padrão TRUE | `boolean().withDefault(const Constant(true))()` |
| CHECK IN (...) de texto | `textEnum<EnumDoDominio>()()` (enum em domain/enums, com `.rotulo`) |
| faixa SMALLINT (80, 100) | `integer().map(const FaixaAlertaConverter())()` gravando 80 ou 100 |
| UQ composta | `uniqueKeys` na tabela |

Enums do domínio: `TipoLancamento` (receita, despesa), `Periodicidade` (mensal 1, semestral 6, anual 12 meses),
`StatusOcorrencia` (pendente, confirmada, ignorada), `FaixaAlerta` (oitenta = 80, cem = 100). Cada um com `.rotulo`;
`TipoLancamento` também com `.rotuloPlural` ("Despesas", "Receitas").

## 10. UI

- Guia visual: docs/design.md (princípios, tokens, componentes e padrões de tela). Tela nova ou mudada segue o guia.
- Cor só do tema (`colorScheme` + `CoresDaMarca` + `Tom`); texto só do `textTheme` (+ `TipografiaDaMarca`). Em
  `ui/features`, nada de `Color(...)`, `Colors.x`, `fontSize` ou `fontWeight`. Toda tela em claro e escuro.
- Receita e despesa nunca só pela cor: ícone do tipo (`tipo.icone`) e sinal no valor.
- Componente com texto não tem altura fixa: a fonte do sistema escala até 1,3×.
- Aviso só por `mostrarErro`/`mostrarSucesso`; pergunta por `mostrarConfirmacao`; pop depois de await só pelo
  `fecharSeAtual`.
- Busca e filtro de lista na VM, com debounce de 250 ms.
- Bottom sheet montado por função: o controller pertence ao widget; o resultado sai no `Navigator.pop(ctx, valor)`.
- Texto de tela em português, sem jargão interno; rótulo de enum no enum.
- RNF11: todo campo pelo `CampoRotulado`; todo ícone clicável com `tooltip`.
- Aba que mostra o que muda em outra tela relê quando volta a ficar visível: no `didChangeDependencies`,
  `TickerMode.valuesOf(context).enabled` passa de falso a verdadeiro (outra aba ou rota por cima) e a View chama
  `ler()` num post-frame. Hoje: Orçamento, Painel e Mais (ADR-019, ADR-025).
- Lista de campos que o `BotaoAcao` precisa achar (um por registro): `SingleChildScrollView` + `Column`, não
  `ListView` preguiçoso (ADR-011).
- Padrão repetido 3 vezes vira componente; componente sem uso sai.

## 11. Regras transversais

- Usuário corrente: todo registro tem dono. Tabela com `usuario_id` filtra por ele em toda consulta; tabela filha
  sem `usuario_id` (ocorrencia_recorrencia, aporte_meta) filtra pelo dono da tabela pai. O id vem do
  `SessaoService` (spec 02).
- Relógio injetado: VM e service que usam "hoje" recebem `agora` no construtor.
- Dinheiro: `Decimal`; valor válido maior que zero (RN01), até 2 casas e no máximo 9.999.999.999,99 (RNF09).
- Datas sem hora: meia-noite local `DateTime(a, m, d)` no service. Competência = dia 1 do mês.
- Alertas só dentro do app (sem notificação push).
- Nada de botão morto: toda rota abre uma tela real. A `TelaEmBreve` saiu quando a última rota ganhou tela (ADR-027).
- Nada de requisito novo: o que não está em docs/dominio.md nem numa spec não entra.
- Comentário só o de extrema importância (o porquê que o código não mostra). Sem comentário que repete o código,
  doc comment óbvio, banner, referência a spec ou requisito, emoji, TODO.

## 12. Mapa de telas e rotas (D10.14)

- Fora das abas: `/entrar`, `/cadastro`.
- Abas (StatefulShellRoute + NavigationBar), criadas todas na spec 03: Painel `/painel`, Lançamentos
  `/lancamentos`, Orçamento `/orcamento`, Metas `/metas`, Mais `/mais`.
- Empilhadas: `/lancamentos/novo`, `/lancamentos/:id`, `/categorias`, `/categorias/nova`, `/recorrencias`,
  `/recorrencias/nova`, `/recorrencias/pendencias`, `/orcamento/limites`, `/metas/nova`, `/metas/:id`, `/analise`.
- Mais: Categorias, Recorrências, Pendências, Análise de gastos, Sair.
- Sem sessão → `/entrar` (redirect).

## 13. Travas de arquitetura

`test/arquitetura_test.dart` lê os `.dart` de `lib/` (sem os `.g.dart`; linha que começa com `//` não conta):

1. Camadas: a VM não importa Material, Cupertino, `ui/core` nem `ui/helper`; `data/` não importa Material,
   `ui/` nem `config/dependencies`; `domain/` não importa Flutter (fora `services.dart`), `ui/` nem
   `data/services`; `utils/` não importa `data/`.
2. `customStatement`/`customSelect`/`customUpdate`/`customInsert` só em `data/local`.
3. `data/platform` não importa `data/local` nem `data/services`.
4. Fora das VMs, `ui/` só pede `getIt<XxxViewModel>()` e não tem `try`.
5. Classe de VM (nome `...ViewModel` ou `extends ChangeNotifier`) com `DescarteSeguro`; todo `Command0(`/`Command1(`
   construído dentro de `ligar(`.
6. VM sem `Future<String?>` público.
7. `Pendencia(` só em VM, `data/services` ou `domain`.
8. Nenhum `print` em `lib/`; em `ui/features`, nada de `Color(`, `Colors.`, `fontSize:` ou `fontWeight:`.
9. `ui/features` importa `ui/core` e `ui/helper` só pelo `componentes.dart`.
10. Todo arquivo de `lib/` alcançável de `lib/main.dart` por import, export ou part.
11. Um arquivo de `ui/features/<modulo>` não importa outro módulo de `ui/features` (ADR-029).

Exceção só pela entrada exata (`caminho: linha`, ou o caminho na regra 10), comentada com o motivo. A catraca falha
também quando uma exceção deixa de acontecer, para a lista só encolher. Hoje não há exceção
(as da regra 10 saíram com a spec 03, ADR-017).
Um teste confere que cada regex barra o caso que deve.

## 14. Testes e entrega

- `flutter analyze` sem nenhum issue e `flutter test` verde (`--reporter failures-only`).
- Acessibilidade: test/acessibilidade_test.dart abre cada tela no ambiente demo, em claro e escuro, e confere
  `textContrastGuideline`, `labeledTapTargetGuideline` e `androidTapTargetGuideline` (RNF10, RNF11). Tela nova entra
  na lista; o que falhar se corrige no tema ou no componente canônico. A montagem da DI dos testes de tela fica em
  `test/apoio/telas.dart`.
- O SQLite nativo funciona no `flutter test` do Windows (sqlite3 com build hooks), sem pacote extra.
- Nada de `flutter build`/`flutter run` sem motivo (D16); o visual quem confere é o André, no emulador.
- Prints sem emulador: test/visual/prints_test.dart (tag `visual`, pulada pelo dart_test.yaml no `flutter test` normal);
  `flutter test test/visual --tags visual --run-skipped` grava em build/prints/ cada tela em claro e escuro, 1× e 1,3×.

## Log de decisões (ADR)

- ADR-001 (01/12) — Arquitetura base: MVVM + Command + Result com services, só local (drift), get_it + provider,
  go_router, logging, Decimal; pastas, camadas e travas da docs/arquitetura.md.
- ADR-002 (01/12) — Nomes de tabela e coluna do A3: classe plural com `@DataClassName` no singular e `tableName`
  igual ao A3 (`usuario`, `categoria`, `lancamento`...); colunas com o nome do A3 (o drift gera snake_case).
- ADR-003 (01/12) — Pacotes além da §1 aprovados na D2: `fl_chart` (x4), `path_provider` (log diário), `crypto`
  (hash da senha local, D3), `flutter_localizations` (português no Material; ver ADR-006). Pacote novo só com
  decisão em ops/DECISOES.md.
- ADR-004 (01/12) — Material pelo pacote `material_ui`: desde o Flutter 3.47 o `package:flutter/material.dart` é
  depreciado e o `flutter create` já põe o `material_ui`. Import `package:material_ui/material_ui.dart`; a regra
  "VM sem material.dart" vale para ele.
- ADR-005 (01/12) — Versão de linguagem 3.10 (`sdk: ^3.10.0`): a partir da 3.13 o `final` em parâmetro é erro e a
  partir da 3.11 o `prefer_final_parameters` é depreciado. Assim o código da §5 fica igual e "parâmetros final"
  continua valendo. Recurso de linguagem posterior à 3.10 não entra sem decisão nova.
- ADR-006 (01/12) — Localização: `GlobalMaterialLocalizations.delegates` vem do `material_ui` (que já depende de
  `flutter_localizations`); a versão do `flutter_localizations` é depreciada, então ele não entra como dependência
  direta.
- ADR-007 (01/12) — `AppLogger` em `config/` usa o `path_provider` direto (é infraestrutura configurada antes da
  DI); sem a pasta, log só no console.
- ADR-008 (01/12) — D1: o protótipo é só local; a API do A3 é arquitetura-alvo e entra depois só nos services.
- ADR-009 (01/12) — Arquivos da base ainda sem uso (`com_pendencias`, `conversores`, `leitura_com_erro`) ficam como
  exceção da regra 10 até a primeira feature usá-los.
- ADR-010 (01/12) — D11 e D5: toda rota ainda não implementada aponta para `TelaEmBreve(titulo)`; mapa de telas
  e rotas da D10.14 (seção 12).
- ADR-011 (01/12) — `BotaoAcao` acha o campo da pendência percorrendo a árvore sob o Scaffold da tela; campo fora
  da árvore construída (item preguiçoso de `ListView` longe da tela) não rola. Formulários curtos não sofrem isso.
- ADR-012 (01/12) — D4: dados de exemplo só no ambiente demo (`--dart-define=AMBIENTE=demo`).
- ADR-013 (01/12) — D10.15: o analyzer exclui `.claude/**` (o vigia não é código do app) e `**/*.g.dart`.
- ADR-014 (01/12) — Senha local (D3 = A): sha256 iterado 10.000 vezes com sal aleatório de 16 bytes, guardado como
  "sal$hash" em hex (`domain/model/senha.dart`); o bcrypt do RNF05 fica para a API (D1). E-mail guardado em
  minúsculas e sem espaços (D10.3), normalizado no service e na VM pelo `normalizarEmail`.
- ADR-015 (01/12) — Sessão: `SessaoService` (ChangeNotifier singleton) guarda só o id do usuário no
  `flutter_secure_storage` pelo `CofreSeguro`; é o `refreshListenable` do router, que redireciona por ele. Cofre
  ilegível na abertura vira "sem sessão" (log de aviso). Falhas de conta e sessão: `FalhaDaConta` (`FalhaComMensagem`).
- ADR-016 (01/12) — Abas: `StatefulShellRoute.indexedStack` com a `AbasView` (`ui/features/abas`, sem VM) e a
  `NavigationBar` das 5 abas. As rotas empilhadas (formulário, detalhe e as do Mais) usam o navegador raiz
  (`parentNavigatorKey`), cobrindo a barra; a volta do formulário relê a lista pelo `await context.push`.
- ADR-017 (01/12) — Lançamentos: validação do valor (maior que zero, 2 casas, teto) no domínio
  (`domain/model/valor.dart`), usada pela VM e pelo service; recusa do service por `FalhaDoLancamento`
  (`FalhaComMensagem`). `registrar` recebe o tipo escolhido para conferir a categoria (RN02). Saem as exceções
  da regra 10 (ADR-009): `conversores` e `leitura_com_erro` passam a ser usados.
- ADR-018 (01/12) — Orçamento (spec 04): `OrcamentoService` com `verificarLimites` (UC09) sem transação própria:
  roda dentro da de quem grava (`definirLimites` e `LancamentoService.registrar`, só para despesa) e devolve os
  alertas novos. Limite total = soma dos limites; gasto total = todas as despesas do mês (D9 = A). O service confere
  o alerta antes de inserir, porque o NULL do total não colide no índice único. Percentual truncado em 1 casa
  (79,96% aparece 79,9%, coerente com o alerta). Os alertas novos vão na mensagem de sucesso: o `Command0<bool>`
  continua e a VM expõe `mensagemDeSucesso` (`mensagemComAlertas` do domínio). Tela de limites lê pelo
  `OrcamentoService.limitesParaDefinir` (a VM não sabe quem está logado). Campo de limite apagado = sem limite
  (D10.7); texto que não vira número é pendência "Valor inválido", não "sem limite" (a View passa `vazio`).
- ADR-019 (01/12) — Releitura da aba pelo `TickerMode` (seção 10): o `StatefulShellRoute.indexedStack` mantém a aba
  viva e escondida, e o Overlay desliga o ticker da rota coberta; os dois chegam à View como `TickerMode` falso.
  Cobre a troca de aba e a volta de uma rota empilhada, sem serviço notificador.
- ADR-020 (01/12) — Painel (spec 05): `AnaliseService.painel(competencia)` devolve o saldo até hoje (independe do mês,
  D10.13), receitas e despesas do mês pela data (inclusive data futura dentro do mês) e a quantidade de alertas do mês.
  `LancamentoDao.ate` e `noPeriodo` incluem o dia inteiro das pontas e trazem (data, valor, tipo); as somas ficam no
  domínio (`analise_gastos.dart`). Na troca de mês o saldo fica na tela e só a parte do mês espera. Rota inicial
  passa a `/painel` (substitui a parte "inicial" do ADR-016). O link de alertas leva à aba Orçamento, no mês que ela
  já mostra.
- ADR-021 (01/12) — Dados de exemplo (spec 06): `DadosExemploService.gerarPara(usuarioId)` grava pelos DAOs, dentro da
  transação do cadastro, 3 receitas e 18 despesas fixas nos 2 meses até o `agora` (dias sorteados com semente fixa),
  limites do mês atual em Alimentação (91%), Transporte (115%) e Lazer (20%) e roda o `verificarLimites`. A escolha do
  ambiente fica na DI (`ContaService.dadosExemplo` nulo no dev): `data/` não lê `config/`. Como o cadastro ainda não
  tem sessão, `verificarLimites` aceita `usuarioId` opcional (sem ele, o da sessão).
- ADR-022 (01/12) — Fechamento (spec 07): o `lerDecimal` lê qualquer quantidade de casas, e a VM recusa mais de 2 com
  "Use no máximo 2 casas decimais" (antes "10,555" virava nulo e aparecia "Informe o valor"). O formulário de
  lançamento recebe `vazio` como o de limites (ADR-018): campo apagado = "Informe o valor" (oculta até a tentativa);
  texto que não vira número = "Valor inválido", que bloqueia na hora. Material para o documento em
  docs/para-o-documento.md.
- ADR-023 (01/12) — Lançamentos completos (extra x1): o `LancamentoView` serve ao novo e à edição (`/lancamentos/:id`;
  id que não é número vira 0 e a tela mostra "Lançamento não encontrado"). Os campos nascem depois da leitura
  (`_Formulario` cria os controllers no `initState`). `editar` mantém a categoria atual mesmo desativada (D10.6) e roda
  o `verificarLimites` na mesma transação para o mês de antes (se era despesa) e o de agora (se é despesa); `excluir`
  faz o mesmo para o mês do lançamento. Filtros do histórico na VM, com espera de 250 ms injetável (`espera`), e no
  `where` do `LancamentoDao.listar` (pontas do período com o dia inteiro). `TelaBase` ganha `acoes` (AppBar) para o
  excluir, com `mostrarConfirmacao`.
- ADR-024 (01/12) — Categorias (extra x2): `CategoriaService` (`listar`, `criar`, `desativar`) com recusa por
  `FalhaDaCategoria` (`FalhaComMensagem`). Nome repetido = mesmo tipo e mesma `chaveDoNomeDaCategoria` (sem espaços nas
  pontas, minúsculas; `domain/model/nome_da_categoria.dart`), comparado em Dart sobre as categorias do usuário e do
  tipo (o `lower()` do SQLite só trata ASCII); a desativada também conta, porque a chave única da tabela a inclui.
  `CategoriaDao.desativar` devolve as linhas alteradas: zero = não é do usuário. A tela nova recebe o tipo da lista
  pela query (`Rotas.novaCategoria(tipo)`).
- ADR-025 (02/12) — Recorrências (extra x3): `RecorrenciaService` grava pelos DAOs (`RecorrenciaDao`, `OcorrenciaDao`,
  `LancamentoDao`) sem chamar o `LancamentoService`, para não abrir transação aninhada; cada operação tem uma transação
  só, e a confirmação roda o `verificarLimites` dentro dela (como o `registrar`). `pendentes()` gera as datas que faltam
  até hoje (`datasPrevistas`, no domínio) com `insertOrIgnore` sobre a chave única {recorrência, data prevista}, então
  repetir não duplica. `cadastrar` recebe o tipo para conferir a categoria (como o `registrar`); `confirmar` só confere
  RN01 e usa a categoria e a descrição da recorrência (D10.11). `lancamento_id` com `onDelete: setNull`: excluir o
  lançamento gerado não é barrado pela chave e a ocorrência continua confirmada. Recusas por `FalhaDaRecorrencia`.
  A confirmação abre um bottom sheet que só devolve a escolha (`Navigator.pop`); valor e data editados ficam na
  `PendenciasViewModel` (que chega ao sheet por `ChangeNotifierProvider.value`) e o comando roda na tela. O Mais conta
  as pendências pelo mesmo `pendentes()` (gera antes de contar) e relê pelo `TickerMode` ao voltar a ficar visível.
- ADR-026 (02/12) — Análise (extra x4): `AnaliseService.painel` passa a trazer `despesasPorCategoria` (a maior primeiro,
  com a parte de cada uma no total de despesas); `comparacao` lê as despesas do mês e do anterior (duas consultas
  `noPeriodo`) e só lista categoria com gasto em algum dos dois; `evolucao` lê os 6 meses numa consulta e agrupa em
  `totaisPorMes`, com o mês vazio zerado. `ValorDoTipo` ganha `categoriaId`; os nomes vêm do `CategoriaDao.listar`
  com as desativadas (RN03). Variação (RN10) e participação com 1 casa, metade para longe do zero; variação nula =
  "Sem base de comparação" (texto da VM). Gráficos com `fl_chart` (rosca no Painel, barras agrupadas na Análise), sem
  toque; o `Decimal` vira `double` só na View, para desenhar. O valor sempre aparece em texto (legenda, lista) e o
  gráfico fica fora do leitor de tela (`ExcludeSemantics`). Cores da rosca do `colorScheme` e das `CoresDaMarca`,
  num ciclo de 8. O seletor de mês, na 3ª repetição, vira o componente `SeletorDeMes`.
- ADR-027 (02/12) — Metas (extra x5): `MetaService` (`criar`, `registrarAporte`, `listar`, `detalhe`) com recusa por
  `FalhaDaMeta`; cada gravação é uma linha só, então sem transação nem `agora` (quem sabe "hoje" é a VM do aporte).
  Acumulado somado em Dart a partir do `MetaDao.aportes` de cada meta; progresso (`progressoDaMeta`) truncado em 1
  casa, como o consumo do orçamento, e pode passar de 100% (D10.12); `faltaParaMeta` nunca negativo. O aporte não
  toca em lançamento (RN09). O formulário reaproveita o `pendenciaDoValor` da nova recorrência. Prazo opcional:
  o campo mostra "Sem prazo" e, com data, um botão "Sem prazo" que a apaga. O aporte segue o molde das pendências
  (ADR-025): a folha só devolve a escolha e o comando roda na tela. A barra de progresso, na 3ª repetição, vira o
  componente `BarraDeProgresso` (Orçamento, Metas, Meta). Sem rota "em breve", a `TelaEmBreve` sai (componente sem
  uso; substitui a parte de componente do ADR-010).
- ADR-028 (02/12) — Acessibilidade (extra x6): teste de diretrizes em todas as telas, claro e escuro, com o banco em
  memória, sessão e `agora` fixos e os dados de exemplo. O único que falhava era o `BotaoAcao` bloqueado: usava a
  transparência do botão desabilitado (contraste 2,3:1), mas continua ativo. Passa a `surfaceContainerHighest` com
  texto `onSurfaceVariant`, ainda cinza e distinto do botão livre.
- ADR-029 (02/12) — Revisão: o `pendenciaDoValor` sai da nova recorrência para `domain/model/valor.dart` (substitui o
  "reaproveita o `pendenciaDoValor` da nova recorrência" do ADR-027); lançamento, recorrência, pendências, meta e
  aporte usam o mesmo, sem mudar mensagem. Nova trava 11: uma feature não importa outra; o que duas usam mora no
  domínio ou em `utils/`.
- ADR-030 (03/12) — Redesign, fundação (D18): direção visual em docs/design.md (índigo, fundo neutro frio, cartões sem
  sombra, botões em pílula, fonte do sistema sem arquivo nem download). `ColorScheme.fromSeed` com os papéis principais
  trocados por tons fixos (substitui a semente 0xFF2B5C8F do ADR-001) e temas de todos os widgets do Material no
  `tema.dart`, para a tela não estilizar. `CoresDaMarca` ganha os fundos e a paleta do gráfico (sem verde e vermelho,
  que significam receita e despesa); `Tom` junta frente e fundo. Componentes novos em `ui/core`: `CartaoSecao`,
  `CabecalhoDeSecao`, `ValorEmDestaque`, `IconeDestacado`, `ItemDeLista`, `Etiqueta`, `EstadoVazio`, `SeletorDeTipo`
  (repetido em 4 telas) e `CampoDeData` (repetido em 5); cada um nasce com pelo menos um uso e as telas restantes
  migram na onda 2. Contratos antigos mantidos; `BotaoAcao` ganha `icone`, `CampoDecimal` mostra "R$ ".
- ADR-031 (03/12) — Redesign, integração: o que a onda 2 deixou repetido entre features (a trava 11 não deixa uma
  importar outra) vai para `ui/core`, sem mudança visual: `ChipsDeCategoria` (lançamento, histórico, recorrência),
  `ValorComSinal` (o `ValorDoTipo` da recorrência e o valor do histórico; outro nome porque `ValorDoTipo` já é um
  typedef do domínio), `TextoSecundario` (o `_TextoSecundario` da Análise e o `_ComIcone` das Metas, que eram o mesmo
  texto com e sem ícone), `ItemDaLegenda` (Painel e Análise) e `LinhaDeProgresso` (Orçamento e Metas). O campo de valor
  grande vira `CampoDecimal(destaque: true)`, que ganha também `autofocus` (folha do aporte) e `textInputAction`
  (Limites: "próximo" até o último campo). Ficam na feature: `CartaoComAcoes` (só recorrências), a aparência da faixa
  de alerta (só Orçamento), o `CampoDeSenha` (só conta) e o resumo do detalhe da meta (`ValorEmDestaque` alinhado
  pela base com o percentual, que a `LinhaDeProgresso` não cobre).
