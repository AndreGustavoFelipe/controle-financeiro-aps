# Arquitetura base do app — leia antes de escrever qualquer código

Vamos construir juntos um app Flutter, da base às funcionalidades finais. A
arquitetura é a de um app de produção que eu mantenho: **MVVM + Command +
Result** (a recomendada pelo time do Flutter, a do exemplo Compass), com
**serviços** que juntam as fontes de dados. Diferença deste app: **é só
local**. Não tem servidor nem HTTP: os dados ficam no SQLite do dispositivo
(drift). Siga esta base em todo código. Se algo pedir para fugir dela, pare e
me pergunte antes.

## 1. Stack

- Flutter 3.47+ / Dart 3.9+ (records, sealed classes, pattern matching).
- `drift` + `drift_flutter` (SQLite); `drift_dev` + `build_runner` no dev.
- `get_it` (service locator) + `provider` (a ViewModel na subárvore da tela).
- `go_router` (navegação).
- `logging` (todo log; nunca `print`).
- `decimal` para dinheiro e quantidade (nunca `double`); `intl` para formatar.
- `shared_preferences` (preferência simples), `flutter_secure_storage` (segredo).
- `analysis_options.yaml` estrito: `strict-casts`, `strict-inference`,
  `strict-raw-types`; `always_use_package_imports`, `prefer_single_quotes`,
  `require_trailing_commas`, `prefer_expression_function_bodies`,
  `avoid_dynamic_calls`, `avoid_types_on_closure_parameters`;
  `unawaited_futures` como warning e `use_build_context_synchronously` como
  erro. Parâmetros `final`.

## 2. Pastas de `lib/`

```
config/      DI: dependencies.dart + dependencies/{local,platform,services,view_models}.dart
             router.dart, environment.dart (flavors por --dart-define), app_logger.dart
data/
  local/     só o SQLite: app_database.dart, tables/, dao/, migrações
  platform/  só os plugins do dispositivo, cada um atrás de uma classe nossa
             (prefs, cofre, câmera, compartilhar, conectividade...)
  services/  a regra que precisa de dados: junta local + platform
domain/
  enums/     enums de negócio (o rótulo de tela mora no enum: .rotulo)
  model/     modelos e cálculos puros, sem Flutter: testáveis sem banco
ui/
  core/      componentes canônicos, exportados pelo barrel componentes.dart
  features/  uma pasta por módulo: xxx_view.dart + xxx_view_model.dart
  helper/    tema, tipografia, espaçamentos
utils/       result.dart, command.dart, descarte_seguro.dart, leitura_com_erro.dart,
             com_pendencias.dart, mensagem_erro.dart, conversores, formato.dart
```

`data/remote/` não existe aqui. Se um dia houver servidor, ele entra como a
quarta pasta de `data/` (cliente HTTP, DTOs sem drift, uma `XxxApi` por área
com os caminhos em `static const`), e **só os services** passam a usá-la:
ViewModel e View não mudam. O service existe para isso.

## 3. Camadas

| Camada | Faz | Nunca |
|---|---|---|
| **View** (`*_view.dart`) | desenha o estado da VM e encaminha eventos | regra de negócio; `try`; ler service ou DAO do `getIt`; montar `Pendencia` |
| **ViewModel** (`*_view_model.dart`, `ChangeNotifier`) | estado + `Command`s; compõe services e o domínio | `material.dart` (no máximo `widgets.dart`, pelo `TextEditingController`); SQL |
| **Service** (`data/services`) | regra que precisa de dados; abre transação; junta DAO + platform | importar UI ou a DI |
| **DAO** (`data/local/dao`) | toda consulta e gravação | regra de negócio |
| **Platform** (`data/platform`) | adapta um plugin | importar `local/` ou `services/` |
| **Domain** (`domain/`) | modelos e cálculos puros | importar Flutter (fora `services.dart`) ou services |

- **Não há camada de repositório.** A VM recebe services pelo construtor e,
  para leitura simples, pode receber o DAO direto. Gravação composta, regra e
  o que junta duas fontes passam por um service.
- A classe de linha que o drift gera (`Despesa`, `Cliente`...) é o modelo que
  UI e domínio usam; não crie entidade espelho sem motivo.
- `utils/` não importa `data/`; `data/` não importa `ui/` nem a DI.

