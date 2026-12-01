import 'dart:convert';
import 'dart:io';

const double limiarPadrao = 95;
const double limiarDeAgentePadrao = 85;
const int margemDepoisDoResetS = 90;
const int esperaMaximaPadraoS = 604890;

typedef Espera = ({int segundos, String motivo});
typedef Pausa = ({int ate, String motivo});

Future<void> main(List<String> args) async {
  final modo = args.isEmpty ? 'status' : args.first;
  final pasta = pastaDoVigia();
  var codigo = 0;
  switch (modo) {
    case 'statusline':
      await modoStatusline(pasta);
    case 'pre':
      codigo = await modoPre(pasta);
    case 'status':
      modoStatus(pasta);
    case 'teste':
      codigo = modoTeste();
    default:
      stderr.writeln('vigia: modo desconhecido "$modo" (statusline, pre, status, teste)');
      codigo = 64;
  }
  await stdout.flush();
  await stderr.flush();
  exit(codigo);
}

class Janela {
  const Janela(this.percentual, this.resetaEm);

  final double percentual;
  final int resetaEm;

  static Janela? ler(Object? dados) {
    if (dados is! Map) return null;
    final percentual = dados['used_percentage'] ?? dados['percentual'];
    final resetaEm = _epoch(dados['resets_at'] ?? dados['reseta_em']);
    if (percentual is! num || resetaEm == null) return null;
    return Janela(percentual.toDouble(), resetaEm);
  }

  Map<String, Object> paraJson() => {'percentual': percentual, 'reseta_em': resetaEm};
}

int? _epoch(Object? valor) {
  int? segundos;
  if (valor is num) {
    segundos = valor.toInt();
  } else if (valor is String) {
    segundos = int.tryParse(valor) ?? _isoParaEpoch(valor);
  }
  // Valor em milissegundos por engano travaria por décadas.
  if (segundos != null && segundos > 100000000000) segundos = segundos ~/ 1000;
  return segundos;
}

int? _isoParaEpoch(String texto) {
  final data = DateTime.tryParse(texto);
  return data == null ? null : data.millisecondsSinceEpoch ~/ 1000;
}

class Uso {
  const Uso({required this.atualizadoEm, this.cincoHoras, this.semanal});

  final int atualizadoEm;
  final Janela? cincoHoras;
  final Janela? semanal;

  static Uso? ler(Object? dados) {
    if (dados is! Map) return null;
    final atualizadoEm = dados['atualizado_em'];
    return Uso(
      atualizadoEm: atualizadoEm is num ? atualizadoEm.toInt() : 0,
      cincoHoras: Janela.ler(dados['cinco_horas']),
      semanal: Janela.ler(dados['semanal']),
    );
  }

  Map<String, Object?> paraJson() => {
        'atualizado_em': atualizadoEm,
        'cinco_horas': cincoHoras?.paraJson(),
        'semanal': semanal?.paraJson(),
      };

  bool mesmasLeituras(Uso outro) =>
      _mesmaJanela(cincoHoras, outro.cincoHoras) && _mesmaJanela(semanal, outro.semanal);
}

// O uso pode não atualizar durante a sub-sessão; por isso ela só abre com folga na janela de 5 h.
bool abreSubagente(String entrada) {
  try {
    final dados = jsonDecode(entrada);
    return dados is Map && (dados['tool_name'] == 'Agent' || dados['tool_name'] == 'Task');
  } catch (_) {
    return false;
  }
}

bool _mesmaJanela(Janela? a, Janela? b) =>
    a?.percentual == b?.percentual && a?.resetaEm == b?.resetaEm;

Espera? decidirEspera(Uso? uso, int agora, double limiar, {double? limiarSemanal}) {
  if (uso == null) return null;
  Espera? maior;
  final janelas = [
    ('5 h', uso.cincoHoras, limiar),
    ('semanal', uso.semanal, limiarSemanal ?? limiar),
  ];
  for (final (nome, janela, limite) in janelas) {
    if (janela == null || janela.percentual < limite) continue;
    final liberaEm = janela.resetaEm + margemDepoisDoResetS;
    if (agora >= liberaEm) continue;
    final segundos = liberaEm - agora;
    if (maior == null || segundos > maior.segundos) {
      maior = (
        segundos: segundos,
        motivo: 'limite $nome em ${janela.percentual.toStringAsFixed(1)}%, '
            'reset ${dataHora(janela.resetaEm)}',
      );
    }
  }
  return maior;
}

