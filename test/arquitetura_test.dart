import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _pacote = 'package:controle_financeiro/';

final _importProibidoNaViewModel = RegExp(
  r"^import 'package:(material_ui/|cupertino_ui/|flutter/(material|cupertino)\.dart|controle_financeiro/ui/(core|helper)/)",
);
final _importProibidoNoData = RegExp(
  r"^import 'package:(material_ui/|cupertino_ui/|flutter/(material|cupertino)\.dart|controle_financeiro/(ui/|config/dependencies))",
);
final _importProibidoNoDominio = RegExp(
  r"^import 'package:(material_ui/|cupertino_ui/|flutter/(?!services\.dart')|controle_financeiro/(ui/|data/services/))",
);
final _importProibidoNoUtils = RegExp(
  r"^import 'package:controle_financeiro/data/",
);
final _importProibidoNoPlatform = RegExp(
  r"^import 'package:controle_financeiro/data/(local|services)/",
);
final _importDeUiForaDoBarrel = RegExp(
  r"^import 'package:controle_financeiro/ui/(helper/|core/(?!componentes\.dart'))",
);
final _importDeFeature = RegExp(
  r"^import 'package:controle_financeiro/ui/features/(\w+)/",
);
final _sqlCru = RegExp(r'\bcustom(Statement|Select|Update|Insert)\s*\(');
final _leituraProibidaNaView = RegExp(
  r'\bgetIt(\.get)?\s*(<\s*(?!\w+ViewModel\s*>)|\()|\bGetIt\.(instance|I)\b',
);
final _try = RegExp(r'\btry\s*\{');
final _futureDeTextoPublico = RegExp(
  r'\bFuture\s*<\s*String\s*\?\s*>\s+(get\s+)?[a-zA-Z]',
);
final _pendenciaConstruida = RegExp(r'\bPendencia\s*\(');
final _print = RegExp(r'\bprint\s*\(');
final _corOuFonteFixa = RegExp(
  r'\bColor(\.\w+)?\s*\(|\b(Colors|CupertinoColors)\.|\bfont(Size|Weight)\s*:',
);
final _classe = RegExp(r'\bclass\s+(\w+)([^{]*)\{');
final _command = RegExp(r'\bCommand[01]\b');
final _ligarAberto = RegExp(r'\bligar\s*(<[^()]*>)?\s*\($');
final _diretiva = RegExp(
  r"^\s*(?:import|export|part)\s+'([^']+)'",
  multiLine: true,
);