## 4. A régua das ações

| O quê | Como |
|---|---|
| **Toque que grava** (ou que um dia irá à rede) | `Command0`/`Command1` → `Result<T>`, criado pelo `ligar` na VM e consumido na View pelo `ouvirResultado`. Nunca `try/catch` na View; nunca `Future<String?>` ("mensagem ou nulo"). |
| **Leitura ao abrir a tela** | estado observável, rodada pelo `rodarLeitura` do `LeituraComErro`: a falha vira `erroLeitura`, e a tela mostra o erro com "Tentar de novo". Nunca a espera eterna. |
| **Consulta sem efeito** | método comum da VM. |
| **Validação** | estado: a lista de `Pendencia` que a VM recalcula do estado atual (`conferir()`), síncrona e só em memória. O que vem do banco é lido antes (na abertura da tela) e chega pronto. Nunca `mostrarErro` com texto de validação. |

O caminho de um toque:

```
toque → View: vm.salvar.execute()
      → Command: running = true (indicador no botão, toque duplo barrado)
      → VM._salvar: tentar(acao) → com bloqueio: Ok(false), a marca acende, nada grava
                    → service.registrar() → DAO (transação no service)
                    → Result.ok(...) | Result.error(e)
      → Command: running = false, guarda o result, notifica
      → View.build: ouvirResultado → aoOk (limpa, mostrarSucesso)
                                   | mostrarErro(mensagemDeErro(e))
```

## 5. Código base

### utils/result.dart
```dart
sealed class Result<T> {
  const Result();
  const factory Result.ok(final T value) = Ok._;
  const factory Result.error(final Exception error) = Error._;
}

final class Ok<T> extends Result<T> {
  const Ok._(this.value);
  final T value;
  @override
  String toString() => 'Result<$T>.ok($value)';
}

final class Error<T> extends Result<T> {
  const Error._(this.error);
  final Exception error;
  @override
  String toString() => 'Result<$T>.error($error)';
}
```

### utils/command.dart
```dart
typedef CommandAction0<T> = Future<Result<T>> Function();
typedef CommandAction1<T, A> = Future<Result<T>> Function(A);

final Logger _log = Logger('Command');

/// O erro que não é Exception (um Error do Dart), embrulhado para caber no
/// Result. A tela mostra a mensagem genérica; a causa vai ao log.
class FalhaInesperada implements Exception {
  const FalhaInesperada(this.causa);
  final Object causa;
  @override
  String toString() => 'FalhaInesperada: $causa';
}

/// Encapsula uma ação da VM: expõe running/result e barra o toque duplo.
abstract class Command<T> extends ChangeNotifier with DescarteSeguro {
  bool _running = false;
  bool get running => _running;

  Result<T>? _result;
  Result<T>? get result => _result;
  bool get error => _result is Error;
  bool get completed => _result is Ok;

  void clearResult() {
    _result = null;
    notifyListeners();
  }

  Future<void> _execute(final CommandAction0<T> action) async {
    if (_running) return;
    _running = true;
    _result = null;
    notifyListeners();
    try {
      _result = await action();
    } catch (e, st) {
      // A ação devia devolver o erro no Result; o que escapou vai ao log.
      _log.warning('a ação do Command lançou em vez de devolver', e, st);
      _result = Result<T>.error(e is Exception ? e : FalhaInesperada(e));
    } finally {
      _running = false;
      notifyListeners();
    }
  }
}

class Command0<T> extends Command<T> {
  Command0(this._action);
  final CommandAction0<T> _action;
  Future<void> execute() => _execute(_action);
}

class Command1<T, A> extends Command<T> {
  Command1(this._action);
  final CommandAction1<T, A> _action;
  Future<void> execute(final A argument) => _execute(() => _action(argument));
}
```

