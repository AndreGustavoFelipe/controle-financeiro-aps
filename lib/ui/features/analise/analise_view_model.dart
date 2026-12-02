import 'package:controle_financeiro/data/services/analise_service.dart';
import 'package:controle_financeiro/domain/model/analise_gastos.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

class AnaliseViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  AnaliseViewModel({
    required final AnaliseService servico,
    final DateTime Function()? agora,
  }) : _servico = servico {
    final hoje = (agora ?? DateTime.now)();
    _competencia = DateTime(hoje.year, hoje.month);
  }

  final AnaliseService _servico;

  late DateTime _competencia;
  DateTime get competencia => _competencia;

  List<ComparacaoDaCategoria>? _comparacao;
  List<TotaisDoMes>? _evolucao;

  bool get pronto => _comparacao != null && _evolucao != null;
  List<ComparacaoDaCategoria> get comparacao => _comparacao ?? const [];
  List<TotaisDoMes> get evolucao => _evolucao ?? const [];

  bool get evolucaoVazia => evolucao.every(
    (final mes) => mes.receitas == Decimal.zero && mes.despesas == Decimal.zero,
  );

  Future<void> ler() => rodarLeitura(() async {
    final pedida = _competencia;
    final comparacao = await _servico.comparacao(pedida);
    final evolucao = await _servico.evolucao(pedida);
    // O toque rápido no seletor pode deixar a leitura de um mês já trocado
    // terminar por último.
    if (descartado || pedida != _competencia) return;
    _comparacao = comparacao;
    _evolucao = evolucao;
    notifyListeners();
  });

  Future<void> mesAnterior() =>
      _irPara(DateTime(_competencia.year, _competencia.month - 1));

  Future<void> proximoMes() =>
      _irPara(DateTime(_competencia.year, _competencia.month + 1));

  String textoDaVariacao(final ComparacaoDaCategoria item) {
    final variacao = item.variacao;
    if (variacao == null) return 'Sem base de comparação';
    final sinal = variacao > Decimal.zero ? '+' : '';
    return '$sinal${formatarPercentual(variacao)}';
  }

  Future<void> _irPara(final DateTime mes) {
    _competencia = mes;
    _comparacao = null;
    _evolucao = null;
    notifyListeners();
    return ler();
  }
}