Future<void> modoStatusline(Directory pasta) async {
  final entrada = await lerEntrada();
  Object? dados;
  try {
    dados = jsonDecode(entrada);
  } catch (_) {
    dados = null;
  }
  final agora = agoraEmSegundos();
  Janela? cincoHoras;
  Janela? semanal;
  Object? contexto;
  if (dados is Map) {
    final limites = dados['rate_limits'];
    if (limites is Map) {
      cincoHoras = Janela.ler(limites['five_hour']);
      semanal = Janela.ler(limites['seven_day']);
    }
    final janelaDeContexto = dados['context_window'];
    if (janelaDeContexto is Map) contexto = janelaDeContexto['used_percentage'];
  }
  var uso = lerUso(pasta);
  if (cincoHoras != null || semanal != null) {
    final novo = Uso(
      atualizadoEm: agora,
      cincoHoras: cincoHoras ?? uso?.cincoHoras,
      semanal: semanal ?? uso?.semanal,
    );
    if (uso == null || !uso.mesmasLeituras(novo)) registrar(pasta, 'leitura ${resumo(novo)}');
    gravarUso(pasta, novo);
    uso = novo;
  }
  stdout.write(linhaDeStatus(uso, lerPausa(pasta, agora), contexto, agora));
}

Future<int> modoPre(Directory pasta) async {
  final abreFilha = abreSubagente(await lerEntrada());
  final agora = agoraEmSegundos();
  final espera = decidirEspera(
    lerUso(pasta),
    agora,
    abreFilha ? limiarDeAgente() : limiar(),
    limiarSemanal: limiar(),
  );
  if (espera == null) return 0;
  final maximo = esperaMaxima();
  final dormir = espera.segundos < maximo ? espera.segundos : maximo;
  registrar(pasta, 'pausa de ${dormir}s: ${espera.motivo}');
  gravarPausa(pasta, agora + dormir, espera.motivo);
  await Future<void>.delayed(Duration(seconds: dormir));
  apagarPausa(pasta);
  if (dormir == espera.segundos) {
    registrar(pasta, 'retomada');
    return 0;
  }
  stderr.writeln('vigia: ${espera.motivo}. A espera continua: repita a mesma chamada.');
  return 2;
}

void modoStatus(Directory pasta) {
  final agora = agoraEmSegundos();
  final uso = lerUso(pasta);
  stdout.writeln('pasta: ${pasta.path}');
  stdout.writeln(uso == null
      ? 'uso: sem dados (a barra de status ainda nao gravou)'
      : 'uso: ${resumo(uso)} (lido em ${dataHora(uso.atualizadoEm)})');
  final pausa = lerPausa(pasta, agora);
  stdout.writeln(pausa == null ? 'pausa: nao' : 'pausa: ate ${dataHora(pausa.ate)} - ${pausa.motivo}');
  final espera = decidirEspera(uso, agora, limiar());
  stdout.writeln(espera == null
      ? 'gate: livre (limiar ${limiar()}%; sub-sessao ${limiarDeAgente()}% na janela de 5 h)'
      : 'gate: seguraria ${espera.segundos}s - ${espera.motivo}');
  final log = arquivo(pasta, 'historico.log');
  if (log.existsSync()) {
    final linhas = log.readAsLinesSync();
    stdout.writeln('historico (ultimas 5):');
    for (final linha in linhas.skip(linhas.length > 5 ? linhas.length - 5 : 0)) {
      stdout.writeln('  $linha');
    }
  }
}

