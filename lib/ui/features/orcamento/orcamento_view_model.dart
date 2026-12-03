import 'package:controle_financeiro/data/services/orcamento_service.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:flutter/foundation.dart';

class OrcamentoViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  OrcamentoViewModel({
    required final OrcamentoService servico,
    final DateTime Function()? agora,
  }) : _servico = servico {
    final hoje = (agora ?? DateTime.now)();
    _competencia = DateTime(hoje.year, hoje.month);
  }

  final OrcamentoService _servico;

  late DateTime _competencia;
  DateTime get competencia => _competencia;

  Acompanhamento? _acompanhamento;
  bool get pronto => _acompanhamento != null;
  List<ConsumoDaCategoria> _categorias = const [];
  List<ConsumoDaCategoria> get categorias => _categorias;
  Consumo? get total => _acompanhamento?.total;
  List<AlertaDoMes> get alertas => _acompanhamento?.alertas ?? const [];

  Future<void> ler() => rodarLeitura(() async {
    final pedida = _competencia;
    final acompanhamento = await _servico.acompanhamento(pedida);
    // O toque rápido no seletor pode deixar a leitura de um mês já trocado
    // terminar por último.
    if (descartado || pedida != _competencia) return;
    _acompanhamento = acompanhamento;
    _categorias = _daMaisConsumida(acompanhamento.categorias);
    notifyListeners();
  });

  Future<void> mesAnterior() =>
      _irPara(DateTime(_competencia.year, _competencia.month - 1));

  Future<void> proximoMes() =>
      _irPara(DateTime(_competencia.year, _competencia.month + 1));

  Future<void> _irPara(final DateTime mes) {
    _competencia = mes;
    _acompanhamento = null;
    _categorias = const [];
    notifyListeners();
    return ler();
  }

  // List.sort não é estável: o índice desempata e mantém a ordem do service.
  static List<ConsumoDaCategoria> _daMaisConsumida(
    final List<ConsumoDaCategoria> categorias,
  ) {
    final indexadas = categorias.indexed.toList()
      ..sort((final a, final b) {
        final porPercentual = switch ((
          a.$2.consumo.percentual,
          b.$2.consumo.percentual,
        )) {
          (null, null) => 0,
          (null, _) => 1,
          (_, null) => -1,
          (final pa?, final pb?) => pb.compareTo(pa),
        };
        return porPercentual != 0 ? porPercentual : a.$1.compareTo(b.$1);
      });
    return [for (final (_, categoria) in indexadas) categoria];
  }
}
