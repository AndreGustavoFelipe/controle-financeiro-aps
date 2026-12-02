import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

class PainelViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  PainelViewModel({
    required final AnaliseService servico,
    final DateTime Function()? agora,
  }) : _servico = servico {
    final hoje = (agora ?? DateTime.now)();
    _competencia = DateTime(hoje.year, hoje.month);
  }

  final AnaliseService _servico;

  late DateTime _competencia;
  DateTime get competencia => _competencia;

  Decimal? _saldo;
  Painel? _doMes;

  bool get pronto => _saldo != null;
  Decimal get saldo => _saldo ?? Decimal.zero;

  bool get mesPronto => _doMes != null;
  Decimal get receitas => _doMes?.receitas ?? Decimal.zero;
  Decimal get despesas => _doMes?.despesas ?? Decimal.zero;
  bool get semLancamentos => _doMes?.semLancamentos ?? true;
  int get alertas => _doMes?.alertas ?? 0;
  List<GastoDaCategoria> get despesasPorCategoria =>
      _doMes?.despesasPorCategoria ?? const [];

  Future<void> ler() => rodarLeitura(() async {
    final pedida = _competencia;
    final painel = await _servico.painel(pedida);
    // O toque rápido no seletor pode deixar a leitura de um mês já trocado
    // terminar por último.
    if (descartado || pedida != _competencia) return;
    _saldo = painel.saldo;
    _doMes = painel;
    notifyListeners();
  });

  Future<void> mesAnterior() =>
      _irPara(DateTime(_competencia.year, _competencia.month - 1));

  Future<void> proximoMes() =>
      _irPara(DateTime(_competencia.year, _competencia.month + 1));

  Future<void> _irPara(final DateTime mes) {
    _competencia = mes;
    _doMes = null;
    notifyListeners();
    return ler();
  }
}