int modoTeste() {
  var total = 0;
  var falhas = 0;
  void confere(String nome, bool ok) {
    total++;
    if (!ok) {
      falhas++;
      stdout.writeln('FALHA: $nome');
    }
  }

  const reset = 1738425600;
  final exemplo = jsonDecode(
    '{"rate_limits":{"five_hour":{"used_percentage":23.5,"resets_at":1738425600},'
    '"seven_day":{"used_percentage":41.2,"resets_at":1738857600}}}',
  );
  final limites = (exemplo as Map)['rate_limits'] as Map;
  final cincoHoras = Janela.ler(limites['five_hour']);
  final semanal = Janela.ler(limites['seven_day']);
  confere('le five_hour', cincoHoras != null && cincoHoras.percentual == 23.5 && cincoHoras.resetaEm == reset);
  confere('le seven_day', semanal != null && semanal.percentual == 41.2);
  confere(
    'abaixo do limiar libera',
    decidirEspera(Uso(atualizadoEm: 0, cincoHoras: cincoHoras, semanal: semanal), reset - 600, 95) == null,
  );

  const alto = Janela(96, reset);
  final espera = decidirEspera(const Uso(atualizadoEm: 0, cincoHoras: alto), reset - 600, 95);
  confere('acima do limiar segura ate o reset + margem', espera?.segundos == 600 + margemDepoisDoResetS);
  confere(
    'depois do reset libera',
    decidirEspera(const Uso(atualizadoEm: 0, cincoHoras: alto), reset + margemDepoisDoResetS, 95) == null,
  );
  confere(
    'exatamente no limiar segura',
    decidirEspera(const Uso(atualizadoEm: 0, semanal: Janela(95, reset)), reset - 10, 95) != null,
  );

  const semanalAlto = Janela(97, reset + 86400);
  final as2 = decidirEspera(const Uso(atualizadoEm: 0, cincoHoras: alto, semanal: semanalAlto), reset - 600, 95);
  confere(
    'as duas altas: vale a espera maior',
    as2 != null && as2.segundos == 86400 + 600 + margemDepoisDoResetS && as2.motivo.contains('semanal'),
  );

  confere('epoch em milissegundos vira segundos', Janela.ler({'used_percentage': 1, 'resets_at': reset * 1000})?.resetaEm == reset);
  confere('epoch em ISO', Janela.ler({'used_percentage': 1, 'resets_at': '2025-02-01T16:00:00Z'})?.resetaEm == reset);

  const ida = Uso(atualizadoEm: 5, cincoHoras: alto, semanal: semanalAlto);
  final volta = Uso.ler(jsonDecode(jsonEncode(ida.paraJson())));
  confere('uso vai e volta em JSON', volta != null && volta.mesmasLeituras(ida) && volta.atualizadoEm == 5);

  final temporaria = Directory.systemTemp.createTempSync('vigia_teste');
  try {
    gravarUso(temporaria, ida);
    final lido = lerUso(temporaria);
    confere('grava e le uso.json', lido != null && lido.mesmasLeituras(ida));
    gravarPausa(temporaria, 2000, 'x');
    confere('pausa futura aparece', lerPausa(temporaria, 1000)?.ate == 2000);
    confere('pausa vencida some', lerPausa(temporaria, 3000) == null);
    registrar(temporaria, 'linha de teste');
    confere('historico grava', arquivo(temporaria, 'historico.log').readAsStringSync().contains('linha de teste'));
  } finally {
    temporaria.deleteSync(recursive: true);
  }

  confere('abrir sub-sessao e detectado', abreSubagente('{"tool_name":"Agent","tool_input":{}}'));
  confere('outra ferramenta nao e sub-sessao', !abreSubagente('{"tool_name":"Bash"}') && !abreSubagente(''));
  const noventa = Uso(atualizadoEm: 0, cincoHoras: Janela(90, reset));
  confere('90% segura sub-sessao (85)', decidirEspera(noventa, reset - 600, 85) != null);
  confere('90% libera ferramenta comum (95)', decidirEspera(noventa, reset - 600, 95) == null);
  const semanal90 = Uso(atualizadoEm: 0, semanal: Janela(90, reset));
  confere('semanal 90% libera sub-sessao (85 so na 5 h)', decidirEspera(semanal90, reset - 600, 85, limiarSemanal: 95) == null);
  const semanal96 = Uso(atualizadoEm: 0, semanal: Janela(96, reset));
  confere('semanal 96% segura sub-sessao', decidirEspera(semanal96, reset - 600, 85, limiarSemanal: 95) != null);
  final pastaJson = Directory.systemTemp.createTempSync('vigia_json');
  try {
    gravarJson(pastaJson, 'a.json', {'x': 1});
    gravarJson(pastaJson, 'a.json', {'x': 2});
    confere('gravacao atomica sobrescreve', arquivo(pastaJson, 'a.json').readAsStringSync() == '{"x":2}');
    confere('sem sobra de .tmp', !arquivo(pastaJson, 'a.json.tmp').existsSync());
  } finally {
    pastaJson.deleteSync(recursive: true);
  }

  confere('status sem dados', linhaDeStatus(null, null, null, reset).contains('sem dados'));
  confere('status com dados', linhaDeStatus(ida, null, 40, reset - 600).contains('5h 96%'));

  stdout.writeln(falhas == 0 ? 'vigia teste: OK ($total/$total)' : 'vigia teste: $falhas falha(s) de $total');
  return falhas == 0 ? 0 : 1;
}

String linhaDeStatus(Uso? uso, Pausa? pausa, Object? contexto, int agora) {
  final partes = <String>[];
  if (pausa != null) partes.add('PAUSADO ate ${dataHora(pausa.ate)}');
  if (uso == null) {
    partes.add('vigia: sem dados de limite');
  } else {
    partes
      ..add(textoDaJanela('5h', uso.cincoHoras, agora))
      ..add(textoDaJanela('semana', uso.semanal, agora));
  }
  if (contexto is num) partes.add('ctx ${contexto.round()}%');
  return partes.join(' | ');
}

