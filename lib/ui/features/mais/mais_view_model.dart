import 'package:controle_financeiro/data/services/conta_service.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';

class MaisViewModel extends ChangeNotifier with DescarteSeguro {
  MaisViewModel({required final ContaService servico}) : _servico = servico {
    sair = ligar(Command0<void>(_sair));
  }

  final ContaService _servico;

  late final Command0<void> sair;

  Future<Result<void>> _sair() async {
    try {
      await _servico.sair();
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(null);
  }
}
