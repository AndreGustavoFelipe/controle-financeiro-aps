import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:flutter/foundation.dart';

class LancamentosViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  LancamentosViewModel({required final LancamentoService servico})
    : _servico = servico;

  final LancamentoService _servico;

  List<LancamentoComCategoria> _itens = const [];
  List<LancamentoComCategoria> get itens => _itens;
  bool _pronto = false;
  bool get pronto => _pronto;

  Future<void> ler() => rodarLeitura(() async {
    final itens = await _servico.historico();
    if (descartado) return;
    _itens = itens;
    _pronto = true;
    notifyListeners();
  });
}