String textoDaJanela(String nome, Janela? janela, int agora) {
  if (janela == null || agora >= janela.resetaEm) return '$nome --';
  return '$nome ${janela.percentual.round()}% (reset ${dataHora(janela.resetaEm)})';
}

String resumo(Uso uso) {
  String janela(String nome, Janela? j) =>
      j == null ? '$nome --' : '$nome ${j.percentual.toStringAsFixed(1)}% (reset ${dataHora(j.resetaEm)})';
  return '${janela('5h', uso.cincoHoras)} | ${janela('semana', uso.semanal)}';
}

Future<String> lerEntrada() async {
  try {
    return await stdin.transform(utf8.decoder).join().timeout(const Duration(seconds: 5));
  } catch (_) {
    return '';
  }
}

Directory pastaDoVigia() {
  final executavel = Platform.resolvedExecutable;
  final nome = executavel.split(RegExp(r'[\\/]')).last.toLowerCase();
  if (nome.startsWith('vigia')) return File(executavel).parent;
  return File.fromUri(Platform.script).parent;
}

File arquivo(Directory pasta, String nome) => File('${pasta.path}${Platform.pathSeparator}$nome');

Uso? lerUso(Directory pasta) {
  try {
    final f = arquivo(pasta, 'uso.json');
    if (!f.existsSync()) return null;
    return Uso.ler(jsonDecode(f.readAsStringSync()));
  } catch (_) {
    return null;
  }
}

void gravarUso(Directory pasta, Uso uso) => gravarJson(pasta, 'uso.json', uso.paraJson());

void gravarPausa(Directory pasta, int ate, String motivo) =>
    gravarJson(pasta, 'pausa.json', {'ate': ate, 'motivo': motivo});

// Grava e renomeia para o hook nunca ler o arquivo pela metade.
void gravarJson(Directory pasta, String nome, Object dados) {
  final destino = arquivo(pasta, nome);
  final temporario = arquivo(pasta, '$nome.tmp');
  try {
    temporario.writeAsStringSync(jsonEncode(dados), flush: true);
    temporario.renameSync(destino.path);
  } catch (_) {
    try {
      destino.writeAsStringSync(jsonEncode(dados), flush: true);
    } catch (_) {}
  }
}

Pausa? lerPausa(Directory pasta, int agora) {
  try {
    final f = arquivo(pasta, 'pausa.json');
    if (!f.existsSync()) return null;
    final dados = jsonDecode(f.readAsStringSync());
    if (dados is! Map) return null;
    final ate = dados['ate'];
    final motivo = dados['motivo'];
    if (ate is! num || ate.toInt() <= agora) return null;
    return (ate: ate.toInt(), motivo: motivo is String ? motivo : '');
  } catch (_) {
    return null;
  }
}

void apagarPausa(Directory pasta) {
  try {
    final f = arquivo(pasta, 'pausa.json');
    if (f.existsSync()) f.deleteSync();
  } catch (_) {}
}

// Falha de log nunca pode travar o trabalho; por isso os catch vazios.
void registrar(Directory pasta, String texto) {
  try {
    final f = arquivo(pasta, 'historico.log');
    f.writeAsStringSync('${carimbo(DateTime.now())} $texto\n', mode: FileMode.append, flush: true);
    if (f.lengthSync() > 200000) {
      final linhas = f.readAsLinesSync();
      final manter = linhas.length > 1000 ? linhas.sublist(linhas.length - 1000) : linhas;
      f.writeAsStringSync('${manter.join('\n')}\n', flush: true);
    }
  } catch (_) {}
}

double limiar() => double.tryParse(Platform.environment['VIGIA_LIMIAR'] ?? '') ?? limiarPadrao;

double limiarDeAgente() =>
    double.tryParse(Platform.environment['VIGIA_LIMIAR_AGENTE'] ?? '') ?? limiarDeAgentePadrao;

int esperaMaxima() => int.tryParse(Platform.environment['VIGIA_ESPERA_MAXIMA'] ?? '') ?? esperaMaximaPadraoS;

int agoraEmSegundos() => DateTime.now().millisecondsSinceEpoch ~/ 1000;

String _dois(int n) => n.toString().padLeft(2, '0');

String dataHora(int epoch) {
  final d = DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
  return '${_dois(d.day)}/${_dois(d.month)} ${_dois(d.hour)}:${_dois(d.minute)}';
}

String carimbo(DateTime d) =>
    '${d.year}-${_dois(d.month)}-${_dois(d.day)} ${_dois(d.hour)}:${_dois(d.minute)}:${_dois(d.second)}';
