import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:flutter/foundation.dart';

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
