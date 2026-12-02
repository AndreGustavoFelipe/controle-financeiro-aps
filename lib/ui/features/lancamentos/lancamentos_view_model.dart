import 'dart:async';

import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:flutter/foundation.dart';

class LancamentosViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  LancamentosViewModel({
    required final LancamentoService servico,
    final Duration espera = const Duration(milliseconds: 250),
  }) : _servico = servico,
       _espera = espera;

  final LancamentoService _servico;
  final Duration _espera;
  Timer? _filtroAgendado;

  List<LancamentoComCategoria> _itens = const [];
  List<LancamentoComCategoria> get itens => _itens;
  List<Categoria> _categorias = const [];
  List<Categoria> get categorias => _categorias;
  bool _pronto = false;
  bool get pronto => _pronto;

  DateTime? _de;
  DateTime? get de => _de;
  DateTime? _ate;
  DateTime? get ate => _ate;
  int? _categoriaId;
  int? get categoriaId => _categoriaId;

  bool get filtrando => _de != null || _categoriaId != null;

  Future<void> ler() => rodarLeitura(() async {
    final categorias = await _servico.todasAsCategorias();
    final itens = await _servico.historico(
      de: _de,
      ate: _ate,
      categoriaId: _categoriaId,
    );
    if (descartado) return;
    _categorias = categorias;
    _itens = itens;
    _pronto = true;
    notifyListeners();
  });

  void alterarPeriodo(final DateTime de, final DateTime ate) {
    _de = DateTime(de.year, de.month, de.day);
    _ate = DateTime(ate.year, ate.month, ate.day);
    _agendarFiltro();
  }

  void limparPeriodo() {
    _de = null;
    _ate = null;
    _agendarFiltro();
  }

  void alterarCategoria(final int? valor) {
    _categoriaId = valor;
    _agendarFiltro();
  }

  void _agendarFiltro() {
    _filtroAgendado?.cancel();
    _filtroAgendado = Timer(_espera, () => unawaited(ler()));
    notifyListeners();
  }

  @override
  void dispose() {
    _filtroAgendado?.cancel();
    super.dispose();
  }
}
