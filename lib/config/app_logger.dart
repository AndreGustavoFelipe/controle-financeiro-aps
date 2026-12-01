import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'package:path_provider/path_provider.dart';

abstract final class AppLogger {
  static final Logger _log = Logger('AppLogger');

  static Future<void> configurar() async {
    Logger.root.level = kReleaseMode ? Level.INFO : Level.ALL;
    _ArquivoDoDia? arquivo;
    Logger.root.onRecord.listen((final registro) {
      final texto = _formatar(registro);
      if (kDebugMode) debugPrint(texto);
      arquivo?.gravar(registro.time, texto);
    });
    try {
      final base = await getApplicationSupportDirectory();
      final pasta = Directory('${base.path}${Platform.pathSeparator}logs');
      await pasta.create(recursive: true);
      arquivo = _ArquivoDoDia(pasta);
    } on Exception catch (e, st) {
      _log.warning('sem pasta para o log; fica só no console', e, st);
    }
  }

  static String _formatar(final LogRecord registro) => [
    '${registro.time.toIso8601String()} ${registro.level.name} '
        '${registro.loggerName}: ${registro.message}',
    if (registro.error != null) '${registro.error}',
    if (registro.stackTrace != null) '${registro.stackTrace}',
  ].join('\n');
}

class _ArquivoDoDia {
  _ArquivoDoDia(this._pasta);

  static const _diasGuardados = 7;

  final Directory _pasta;
  String? _dia;

  void gravar(final DateTime quando, final String texto) {
    final dia = _nomeDoDia(quando);
    try {
      if (dia != _dia) {
        _dia = dia;
        _podar(quando);
      }
      File(
        '${_pasta.path}${Platform.pathSeparator}$dia.log',
      ).writeAsStringSync('$texto\n', mode: FileMode.append);
    } on FileSystemException catch (e) {
      // Logar a falha do próprio log entraria em laço; o console basta.
      debugPrint('falha ao gravar o log: $e');
    }
  }

  void _podar(final DateTime hoje) {
    final limite = DateTime(
      hoje.year,
      hoje.month,
      hoje.day - (_diasGuardados - 1),
    );
    for (final arquivo in _pasta.listSync().whereType<File>()) {
      final nome = arquivo.uri.pathSegments.last;
      final dia = DateTime.tryParse(nome.replaceFirst('.log', ''));
      if (dia != null && dia.isBefore(limite)) arquivo.deleteSync();
    }
  }

  static String _nomeDoDia(final DateTime quando) =>
      quando.toIso8601String().substring(0, 10);
}
