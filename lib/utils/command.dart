import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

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
