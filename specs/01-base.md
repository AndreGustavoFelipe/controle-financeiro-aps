# Spec 01 — Base (esforço xhigh: `executor-forte`)

É a "primeira entrega = só a base" da §13.2 da arquitetura. Nenhuma feature de negócio.
Decisões: D2 (b, d), D7, D8, D11. Sem D2(b): AppLogger só no console, com ADR anotando a pendência.

## Entregáveis

1. Projeto: `flutter create --platforms=android,ios --project-name controle_financeiro .` na raiz
   (RNF01: Android e iOS). Remover o app contador, o `test/widget_test.dart` do modelo e o `flutter_lints`
   que o `flutter create` põe no pubspec. O kit já traz o `.gitignore` completo (Flutter + vigia); o
   `flutter create` não sobrescreve. Os `.g.dart` gerados vão para o git.
2. `pubspec.yaml`: só a stack da §1 da arquitetura (+ os pacotes aprovados na D2). Adicionar com
   `flutter pub add` / `flutter pub add --dev` (versões atuais; não fixar versão de memória).
   - dependências: drift, drift_flutter, get_it, provider, go_router, logging, decimal, intl,
     shared_preferences, flutter_secure_storage (+ path_provider, flutter_localizations se aprovados).
   - dev: drift_dev, build_runner (flutter_test já vem).
   - Pacote novo além disso: pare e devolva CONFLITO.
3. `analysis_options.yaml`: exatamente as regras da §1 da arquitetura, sem `include` de pacote de lints,
   `prefer_final_parameters` para "parâmetros final", e
   `analyzer: exclude: [".claude/**", "**/*.g.dart"]` (D10.15).
4. Pastas da §2 da arquitetura, todas criadas conforme forem usadas (pasta vazia não precisa existir).
5. Arquivos da §5, copiados da arquitetura (mesmo código, só os imports necessários):
   `utils/result.dart`, `utils/command.dart`, `utils/descarte_seguro.dart`, `utils/leitura_com_erro.dart`,
   `utils/mensagem_erro.dart`, `utils/com_pendencias.dart`, `domain/model/pendencia.dart`,
   `ui/core/ouvir_resultado.dart`.
6. `utils/conversores.dart`: `DecimalConverter` (§6). `utils/formato.dart`: `formatarMoeda(Decimal)` →
   "R$ 1.234,56" sem passar por double (negativo: "-R$ 1.234,56"); `formatarData(DateTime)` → "01/12/2026";
   `formatarMes(DateTime)` → "dezembro de 2026"; `lerDecimal(String)` → `Decimal?` do formato brasileiro
   ("1.234,56", "10", "10,5"; rejeita mais de 2 casas e texto inválido).
7. `data/local/app_database.dart`: `AppDatabase` com `schemaVersion => 1`, sem tabelas, `MigrationStrategy`
   com `onCreate: createAll`, `onUpgrade` com o comentário "um passo por versão" e
   `beforeOpen: PRAGMA foreign_keys = ON`. Gerar com build_runner. Se o drift não gerar banco sem tabela,
   antecipe as tabelas `usuario` e `categoria` da spec 02 como versão 1 (a 02 então não sobe versão) e
   registre um ADR.
8. `config/`: `dependencies.dart` + `dependencies/{local,platform,services,view_models}.dart` (part files da §6),
   `router.dart` com `criarRouter()` e caminhos em constantes, `environment.dart`
   (`enum Ambiente { dev, demo }` lido de `--dart-define=AMBIENTE`, padrão dev), `app_logger.dart`
   (um arquivo por dia, podado em 7 dias, se D2(b) aprovado).
9. `main.dart`: `WidgetsFlutterBinding.ensureInitialized()` → configurar log → `initializeDateFormatting('pt_BR')`
   → `await setupDependencies()` → `runApp`. `MaterialApp.router` com tema claro/escuro, `ThemeMode.system`,
   locale pt_BR (+ delegates se D2(d) aprovado), título "Controle Financeiro".
10. `ui/helper/`: tema claro e escuro por `ColorScheme.fromSeed`, uma `ThemeExtension` da marca com as cores
    semânticas (receita, despesa, aviso/âmbar, bloqueio/vermelho, progresso ok) e uma extensão de tipografia
    (valor monetário grande, rótulo de campo). Espaçamentos em constantes.
11. Componentes canônicos da §5 em `ui/core/`, exportados por `componentes.dart`: `TelaBase`, `BotaoAcao`,
    `ConteudoOuErro`, `CampoRotulado`, `CampoDecimal` (usa `lerDecimal`), `mostrarErro`, `mostrarSucesso`,
    `mostrarConfirmacao`, `ouvirResultado`, `fecharSeAtual` e `TelaEmBreve(titulo)` (D11: `TelaBase` com o
    título e o texto "Será implementada em breve." do tema; sem ViewModel). Sem altura fixa em componente
    com texto (§9). Cores e textos só do tema. Rótulo acessível em campo e botão (RNF11).
12. Rota inicial provisória `/` com `TelaEmBreve('Controle Financeiro')`, só para o app abrir. A 02 substitui.
13. `test/arquitetura_test.dart` com as 10 regras da §10 (modelo da arquitetura; exceções só por linha exata
    comentada, lista que só encolhe). Regra 10 (alcançável do main): seguir os imports de `lib/main.dart`.
14. `docs/system-design.md`: a arquitetura deste app (resumo fiel da docs/arquitetura.md + o mapa de tipos,
    as regras transversais e o mapa de telas da specs/00-spec-pai.md §6) e o log de decisões (ADR) no fim,
    começando com: ADR-001 arquitetura base; ADR-002 nomes de tabela do A3; ADR-003 pacotes aprovados (D2);
    uma linha por decisão respondida em ops/DECISOES.md que afete padrão.

## Testes obrigatórios

- arquitetura_test (as 10 regras) passando com a base.
- Command: toque duplo barrado; exceção vira `Result.error`; Error do Dart vira `FalhaInesperada`.
- DescarteSeguro: `notifyListeners` depois do dispose não lança; fonte ligada é descartada.
- ComPendencias/Pendencia: `oculta` só aparece após a tentativa; `avisa` vira aviso antes e bloqueio depois;
  `primeiroBloqueio` respeita `acoes`.
- mensagemDeErro: FalhaComMensagem, "Exception: x", genérico.
- formato: formatarMoeda (0; 1234,5; 1000000; negativo), lerDecimal (válidos e inválidos), formatarMes.
- AppDatabase abre em memória (`NativeDatabase.memory()`) com foreign_keys ligado. Faça este teste primeiro:
  ele mostra cedo se o `flutter test` acha o SQLite no Windows.

## Pronto quando

- `flutter analyze` sem nenhum issue; `flutter test` verde.
- `flutter run` abre a tela inicial em claro e escuro (conferência do André).
- Se `flutter test` não achar o SQLite nativo (os testes rodam no Windows, não no emulador), devolva DÚVIDA
  com o erro; não adicione pacote por conta própria. Se o André indicou um projeto Flutter de referência
  (D13), veja antes como ele resolve.

## Fora do escopo

Tabelas, features, telas de negócio.
