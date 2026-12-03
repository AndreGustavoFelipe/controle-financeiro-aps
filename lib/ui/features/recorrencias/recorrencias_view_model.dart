import 'package:controle_financeiro/data/local/dao/recorrencia_dao.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';

class RecorrenciasViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  RecorrenciasViewModel({required final RecorrenciaService servico})
    : _servico = servico {
    encerrar = ligar(Command1<void, int>(_encerrar));
  }

  final RecorrenciaService _servico;

  late final Command1<void, int> encerrar;

  List<RecorrenciaComCategoria> _recorrencias = const [];
  List<RecorrenciaComCategoria> get recorrencias => _recorrencias;
  List<RecorrenciaComCategoria> get ativas => [
    for (final item in _recorrencias)
      if (item.recorrencia.ativa) item,
  ];
  List<RecorrenciaComCategoria> get encerradas => [
    for (final item in _recorrencias)
      if (!item.recorrencia.ativa) item,
  ];
  bool _pronto = false;
  bool get pronto => _pronto;

  Future<void> ler() => rodarLeitura(() async {
    final recorrencias = await _servico.listar();
    if (descartado) return;
    _recorrencias = recorrencias;
    _pronto = true;
    notifyListeners();
  });

  Future<Result<void>> _encerrar(final int id) async {
    try {
      await _servico.encerrar(id);
    } on Exception catch (e) {
      return Result.error(e);
    }
    await ler();
    return const Result.ok(null);
  }
}