### utils/descarte_seguro.dart — toda ViewModel usa
```dart
/// O ChangeNotifier que sobrevive ao await que volta depois do dispose.
mixin DescarteSeguro on ChangeNotifier {
  bool _descartado = false;
  final List<ChangeNotifier> _ligadas = [];

  bool get descartado => _descartado;

  /// Liga a fonte (o Command, uma sub-VM) a esta: cada aviso dela é um aviso
  /// desta (o running chega à tela), e o dispose desta a descarta.
  /// Serviço global NÃO se liga: a VM o ouve e deixa de ouvir à mão.
  @protected
  T ligar<T extends ChangeNotifier>(final T fonte) {
    _ligadas.add(fonte..addListener(notifyListeners));
    return fonte;
  }

  @override
  void notifyListeners() {
    if (!_descartado) super.notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    for (final fonte in _ligadas) {
      fonte
        ..removeListener(notifyListeners)
        ..dispose();
    }
    _ligadas.clear();
    super.dispose();
  }
}
```

### utils/leitura_com_erro.dart
```dart
/// A leitura que abre a tela, com o erro como estado.
mixin LeituraComErro on ChangeNotifier {
  static final Logger _log = Logger('LeituraComErro');

  String? _erroLeitura;
  String? get erroLeitura => _erroLeitura;

  /// Roda a leitura (na abertura e no "Tentar de novo"); o que ela lança vai
  /// ao log com o stack e vira erroLeitura, a frase amigável.
  @protected
  Future<void> rodarLeitura(final Future<void> Function() leitura) async {
    if (_erroLeitura != null) {
      _erroLeitura = null;
      notifyListeners();
    }
    try {
      await leitura();
    } catch (e, st) {
      _log.warning('a leitura da tela falhou', e, st);
      _erroLeitura = mensagemDeErro(e);
      notifyListeners();
    }
  }
}
```

### utils/mensagem_erro.dart
```dart
/// A falha que já traz a frase para a tela (a recusa de uma regra no service).
abstract interface class FalhaComMensagem implements Exception {
  String get mensagemAmigavel;
}

/// Traduz qualquer erro para a frase da tela: nunca o tipo nem o stack.
String mensagemDeErro(final Object erro) {
  if (erro is FalhaComMensagem) return erro.mensagemAmigavel;
  final texto = erro.toString();
  if (texto.startsWith('Exception: ')) {
    return texto.substring('Exception: '.length);
  }
  return 'Não foi possível concluir. Tente novamente.';
}
```

### domain/model/pendencia.dart — a validação como dado
```dart
class Pendencia {
  const Pendencia({
    required this.campo,
    required this.mensagem,
    this.id,
    this.explicacao,
    this.solucoes = const [],
    this.bloqueia = true,
    this.antesDaTentativa = AntesDaTentativa.bloqueia,
    this.acoes = const {},
  });

  final Enum campo;            // o campo dono: constante do enum de campos da tela
  final int? id;               // numa lista, o registro dono
  final String mensagem;       // a frase curta sob o campo (~6 palavras, sem ponto)
  final String? explicacao;    // a ajuda do (?): o que aconteceu, com o número
  final List<String> solucoes; // "Possíveis soluções", da mais barata à mais cara
  final bool bloqueia;         // true trava a ação (vermelho); false só avisa (âmbar)
  final AntesDaTentativa antesDaTentativa;
  final Set<Enum> acoes;       // as ações que ela trava; vazio = todas

  Pendencia comoAviso() => Pendencia(
    campo: campo,
    id: id,
    mensagem: mensagem,
    explicacao: explicacao,
    solucoes: solucoes,
    bloqueia: false,
    acoes: acoes,
  );
}

enum AntesDaTentativa {
  oculta,   // obrigatório vazio: não acusa o erro que o usuário ainda não cometeu
  avisa,    // âmbar até a tentativa; depois trava
  bloqueia, // regra estourada: vermelho na hora (o padrão)
}

List<Pendencia> pendenciasVisiveis(
  final Iterable<Pendencia> conferidas,
  final Set<Enum> tentadas,
) => [
  for (final p in conferidas)
    if (!p.bloqueia ||
        p.antesDaTentativa == AntesDaTentativa.bloqueia ||
        _tentada(p, tentadas))
      p
    else if (p.antesDaTentativa == AntesDaTentativa.avisa)
      p.comoAviso(),
];

Pendencia? primeiroBloqueio(
  final Iterable<Pendencia> conferidas,
  final Enum acao,
) => conferidas
    .where((final p) => p.bloqueia && (p.acoes.isEmpty || p.acoes.contains(acao)))
    .firstOrNull;

bool _tentada(final Pendencia p, final Set<Enum> tentadas) =>
    p.acoes.isEmpty ? tentadas.isNotEmpty : p.acoes.any(tentadas.contains);
```

