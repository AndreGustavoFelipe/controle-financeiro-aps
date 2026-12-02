import 'package:controle_financeiro/data/services/conta_service.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';

class MaisViewModel extends ChangeNotifier with DescarteSeguro, LeituraComErro {
  MaisViewModel({
    required final ContaService servico,
    required final RecorrenciaService recorrencias,
  }) : _servico = servico,
       _recorrencias = recorrencias {
    sair = ligar(Command0<void>(_sair));
  }

  final ContaService _servico;
  final RecorrenciaService _recorrencias;

  late final Command0<void> sair;

  int? _pendencias;
  int? get pendencias => _pendencias;

  Future<void> ler() => rodarLeitura(() async {
    final pendentes = await _recorrencias.pendentes();
    if (descartado) return;
    _pendencias = pendentes.length;
    notifyListeners();
  });

  Future<Result<void>> _sair() async {
    try {
      await _servico.sair();
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(null);
  }
}