String _caminho(final File arquivo) => arquivo.path.replaceAll(r'\', '/');

Iterable<File> _dart(final String pasta) {
  final diretorio = Directory(pasta);
  if (!diretorio.existsSync()) return const [];
  return diretorio
      .listSync(recursive: true)
      .whereType<File>()
      .where(
        (final f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'),
      );
}

bool _ehViewModel(final File f) => _caminho(f).endsWith('_view_model.dart');

Iterable<File> get _views =>
    _dart('lib/ui').where((final f) => !_ehViewModel(f));

Iterable<File> get _viewModels => _dart('lib/ui').where(_ehViewModel);

Set<String> _linhas(final Iterable<File> arquivos, final RegExp padrao) => {
  for (final arquivo in arquivos)
    for (final linha in arquivo.readAsLinesSync())
      if (!linha.trimLeft().startsWith('//') && padrao.hasMatch(linha))
        '${_caminho(arquivo)}: ${linha.trim()}',
};

/// A catraca: infração fora da lista falha, e exceção que deixou de acontecer
/// também falha, para a lista só encolher.
void _conferir(
  final Set<String> infracoes,
  final String motivo, {
  final Set<String> excecoes = const {},
}) {
  expect(infracoes.difference(excecoes), isEmpty, reason: motivo);
  expect(
    excecoes.difference(infracoes),
    isEmpty,
    reason: 'a exceção não acontece mais: tire da lista',
  );
}

List<String> _commandsForaDoLigar(final String texto) {
  final soltos = <String>[];
  for (final achado in _command.allMatches(texto)) {
    var i = _pularEspacos(texto, achado.end);
    if (i < texto.length && texto[i] == '<') {
      i = _pularEspacos(texto, _depoisDosGenericos(texto, i));
    }
    if (i >= texto.length || texto[i] != '(') continue;
    final linha = _linhaEm(texto, achado.start);
    if (linha.startsWith('//')) continue;
    final antes = texto.substring(0, achado.start).trimRight();
    if (!_ligarAberto.hasMatch(antes)) soltos.add(linha);
  }
  return soltos;
}

int _pularEspacos(final String texto, final int inicio) {
  var i = inicio;
  while (i < texto.length && texto[i].trim().isEmpty) {
    i++;
  }
  return i;
}

int _depoisDosGenericos(final String texto, final int abre) {
  var profundidade = 0;
  for (var i = abre; i < texto.length; i++) {
    if (texto[i] == '<') profundidade++;
    if (texto[i] == '>' && --profundidade == 0) return i + 1;
  }
  return texto.length;
}

String _linhaEm(final String texto, final int posicao) {
  final inicio = texto.lastIndexOf('\n', posicao) + 1;
  final fim = texto.indexOf('\n', posicao);
  return texto.substring(inicio, fim < 0 ? texto.length : fim).trim();
}

Set<String> _alcancaveisDe(final String inicio) {
  final visitados = <String>{};
  final pendentes = [inicio];
  while (pendentes.isNotEmpty) {
    final atual = pendentes.removeLast();
    if (!visitados.add(atual)) continue;
    final arquivo = File(atual);
    if (!arquivo.existsSync()) continue;
    for (final achado in _diretiva.allMatches(arquivo.readAsStringSync())) {
      final uri = achado.group(1)!;
      if (uri.startsWith(_pacote)) {
        pendentes.add('lib/${uri.substring(_pacote.length)}');
      } else if (!uri.contains(':')) {
        pendentes.add(Uri.parse(atual).resolve(uri).path);
      }
    }
  }
  return visitados;
}

void main() {
  test('1. as camadas não se cruzam', () {
    _conferir({
      ..._linhas(_viewModels, _importProibidoNaViewModel),
      ..._linhas(_dart('lib/data'), _importProibidoNoData),
      ..._linhas(_dart('lib/domain'), _importProibidoNoDominio),
      ..._linhas(_dart('lib/utils'), _importProibidoNoUtils),
    }, 'import proibido pela tabela de camadas');
  });

  test('2. só data/local roda SQL cru', () {
    final foraDoLocal = _dart(
      'lib',
    ).where((final f) => !_caminho(f).startsWith('lib/data/local/'));
    _conferir(_linhas(foraDoLocal, _sqlCru), 'SQL cru é coisa do DAO');
  });

  test('3. data/platform não importa local nem services', () {
    _conferir(
      _linhas(_dart('lib/data/platform'), _importProibidoNoPlatform),
      'a platform só adapta o plugin',
    );
  });

  test('4. a View não lê service nem DAO do getIt e não faz try', () {
    _conferir(
      _linhas(_views, _leituraProibidaNaView),
      'a View só pede a ViewModel ao getIt',
    );
    _conferir(_linhas(_views, _try), 'o erro chega tipado da ViewModel');
  });

  test(
    '5. toda ViewModel usa DescarteSeguro e todo Command nasce no ligar',
    () {
      final semDescarte = {
        for (final arquivo in _viewModels)
          for (final classe in _classe.allMatches(arquivo.readAsStringSync()))
            if ((classe.group(1)!.endsWith('ViewModel') ||
                    classe.group(2)!.contains('ChangeNotifier')) &&
                !classe.group(2)!.contains('DescarteSeguro'))
              '${_caminho(arquivo)}: class ${classe.group(1)}',
      };
      _conferir(semDescarte, 'a VM precisa sobreviver ao await pós-dispose');

      final foraDoLigar = {
        for (final arquivo in _dart('lib'))
          if (_caminho(arquivo) != 'lib/utils/command.dart')
            for (final linha in _commandsForaDoLigar(
              arquivo.readAsStringSync(),
            ))
              '${_caminho(arquivo)}: $linha',
      };
      _conferir(foraDoLigar, 'sem o ligar, o running não chega à tela');
    },
  );

  test('6. nenhuma ViewModel expõe Future<String?>', () {
    _conferir(
      _linhas(_viewModels, _futureDeTextoPublico),
      'ação que grava vai pelo Command',
    );
  });

  test('7. Pendencia só nasce em ViewModel, service ou domínio', () {
    final permitidos = _dart('lib')
        .where((final f) {
          final caminho = _caminho(f);
          return _ehViewModel(f) ||
              caminho.startsWith('lib/data/services/') ||
              caminho.startsWith('lib/domain/');
        })
        .map(_caminho)
        .toSet();
    final demais = _dart(
      'lib',
    ).where((final f) => !permitidos.contains(_caminho(f)));
    _conferir(
      _linhas(demais, _pendenciaConstruida),
      'a validação é estado da ViewModel',
    );
  });

  test('8. nenhum print e nenhuma cor ou fonte fixa nas features', () {
    _conferir(_linhas(_dart('lib'), _print), 'log só pelo logging');
    _conferir(
      _linhas(_dart('lib/ui/features'), _corOuFonteFixa),
      'cor e texto só do tema',
    );
  });

  test('9. a feature importa a UI só pelo componentes.dart', () {
    _conferir(
      _linhas(_dart('lib/ui/features'), _importDeUiForaDoBarrel),
      'componente compartilhado só pelo barrel',
    );
  });

  test('11. uma feature não importa outra', () {
    _conferir({
      for (final arquivo in _dart('lib/ui/features'))
        for (final linha in arquivo.readAsLinesSync())
          if (_importDeFeature.firstMatch(linha) case final achado?
              when achado.group(1) != _caminho(arquivo).split('/')[3])
            '${_caminho(arquivo)}: ${linha.trim()}',
    }, 'o que duas features usam mora no domínio ou em utils');
  });

  test('10. todo arquivo de lib é alcançável a partir do main.dart', () {
    final alcancaveis = _alcancaveisDe('lib/main.dart');
    _conferir({
      for (final arquivo in _dart('lib'))
        if (!alcancaveis.contains(_caminho(arquivo))) _caminho(arquivo),
    }, 'código morto');
  });

  test('as travas reconhecem o que devem barrar', () {
    void confere(final RegExp padrao, final String barra, final String deixa) {
      expect(padrao.hasMatch(barra), isTrue, reason: barra);
      expect(padrao.hasMatch(deixa), isFalse, reason: deixa);
    }

    confere(
      _importProibidoNaViewModel,
      "import 'package:material_ui/material_ui.dart';",
      "import 'package:flutter/widgets.dart';",
    );
    confere(
      _importProibidoNoData,
      "import 'package:controle_financeiro/config/dependencies.dart';",
      "import 'package:controle_financeiro/config/environment.dart';",
    );
    confere(
      _importProibidoNoDominio,
      "import 'package:flutter/foundation.dart';",
      "import 'package:flutter/services.dart';",
    );
    confere(
      _importProibidoNoUtils,
      "import 'package:controle_financeiro/data/local/app_database.dart';",
      "import 'package:controle_financeiro/utils/result.dart';",
    );
    confere(
      _importProibidoNoPlatform,
      "import 'package:controle_financeiro/data/services/conta_service.dart';",
      "import 'package:shared_preferences/shared_preferences.dart';",
    );
    confere(
      _importDeUiForaDoBarrel,
      "import 'package:controle_financeiro/ui/core/tela_base.dart';",
      "import 'package:controle_financeiro/ui/core/componentes.dart';",
    );
    confere(
      _importDeFeature,
      "import 'package:controle_financeiro/ui/features/metas/meta_view.dart';",
      "import 'package:controle_financeiro/ui/core/componentes.dart';",
    );
    confere(
      _sqlCru,
      "await customSelect('x').get();",
      'await select(t).get();',
    );
    confere(
      _leituraProibidaNaView,
      'final s = getIt<ContaService>();',
      'create: (_) => getIt<ContaViewModel>()..ler(),',
    );
    confere(_try, 'try {', 'final tentativa = 1;');
    confere(
      _futureDeTextoPublico,
      'Future<String?> salvar() async {',
      'Future<String?> _salvar() async {',
    );
    confere(
      _pendenciaConstruida,
      'const Pendencia(campo: C.a, mensagem: m)',
      'final Pendencia? pendencia;',
    );
    confere(_print, "print('x');", "debugPrint('x');");
    confere(
      _corOuFonteFixa,
      'color: Color(0xFF000000),',
      'final ColorScheme e;',
    );
    confere(_corOuFonteFixa, 'Colors.red', 'final Color? cor;');
    confere(_corOuFonteFixa, 'fontSize: 12,', 'style: textos.bodySmall,');

    expect(
      _commandsForaDoLigar('salvar = ligar(\n  Command0<bool>(_salvar),\n);'),
      isEmpty,
    );
    expect(_commandsForaDoLigar('late final Command0<bool> salvar;'), isEmpty);
    expect(
      _commandsForaDoLigar('final c = Command1<void, ({int a})>(_f);'),
      hasLength(1),
    );
  });
}
