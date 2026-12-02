import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:flutter/foundation.dart';

class MetasViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  MetasViewModel({required final MetaService servico}) : _servico = servico;

  final MetaService _servico;

  List<MetaComProgresso> _metas = const [];
  List<MetaComProgresso> get metas => _metas;
  bool _pronto = false;
  bool get pronto => _pronto;

  Future<void> ler() => rodarLeitura(() async {
    final metas = await _servico.listar();
    if (descartado) return;
    _metas = metas;
    _pronto = true;
    notifyListeners();
  });
}