### utils/com_pendencias.dart
```dart
mixin ComPendencias on ChangeNotifier {
  final Set<Enum> _tentadas = {};

  /// Tudo o que falta ou estourou, lido do estado de agora: uma linha por
  /// validação. Síncrono, só memória.
  List<Pendencia> conferir();

  /// O toque no botão apagado (ou o comando que começa): registra a tentativa
  /// e devolve o primeiro bloqueio da ação (nulo = livre).
  Pendencia? tentar(final Enum acao) {
    _tentadas.add(acao);
    notifyListeners();
    return bloqueioDe(acao);
  }

  /// O formulário que recomeça na mesma VM volta a esperar a tentativa.
  @protected
  void esquecerTentativas() => _tentadas.clear();

  List<Pendencia> get pendencias => pendenciasVisiveis(conferir(), _tentadas);

  /// Para o `pendencia:` do campo: a que bloqueia antes da que avisa.
  Pendencia? pendenciaDe(final Enum campo, {final int? id}) {
    final doCampo = pendencias.where((final p) => p.campo == campo && p.id == id);
    return doCampo.where((final p) => p.bloqueia).firstOrNull ?? doCampo.firstOrNull;
  }

  /// Para o `bloqueio:` do botão: inclusive o ainda oculto (o botão já nasce apagado).
  Pendencia? bloqueioDe(final Enum acao) => primeiroBloqueio(conferir(), acao);
}
```

### ui/core/ouvir_resultado.dart
```dart
/// Consome, uma vez, o resultado do comando que terminou. Chame no build.
/// Sem aoErro, o padrão é mostrarErro(mensagemDeErro(erro)).
void ouvirResultado<T>(
  final BuildContext context,
  final Command<T> comando, {
  final void Function(T valor)? aoOk,
  final void Function(Exception erro)? aoErro,
}) {
  final resultado = comando.result;
  if (resultado == null || (resultado is Ok<T> && aoOk == null)) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!identical(comando.result, resultado) || !context.mounted) return;
    comando.clearResult();
    switch (resultado) {
      case Ok<T>(:final value):
        aoOk!(value);
      case Error<T>(:final error):
        if (aoErro != null) {
          aoErro(error);
        } else {
          mostrarErro(context, mensagemDeErro(error));
        }
    }
  });
}

/// O pop depois de await: só fecha se a rota ainda é a da frente (o segundo
/// toque durante a transição não fecha a tela de baixo).
bool fecharSeAtual<T extends Object?>(final BuildContext context, [final T? resultado]) {
  if (!context.mounted) return false;
  final rota = ModalRoute.of(context);
  if (rota != null && !rota.isCurrent) return false;
  Navigator.of(context).pop(resultado);
  return true;
}
```

### Componentes canônicos mínimos (ui/core, pelo barrel componentes.dart)

| Componente | Contrato |
|---|---|
| `TelaBase` | Scaffold padrão: título, corpo, rodapé fixo com a ação principal |
| `BotaoAcao` | `rotulo`, `onPressed`, `ocupado` (indicador de progresso no botão enquanto o comando roda), `bloqueio` (`Pendencia?`: aparece apagado), `aoBloqueado` (o toque no apagado acende as marcas e rola até a primeira) |
| `ConteudoOuErro` | `pronto`, `erro`, `aoTentarDeNovo`, `child`: o indicador de espera enquanto não está pronto, ou a frase com "Tentar de novo", ou o conteúdo |
| `CampoRotulado` | rótulo fora do campo + `pendencia`: borda e frase curta em vermelho (bloqueia) ou âmbar (avisa), e o (?) que abre a explicação e as soluções |
| `CampoDecimal` | campo numérico no formato brasileiro que devolve `Decimal?` |
| `mostrarErro` / `mostrarSucesso` | o aviso padrão de falha e de sucesso (nunca `SnackBar` na mão) |
| `mostrarConfirmacao` | pergunta antes de ação irreversível; devolve `bool` |

## 6. Exemplo de ponta a ponta (feature "Despesa")

