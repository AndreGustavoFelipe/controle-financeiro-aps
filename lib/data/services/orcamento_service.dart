import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/alerta_dao.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/lancamento_dao.dart';
import 'package:controle_financeiro/data/local/dao/limite_dao.dart';
import 'package:controle_financeiro/data/services/falha_do_orcamento.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/domain/model/valor.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

typedef LimiteDaCategoria = ({Categoria categoria, Decimal? limite});

typedef ConsumoDaCategoria = ({String nome, Consumo consumo});

typedef Acompanhamento = ({
  List<ConsumoDaCategoria> categorias,
  Consumo total,
  List<AlertaDoMes> alertas,
});

typedef _ChaveDoAlerta = ({int? categoriaId, FaixaAlerta faixa});

typedef _Mes = ({
  Map<int, Decimal> limites,
  Map<int, Decimal> gastos,
  Decimal gastoTotal,
  Decimal limiteTotal,
});

class OrcamentoService {
  OrcamentoService({
    required final LimiteDao limites,
    required final AlertaDao alertas,
    required final LancamentoDao lancamentos,
    required final CategoriaDao categorias,
    required final AppDatabase db,
    required final SessaoService sessao,
    final DateTime Function()? agora,
  }) : _limites = limites,
       _alertas = alertas,
       _lancamentos = lancamentos,
       _categorias = categorias,
       _db = db,
       _sessao = sessao,
       _agora = agora ?? DateTime.now;

  final LimiteDao _limites;
  final AlertaDao _alertas;
  final LancamentoDao _lancamentos;
  final CategoriaDao _categorias;
  final AppDatabase _db;
  final SessaoService _sessao;
  final DateTime Function() _agora;

  Future<List<LimiteDaCategoria>> limitesParaDefinir(
    final DateTime competencia,
  ) async {
    final usuarioId = _sessao.usuarioId;
    final categorias = await _categorias.listar(
      usuarioId,
      tipo: TipoLancamento.despesa,
      apenasAtivas: true,
    );
    final limites = await _limitesPorCategoria(usuarioId, _mes(competencia));
    return [
      for (final categoria in categorias)
        (categoria: categoria, limite: limites[categoria.id]),
    ];
  }

  /// Limite nulo remove o que havia na categoria.
  Future<List<AlertaDoMes>> definirLimites(
    final DateTime competencia,
    final Map<int, Decimal?> porCategoria,
  ) async {
    for (final limite in porCategoria.values.nonNulls) {
      switch (problemaDoValor(limite)) {
        case ProblemaDoValor.naoPositivo:
          throw const FalhaDoOrcamento('Informe um limite maior que zero');
        case ProblemaDoValor.casasDemais:
          throw const FalhaDoOrcamento('Use no máximo 2 casas decimais');
        case ProblemaDoValor.acimaDoMaximo:
          throw const FalhaDoOrcamento('Limite acima do máximo permitido');
        case null:
      }
    }
    final usuarioId = _sessao.usuarioId;
    final mes = _mes(competencia);
    return _db.transaction(() async {
      for (final MapEntry(key: categoriaId, value: limite)
          in porCategoria.entries) {
        final categoria = await _categorias.porId(categoriaId, usuarioId);
        if (categoria == null) {
          throw const FalhaDoOrcamento('Categoria não encontrada');
        }
        if (categoria.tipo != TipoLancamento.despesa) {
          throw const FalhaDoOrcamento(
            'Limite só vale para categoria de despesa',
          );
        }
        if (limite == null) {
          await _limites.remover(
            usuarioId: usuarioId,
            categoriaId: categoriaId,
            competencia: mes,
          );
        } else {
          await _limites.gravar(
            usuarioId: usuarioId,
            categoriaId: categoriaId,
            competencia: mes,
            limite: limite,
          );
        }
      }
      return verificarLimites(mes);
    });
  }

