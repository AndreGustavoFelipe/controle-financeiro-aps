import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

class _Fonte extends ChangeNotifier {
  bool descartada = false;

  void avisar() => notifyListeners();

  @override
  void dispose() {
    descartada = true;
    super.dispose();
  }
}

class _Vm extends ChangeNotifier with DescarteSeguro {
  _Vm(final _Fonte fonte) {
    ligar(fonte);
  }

  void avisar() => notifyListeners();
}

void main() {
  test('notifyListeners depois do dispose não lança', () {
    final vm = _Vm(_Fonte())..dispose();

    expect(vm.descartado, isTrue);
    expect(vm.avisar, returnsNormally);
  });

  test('o aviso da fonte ligada chega a quem ouve a VM', () {
    final fonte = _Fonte();
    final vm = _Vm(fonte);
    var avisos = 0;
    vm.addListener(() => avisos++);

    fonte.avisar();

    expect(avisos, 1);
    vm.dispose();
  });

  test('o dispose da VM descarta a fonte ligada', () {
    final fonte = _Fonte();

    _Vm(fonte).dispose();

    expect(fonte.descartada, isTrue);
  });
}
