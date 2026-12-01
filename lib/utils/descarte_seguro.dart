import 'package:flutter/foundation.dart';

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