### Tabela e conversor
```dart
class DecimalConverter extends TypeConverter<Decimal, String> {
  const DecimalConverter();
  @override
  Decimal fromSql(final String fromDb) => Decimal.parse(fromDb);
  @override
  String toSql(final Decimal value) => value.toString();
}

@DataClassName('Despesa')
class Despesas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get descricao => text()();
  TextColumn get valor => text().map(const DecimalConverter())();
  DateTimeColumn get data => dateTime()();
}
```

### DAO
```dart
@DriftAccessor(tables: [Despesas])
class DespesaDao extends DatabaseAccessor<AppDatabase> with _$DespesaDaoMixin {
  DespesaDao(super.db);

  Future<int> inserir(final DespesasCompanion registro) =>
      into(despesas).insert(registro);

  Future<List<Despesa>> listarRecentes() => (select(despesas)
        ..orderBy([(final t) => OrderingTerm.desc(t.data)])
        ..limit(20))
      .get();

  /// Decimal fica gravado como texto: a soma é em Dart, nunca SUM() do SQL.
  Future<Decimal> totalDoDia(final DateTime dia) async {
    final inicio = DateTime(dia.year, dia.month, dia.day);
    final fim = inicio.add(const Duration(days: 1));
    final doDia = await (select(despesas)
          ..where((final t) =>
              t.data.isBiggerOrEqualValue(inicio) & t.data.isSmallerThanValue(fim)))
        .get();
    return doDia.fold<Decimal>(Decimal.zero, (final soma, final d) => soma + d.valor);
  }
}
```

### AppDatabase
```dart
@DriftDatabase(tables: [Despesas], daos: [DespesaDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (final m) => m.createAll(),
    onUpgrade: (final m, final de, final para) async {
      // um passo por versão; nunca editar um passo antigo:
      // if (de < 2) await m.addColumn(despesas, despesas.categoria);
    },
  );
}
```

### Platform
```dart
/// O adaptador do shared_preferences: a única classe que conhece as chaves.
class PreferenciasLocais {
  PreferenciasLocais(this._prefs);

  final SharedPreferences _prefs;

  Decimal? get limiteDiario =>
      Decimal.tryParse(_prefs.getString('limite_diario') ?? '');

  Future<void> definirLimiteDiario(final Decimal? valor) => valor == null
      ? _prefs.remove('limite_diario')
      : _prefs.setString('limite_diario', valor.toString());
}
```

### Service — junta as fontes (banco + dispositivo)
```dart
typedef ResumoDoDia = ({List<Despesa> recentes, Decimal total, Decimal? limite});

class DespesaService {
  DespesaService({
    required final DespesaDao dao,
    required final PreferenciasLocais preferencias,
  }) : _dao = dao,
       _preferencias = preferencias;

  final DespesaDao _dao;
  final PreferenciasLocais _preferencias;

  Future<ResumoDoDia> resumoDoDia(final DateTime dia) async => (
    recentes: await _dao.listarRecentes(),
    total: await _dao.totalDoDia(dia),
    limite: _preferencias.limiteDiario,
  );

  Future<void> registrar({
    required final String descricao,
    required final Decimal valor,
    required final DateTime data,
  }) => _dao.inserir(
    DespesasCompanion.insert(descricao: descricao, valor: valor, data: data),
  );
}
```

