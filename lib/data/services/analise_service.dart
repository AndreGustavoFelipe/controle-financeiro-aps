import 'package:controle_financeiro/data/local/dao/alerta_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/model/analise_gastos.dart';
import 'package:decimal/decimal.dart';

typedef Painel = ({
  Decimal saldo,
  Decimal receitas,
  Decimal despesas,
  bool semLancamentos,
  int alertas,
});

class AnaliseService {
  AnaliseService({
    required final LancamentoDao lancamentos,
    required final AlertaDao alertas,
    required final SessaoService sessao,
    final DateTime Function()? agora,
  }) : _lancamentos = lancamentos,
       _alertas = alertas,
       _sessao = sessao,
       _agora = agora ?? DateTime.now;

  final LancamentoDao _lancamentos;
  final AlertaDao _alertas;
  final SessaoService _sessao;
  final DateTime Function() _agora;

  /// O saldo é sempre até hoje, qualquer que seja o mês pedido.
  Future<Painel> painel(final DateTime competencia) async {
    final usuarioId = _sessao.usuarioId;
    final ateHoje = totaisPorTipo(await _lancamentos.ate(usuarioId, _agora()));
    final mes = DateTime(competencia.year, competencia.month);
    final doMes = await _lancamentos.noPeriodo(
      usuarioId,
      mes,
      DateTime(mes.year, mes.month + 1, 0),
    );
    final totais = totaisPorTipo(doMes);
    final alertas = await _alertas.doMes(usuarioId, mes);
    return (
      saldo: saldo(ateHoje.receitas, ateHoje.despesas),
      receitas: totais.receitas,
      despesas: totais.despesas,
      semLancamentos: doMes.isEmpty,
      alertas: alertas.length,
    );
  }
}
