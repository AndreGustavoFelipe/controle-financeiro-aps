import 'package:controle_financeiro/utils/mensagem_erro.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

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