### ViewModel
```dart
enum CampoDespesa { descricao, valor }

enum AcaoDespesa { salvar }

class DespesaViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro, ComPendencias {
  DespesaViewModel({
    required final DespesaService servico,
    final DateTime Function()? agora,
  }) : _servico = servico,
       _agora = agora ?? DateTime.now {
    salvar = ligar(Command0<bool>(_salvar));
  }

  final DespesaService _servico;
  final DateTime Function() _agora;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> salvar;

  List<Despesa> _recentes = const [];
  List<Despesa> get recentes => _recentes;
  Decimal _totalDoDia = Decimal.zero;
  Decimal? _limite;
  bool _pronto = false;
  bool get pronto => _pronto;

  String _descricao = '';
  Decimal? _valor;

  void alterarDescricao(final String valor) {
    _descricao = valor;
    notifyListeners();
  }

  void alterarValor(final Decimal? valor) {
    _valor = valor;
    notifyListeners();
  }

  Future<void> ler() => rodarLeitura(() async {
    final resumo = await _servico.resumoDoDia(_agora());
    if (descartado) return;
    _recentes = resumo.recentes;
    _totalDoDia = resumo.total;
    _limite = resumo.limite;
    _pronto = true;
    notifyListeners();
  });

  @override
  List<Pendencia> conferir() {
    final valor = _valor;
    final limite = _limite;
    return [
      if (_descricao.trim().isEmpty)
        const Pendencia(
          campo: CampoDespesa.descricao,
          mensagem: 'Informe a descrição',
          antesDaTentativa: AntesDaTentativa.oculta,
        ),
      if (valor == null || valor <= Decimal.zero)
        const Pendencia(
          campo: CampoDespesa.valor,
          mensagem: 'Informe o valor',
          antesDaTentativa: AntesDaTentativa.oculta,
        )
      else if (limite != null && _totalDoDia + valor > limite)
        Pendencia(
          campo: CampoDespesa.valor,
          mensagem: 'Passa do limite do dia',
          explicacao:
              'Hoje já foram ${formatarMoeda(_totalDoDia)} de ${formatarMoeda(limite)}.',
          solucoes: const ['Diminua o valor', 'Ajuste o limite nas configurações'],
        ),
    ];
  }

  Future<Result<bool>> _salvar() async {
    if (tentar(AcaoDespesa.salvar) != null) return const Result.ok(false);
    try {
      await _servico.registrar(
        descricao: _descricao.trim(),
        valor: _valor!,
        data: _agora(),
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
    _descricao = '';
    _valor = null;
    esquecerTentativas();
    await ler();
    return const Result.ok(true);
  }
}
```

### View
```dart
class DespesaView extends StatelessWidget {
  const DespesaView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<DespesaViewModel>(
        // A leitura inicial começa num lugar só: a cascata do create.
        create: (_) => getIt<DespesaViewModel>()..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatefulWidget {
  const _Corpo();

  @override
  State<_Corpo> createState() => _CorpoState();
}

class _CorpoState extends State<_Corpo> {
  final _descricao = TextEditingController();
  final _valor = TextEditingController();

  @override
  void dispose() {
    _descricao.dispose();
    _valor.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<DespesaViewModel>();
    ouvirResultado(
      context,
      vm.salvar,
      aoOk: (final salvou) {
        if (!salvou) return;
        _descricao.clear();
        _valor.clear();
        mostrarSucesso(context, 'Despesa registrada.');
      },
    );
    return TelaBase(
      titulo: 'Despesas',
      rodape: BotaoAcao(
        rotulo: 'Salvar',
        ocupado: vm.salvar.running,
        bloqueio: vm.bloqueioDe(AcaoDespesa.salvar),
        aoBloqueado: () => vm.tentar(AcaoDespesa.salvar),
        onPressed: vm.salvar.execute,
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: ListView(
          children: [
            CampoRotulado(
              rotulo: 'Descrição',
              pendencia: vm.pendenciaDe(CampoDespesa.descricao),
              child: TextField(controller: _descricao, onChanged: vm.alterarDescricao),
            ),
            CampoRotulado(
              rotulo: 'Valor',
              pendencia: vm.pendenciaDe(CampoDespesa.valor),
              child: CampoDecimal(controller: _valor, aoMudar: vm.alterarValor),
            ),
            for (final d in vm.recentes)
              ListTile(
                title: Text(d.descricao),
                trailing: Text(formatarMoeda(d.valor)),
              ),
          ],
        ),
      ),
    );
  }
}
```

### DI (config/dependencies.dart + uma parte por camada)
```dart
part 'dependencies/local.dart';
part 'dependencies/platform.dart';
part 'dependencies/services.dart';
part 'dependencies/view_models.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  final prefs = await SharedPreferences.getInstance();
  _registrarLocal();
  _registrarPlatform(prefs: prefs);
  _registrarServices();
  _registrarViewModels();
}

// dependencies/local.dart
void _registrarLocal() {
  getIt
    ..registerLazySingleton<AppDatabase>(
      () => AppDatabase(driftDatabase(name: 'app')),
      dispose: (final db) => db.close(),
    )
    ..registerLazySingleton<DespesaDao>(() => getIt<AppDatabase>().despesaDao);
}

// dependencies/platform.dart
void _registrarPlatform({required final SharedPreferences prefs}) {
  getIt.registerSingleton<PreferenciasLocais>(PreferenciasLocais(prefs));
}

// dependencies/services.dart
void _registrarServices() {
  getIt.registerLazySingleton<DespesaService>(
    () => DespesaService(
      dao: getIt<DespesaDao>(),
      preferencias: getIt<PreferenciasLocais>(),
    ),
  );
}

// dependencies/view_models.dart — factory: uma VM nova por tela
void _registrarViewModels() {
  getIt.registerFactory<DespesaViewModel>(
    () => DespesaViewModel(servico: getIt<DespesaService>()),
  );
}
```