  /// Sem transação própria: roda dentro da de quem gravou, e só mexe no banco.
  /// O cadastro ainda não tem sessão e passa o [usuarioId].
  Future<List<AlertaDoMes>> verificarLimites(
    final DateTime competencia, {
    final int? usuarioId,
  }) async {
    final dono = usuarioId ?? _sessao.usuarioId;
    final mes = _mes(competencia);
    final doMes = await _doMes(dono, mes);
    final atingidas = <_ChaveDoAlerta>{
      for (final MapEntry(key: categoriaId, value: limite)
          in doMes.limites.entries)
        for (final faixa in faixasAtingidas(
          doMes.gastos[categoriaId] ?? Decimal.zero,
          limite,
        ))
          (categoriaId: categoriaId, faixa: faixa),
      for (final faixa in faixasAtingidas(doMes.gastoTotal, doMes.limiteTotal))
        (categoriaId: null, faixa: faixa),
    };
    final existentes = <_ChaveDoAlerta>{};
    for (final alerta in await _alertas.doMes(dono, mes)) {
      final chave = (categoriaId: alerta.categoriaId, faixa: alerta.faixa);
      if (atingidas.contains(chave)) {
        existentes.add(chave);
      } else {
        await _alertas.remover(dono, alerta.id);
      }
    }
    // O índice único não barra o alerta do total repetido: no SQLite, NULL
    // não colide. Só entra o que ainda não existe.
    final novos = atingidas.difference(existentes);
    if (novos.isEmpty) return const [];
    final geradoEm = _agora();
    for (final novo in novos) {
      await _alertas.inserir(
        AlertasCompanion.insert(
          usuarioId: dono,
          categoriaId: Value(novo.categoriaId),
          competencia: mes,
          faixa: novo.faixa,
          geradoEm: geradoEm,
        ),
      );
    }
    final nomes = await _nomesDasDespesas(dono);
    return [
      for (final novo in novos)
        (categoria: nomes[novo.categoriaId], faixa: novo.faixa),
    ];
  }

  Future<Acompanhamento> acompanhamento(final DateTime competencia) async {
    final usuarioId = _sessao.usuarioId;
    final mes = _mes(competencia);
    final doMes = await _doMes(usuarioId, mes);
    final categorias = await _categorias.listar(
      usuarioId,
      tipo: TipoLancamento.despesa,
    );
    final nomes = {for (final c in categorias) c.id: c.nome};
    final alertas = await _alertas.doMes(usuarioId, mes);
    return (
      categorias: [
        for (final categoria in categorias)
          if (doMes.limites[categoria.id] case final limite?)
            (
              nome: categoria.nome,
              consumo: consumoDe(
                doMes.gastos[categoria.id] ?? Decimal.zero,
                limite,
              ),
            ),
      ],
      total: consumoDe(doMes.gastoTotal, doMes.limiteTotal),
      alertas: [
        for (final alerta in alertas)
          (categoria: nomes[alerta.categoriaId], faixa: alerta.faixa),
      ],
    );
  }

  Future<_Mes> _doMes(final int usuarioId, final DateTime mes) async {
    final limites = await _limitesPorCategoria(usuarioId, mes);
    final gastos = <int, Decimal>{};
    var gastoTotal = Decimal.zero;
    for (final despesa in await _lancamentos.despesasDoMes(usuarioId, mes)) {
      gastos[despesa.categoriaId] =
          (gastos[despesa.categoriaId] ?? Decimal.zero) + despesa.valor;
      gastoTotal += despesa.valor;
    }
    return (
      limites: limites,
      gastos: gastos,
      gastoTotal: gastoTotal,
      limiteTotal: limites.values.fold<Decimal>(
        Decimal.zero,
        (final soma, final limite) => soma + limite,
      ),
    );
  }

  Future<Map<int, Decimal>> _limitesPorCategoria(
    final int usuarioId,
    final DateTime mes,
  ) async => {
    for (final limite in await _limites.doMes(usuarioId, mes))
      limite.categoriaId: limite.limite,
  };

  Future<Map<int, String>> _nomesDasDespesas(final int usuarioId) async => {
    for (final categoria in await _categorias.listar(
      usuarioId,
      tipo: TipoLancamento.despesa,
    ))
      categoria.id: categoria.nome,
  };

  static DateTime _mes(final DateTime data) => DateTime(data.year, data.month);
}
