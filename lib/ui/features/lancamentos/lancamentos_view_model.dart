import 'dart:async';

import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

typedef GrupoDoDia = ({String rotulo, List<LancamentoComCategoria> itens});

class LancamentosViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  LancamentosViewModel({
    required final LancamentoService servico,
    final Duration espera = const Duration(milliseconds: 250),
    final DateTime Function()? agora,
  }) : _servico = servico,
       _espera = espera,
       _agora = agora ?? DateTime.now;

  final LancamentoService _servico;
  final Duration _espera;
  final DateTime Function() _agora;
  Timer? _filtroAgendado;

  List<LancamentoComCategoria> _itens = const [];
  List<LancamentoComCategoria> get itens => _itens;
  List<GrupoDoDia> _grupos = const [];
  List<GrupoDoDia> get grupos => _grupos;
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

  Categoria? get categoriaEscolhida =>
      _categorias.where((final c) => c.id == _categoriaId).firstOrNull;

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
    _grupos = _agrupar(itens);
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

  void limparFiltros() {
    _categoriaId = null;
    limparPeriodo();
  }

  // Os itens já vêm do mais novo ao mais velho: basta cortar a cada troca de dia.
  List<GrupoDoDia> _agrupar(final List<LancamentoComCategoria> itens) {
    final agora = _agora();
    final hoje = DateTime(agora.year, agora.month, agora.day);
    final grupos = <GrupoDoDia>[];
    DateTime? diaAtual;
    for (final item in itens) {
      final data = item.lancamento.dataLancamento;
      final dia = DateTime(data.year, data.month, data.day);
      if (dia != diaAtual) {
        diaAtual = dia;
        grupos.add((rotulo: _rotuloDoDia(dia, hoje), itens: []));
      }
      grupos.last.itens.add(item);
    }
    return grupos;
  }

  static String _rotuloDoDia(final DateTime dia, final DateTime hoje) {
    if (dia == hoje) return 'Hoje';
    if (dia == DateTime(hoje.year, hoje.month, hoje.day - 1)) return 'Ontem';
    if (dia.year != hoje.year) {
      return DateFormat("d 'de' MMMM 'de' y", 'pt_BR').format(dia);
    }
    final texto = DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(dia);
    return '${texto[0].toUpperCase()}${texto.substring(1)}';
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