### Teste
```dart
void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({'limite_diario': '100'});
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  Future<DespesaViewModel> criarVm() async {
    final vm = DespesaViewModel(
      servico: DespesaService(
        dao: db.despesaDao,
        preferencias: PreferenciasLocais(await SharedPreferences.getInstance()),
      ),
      agora: () => DateTime(2026, 12, 1),
    );
    await vm.ler();
    return vm;
  }

  test('sem descrição não grava, e a marca só acende no toque', () async {
    final vm = await criarVm();
    expect(vm.pendenciaDe(CampoDespesa.descricao), isNull);
    await vm.salvar.execute();
    expect((vm.salvar.result! as Ok<bool>).value, isFalse);
    expect(vm.pendenciaDe(CampoDespesa.descricao), isNotNull);
    expect(await db.despesaDao.listarRecentes(), isEmpty);
  });

  test('acima do limite do dia bloqueia na hora', () async {
    final vm = await criarVm();
    vm
      ..alterarDescricao('Almoço')
      ..alterarValor(Decimal.parse('150'));
    expect(vm.bloqueioDe(AcaoDespesa.salvar)?.campo, CampoDespesa.valor);
  });
}
```

## 7. DI, navegação e log

- `get_it`: DAO, service e platform como `registerLazySingleton`; ViewModel
  como `registerFactory`. Serviço global com estado (`ChangeNotifier`) é
  singleton: a VM o ouve e deixa de ouvir à mão, nunca pelo `ligar`.
- `provider`: sempre `ChangeNotifierProvider(create: (_) => getIt<Vm>()..ler())`
  + `context.watch`. A VM que vai a outra rota chega por
  `ChangeNotifierProvider.value`. A View só lê `getIt<XxxViewModel>()`, nunca
  service ou DAO.
- `go_router`: `criarRouter()` em `config/router.dart`, caminhos em constantes;
  proteção de rota pelo `redirect`.
- `main`: `WidgetsFlutterBinding.ensureInitialized()` → configurar o log →
  `await setupDependencies()` → `runApp`.
- Log: um `Logger('NomeDaClasse')` por classe; o `AppLogger` grava um arquivo
  por dia (podado em 7 dias). Nunca `print`.

## 8. Banco (drift)

- `schemaVersion` + um passo de migração por versão; nunca editar um passo
  antigo. Teste de migração quando a base já tiver dado de usuário.
- `Decimal` gravado como texto pelo `DecimalConverter`; soma em Dart.
- Filtro no `where` do DAO, nunca `.where` em memória sobre a tabela inteira.
- **Dentro de `transaction`, só banco.** O drift guarda a transação na zona:
  o `notifyListeners`, o reler de outro service e o callback que avisa, tudo
  o que roda dentro do bloco, leem o banco por ela, e a leitura que sai
  depois do commit fica esperando uma transação que já fechou, sem erro nem
  log. Avise depois do bloco.
- Dois registros que andam juntos são gravados numa transação só, no service.
- Depois de mexer em tabela ou DAO: `dart run build_runner build`.

## 9. UI

- Cor só do tema (`colorScheme` + uma `ThemeExtension` da marca); texto só do
  `textTheme` (+ uma extensão de tipografia). Em tela, nada de `Color(...)`,
  `Colors.x`, `fontSize` ou `fontWeight`. Toda tela funciona em claro e escuro.
- Componentes canônicos em `ui/core/`, importados só pelo barrel
  `componentes.dart`. Padrão repetido 3 vezes vira componente; componente sem
  uso sai.
- Componente com texto não tem altura fixa (`BoxConstraints(minHeight:)`): a
  fonte do sistema escala até 1,3×.
