import 'package:controle_financeiro/data/local/dao/alerta_dao.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/analise_gastos.dart';
import 'package:decimal/decimal.dart';

typedef GastoDaCategoria = ({
  String categoria,
  Decimal valor,
  Decimal percentual,
});

typedef Painel = ({
  Decimal saldo,
  Decimal receitas,
  Decimal despesas,
  bool semLancamentos,
  int alertas,
  List<GastoDaCategoria> despesasPorCategoria,
});

/// Variação nula = sem base de comparação.
typedef ComparacaoDaCategoria = ({
  String categoria,
  Decimal atual,
  Decimal anterior,
  Decimal? variacao,
});

class AnaliseService {
  AnaliseService({
    required final LancamentoDao lancamentos,
    required final CategoriaDao categorias,
    required final AlertaDao alertas,
    required final SessaoService sessao,
    final DateTime Function()? agora,
  }) : _lancamentos = lancamentos,
       _categorias = categorias,
       _alertas = alertas,
       _sessao = sessao,
       _agora = agora ?? DateTime.now;

  static const _mesesDaEvolucao = 6;

  final LancamentoDao _lancamentos;
  final CategoriaDao _categorias;
  final AlertaDao _alertas;
  final SessaoService _sessao;
  final DateTime Function() _agora;

  /// O saldo é sempre até hoje, qualquer que seja o mês pedido.
  Future<Painel> painel(final DateTime competencia) async {
    final usuarioId = _sessao.usuarioId;
    final ateHoje = totaisPorTipo(await _lancamentos.ate(usuarioId, _agora()));
    final mes = DateTime(competencia.year, competencia.month);
    final doMes = await _doMes(usuarioId, mes);
    final totais = totaisPorTipo(doMes);
    final alertas = await _alertas.doMes(usuarioId, mes);
    final nomes = await _nomesDasDespesas(usuarioId);
    return (
      saldo: saldo(ateHoje.receitas, ateHoje.despesas),
      receitas: totais.receitas,
      despesas: totais.despesas,
      semLancamentos: doMes.isEmpty,
      alertas: alertas.length,
      despesasPorCategoria:
          [
            for (final MapEntry(key: categoriaId, value: valor)
                in despesasPorCategoria(doMes).entries)
              (
                categoria: nomes[categoriaId] ?? '',
                valor: valor,
                percentual: participacao(valor, totais.despesas),
              ),
          ]..sort(
            (final a, final b) =>
                _maiorPrimeiro((a.valor, a.categoria), (b.valor, b.categoria)),
          ),
    );
  }

  Future<List<ComparacaoDaCategoria>> comparacao(
    final DateTime competencia,
  ) async {
    final usuarioId = _sessao.usuarioId;
    final mes = DateTime(competencia.year, competencia.month);
    final atual = despesasPorCategoria(await _doMes(usuarioId, mes));
    final anterior = despesasPorCategoria(
      await _doMes(usuarioId, DateTime(mes.year, mes.month - 1)),
    );
    final nomes = await _nomesDasDespesas(usuarioId);
    return [
      for (final item in compararComMesAnterior(atual, anterior))
        (
          categoria: nomes[item.categoriaId] ?? '',
          atual: item.atual,
          anterior: item.anterior,
          variacao: item.variacao,
        ),
    ]..sort(
      (final a, final b) =>
          _maiorPrimeiro((a.atual, a.categoria), (b.atual, b.categoria)),
    );
  }

  /// O mês pedido e os anteriores, do mais antigo ao pedido.
  Future<List<TotaisDoMes>> evolucao(final DateTime competencia) async {
    final meses = ultimosMeses(competencia, _mesesDaEvolucao);
    final lancamentos = await _lancamentos.noPeriodo(
      _sessao.usuarioId,
      meses.first,
      _ultimoDia(meses.last),
    );
    return totaisPorMes(lancamentos, meses);
  }

  Future<List<ValorDoTipo>> _doMes(final int usuarioId, final DateTime mes) =>
      _lancamentos.noPeriodo(usuarioId, mes, _ultimoDia(mes));

  // Inclui as desativadas: a categoria continua nos lançamentos já feitos.
  Future<Map<int, String>> _nomesDasDespesas(final int usuarioId) async => {
    for (final categoria in await _categorias.listar(
      usuarioId,
      tipo: TipoLancamento.despesa,
    ))
      categoria.id: categoria.nome,
  };

  static DateTime _ultimoDia(final DateTime mes) =>
      DateTime(mes.year, mes.month + 1, 0);

  static int _maiorPrimeiro(
    final (Decimal, String) a,
    final (Decimal, String) b,
  ) {
    final porValor = b.$1.compareTo(a.$1);
    return porValor != 0 ? porValor : a.$2.compareTo(b.$2);
  }
}