- Aviso só por `mostrarErro`/`mostrarSucesso`; pergunta por
  `mostrarConfirmacao`; `pop` depois de `await` só pelo `fecharSeAtual`.
- Busca e filtro de lista ficam na VM, com debounce de 250 ms.
- Bottom sheet montado por função: o controller pertence ao widget (um
  `StatefulWidget`) e o resultado sai no `Navigator.pop(ctx, valor)`; nunca
  `dispose()` logo depois do `await showModalBottomSheet`.
- Texto de tela na língua do usuário; jargão interno (nome de tabela, id cru)
  nunca aparece. Rótulo de enum mora no enum.

## 10. Travas de arquitetura (testes que leem o fonte)

`test/arquitetura_test.dart` varre os `.dart` de `lib/` com regex e falha
quando uma regra é quebrada. Exceção só pela linha exata, comentada com o
motivo, numa lista que só encolhe (catraca). Modelo:

```dart
Iterable<File> _dart(final String pasta) => Directory(pasta)
    .listSync(recursive: true)
    .whereType<File>()
    .where((final f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'));

test('nenhuma View faz try', () {
  final infratores = _dart('lib/ui')
      .where((final f) => !f.path.endsWith('_view_model.dart'))
      .where((final f) => RegExp(r'\btry\s*\{').hasMatch(f.readAsStringSync()))
      .map((final f) => f.path)
      .toList();
  expect(infratores, isEmpty, reason: 'o erro chega tipado da ViewModel');
});
```

Regras a travar desde o primeiro dia:
1. As camadas não se cruzam (os imports proibidos da §3).
2. Só `data/local` roda SQL cru (`customStatement`/`customSelect`).
3. `data/platform` não importa `local/` nem `services/`.
4. A View não lê service ou DAO do `getIt`, e não faz `try`.
5. Toda ViewModel é `with DescarteSeguro`; todo `Command` nasce pelo `ligar`.
6. Nenhuma VM expõe `Future<String?>` público (ação fora do Command).
7. `Pendencia(` só em ViewModel, service ou domínio, nunca em View.
8. Nenhum `print`; nenhuma cor nem `fontSize` hard-coded em `ui/features`.
9. A feature importa a UI só pelo barrel `componentes.dart`.
10. Todo arquivo de `lib/` é alcançável a partir do `main.dart` (sem código morto).

## 11. Testes e entrega

- VM e service testados com o banco em memória (`AppDatabase(NativeDatabase.memory())`).
- Relógio e gerador de id injetados no construtor (`agora`, `gerarUuid`): o
  teste é determinístico.
- `SharedPreferences.setMockInitialValues` para a platform.
- Regra pura do domínio: teste unitário, sem banco.
- Entrega só com `flutter analyze` e `flutter test` **limpos**, sem warning.
- O visual quem valida sou eu, no emulador: entregue o código + analyze/testes
  e peça a conferência; não tente "ver" a tela.

## 12. Convenções

- Português em identificadores, comentários e textos; o que veio do time do
  Flutter mantém o nome em inglês (`Command`, `Result`, `execute`, `running`).
- Arquivos em snake_case; `ui/features/<modulo>/xxx_view.dart` + `xxx_view_model.dart`.
- Comentário explica o porquê, não o quê.
- `docs/system-design.md` é a fonte única dos padrões. Decisão nova de padrão
  vira uma linha no log de decisões (ADR) no fim dele (só se acrescenta; para
  reverter, uma linha nova citando a antiga), e o corpo do doc é atualizado
  junto.

## 13. Como vamos trabalhar

1. Se eu ainda não disse o domínio (o que o app faz, entidades, telas),
   pergunte antes de escrever código.
2. Primeira entrega = **só a base**: `pubspec.yaml`, `analysis_options.yaml`,
   as pastas, os arquivos da §5, um `AppDatabase` com a estratégia de
   migração, a DI por camada, o router, o log, o tema claro/escuro, os
   componentes mínimos, o teste de arquitetura da §10 e o
   `docs/system-design.md` com a arquitetura e o log de decisões.
3. Depois, uma feature por vez, no molde da §6: tabela → DAO → service → VM →
   View → DI → rota → testes.
4. Quando algo não couber nesta base, proponha a mudança (o porquê e o
   impacto) e espere eu decidir antes de implementar.
