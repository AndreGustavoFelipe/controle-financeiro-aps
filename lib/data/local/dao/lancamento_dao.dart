import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/lancamentos.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/analise_gastos.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

part 'lancamento_dao.g.dart';

typedef LancamentoComCategoria = ({Lancamento lancamento, Categoria categoria});

typedef DespesaDoMes = ({int categoriaId, Decimal valor});

@DriftAccessor(tables: [Lancamentos, Categorias])
class LancamentoDao extends DatabaseAccessor<AppDatabase>
    with _$LancamentoDaoMixin {
  LancamentoDao(super.db);

  Future<int> inserir(final LancamentosCompanion registro) =>
      into(lancamentos).insert(registro);

  Future<int> atualizar(
    final int id,
    final int usuarioId,
    final LancamentosCompanion valores,
  ) =>
      (update(lancamentos)..where(
            (final t) => t.id.equals(id) & t.usuarioId.equals(usuarioId),
          ))
          .write(valores);

  Future<int> excluir(final int id, final int usuarioId) => (delete(
    lancamentos,
  )..where((final t) => t.id.equals(id) & t.usuarioId.equals(usuarioId))).go();

  Future<LancamentoComCategoria?> porId(
    final int id,
    final int usuarioId,
  ) async {
    final linha =
        await (_comCategoria()..where(
              lancamentos.id.equals(id) &
                  lancamentos.usuarioId.equals(usuarioId),
            ))
            .getSingleOrNull();
    return linha == null ? null : _lerComCategoria(linha);
  }

  /// As pontas do período incluem o dia inteiro.
  Future<List<LancamentoComCategoria>> listar(
    final int usuarioId, {
    final DateTime? de,
    final DateTime? ate,
    final int? categoriaId,
  }) async {
    var filtro = lancamentos.usuarioId.equals(usuarioId);
    if (de != null) {
      filtro =
          filtro &
          lancamentos.dataLancamento.isBiggerOrEqualValue(
            DateTime(de.year, de.month, de.day),
          );
    }
    if (ate != null) {
      filtro =
          filtro &
          lancamentos.dataLancamento.isSmallerThanValue(_diaSeguinte(ate));
    }
    if (categoriaId != null) {
      filtro = filtro & lancamentos.categoriaId.equals(categoriaId);
    }
    final consulta = _comCategoria()
      ..where(filtro)
      ..orderBy([
        OrderingTerm.desc(lancamentos.dataLancamento),
        OrderingTerm.desc(lancamentos.id),
      ]);
    return [for (final linha in await consulta.get()) _lerComCategoria(linha)];
  }

  JoinedSelectStatement<HasResultSet, dynamic> _comCategoria() =>
      select(lancamentos).join([
        innerJoin(categorias, categorias.id.equalsExp(lancamentos.categoriaId)),
      ]);

  LancamentoComCategoria _lerComCategoria(final TypedResult linha) => (
    lancamento: linha.readTable(lancamentos),
    categoria: linha.readTable(categorias),
  );

  Future<List<DespesaDoMes>> despesasDoMes(
    final int usuarioId,
    final DateTime competencia,
  ) async {
    final inicio = DateTime(competencia.year, competencia.month);
    final fim = DateTime(competencia.year, competencia.month + 1);
    final consulta =
        select(lancamentos).join([
          innerJoin(
            categorias,
            categorias.id.equalsExp(lancamentos.categoriaId),
            useColumns: false,
          ),
        ])..where(
          lancamentos.usuarioId.equals(usuarioId) &
              categorias.tipo.equalsValue(TipoLancamento.despesa) &
              lancamentos.dataLancamento.isBiggerOrEqualValue(inicio) &
              lancamentos.dataLancamento.isSmallerThanValue(fim),
        );
    final linhas = await consulta.get();
    return [
      for (final lancamento in linhas.map(
        (final linha) => linha.readTable(lancamentos),
      ))
        (categoriaId: lancamento.categoriaId, valor: lancamento.valor),
    ];
  }

  /// Inclui o dia inteiro de [data].
  Future<List<ValorDoTipo>> ate(final int usuarioId, final DateTime data) =>
      _valoresDoTipo(
        lancamentos.usuarioId.equals(usuarioId) &
            lancamentos.dataLancamento.isSmallerThanValue(_diaSeguinte(data)),
      );

  /// Inclui os dias inteiros de [de] e de [ate].
  Future<List<ValorDoTipo>> noPeriodo(
    final int usuarioId,
    final DateTime de,
    final DateTime ate,
  ) => _valoresDoTipo(
    lancamentos.usuarioId.equals(usuarioId) &
        lancamentos.dataLancamento.isBiggerOrEqualValue(
          DateTime(de.year, de.month, de.day),
        ) &
        lancamentos.dataLancamento.isSmallerThanValue(_diaSeguinte(ate)),
  );

  Future<List<ValorDoTipo>> _valoresDoTipo(
    final Expression<bool> filtro,
  ) async {
    final consulta = select(lancamentos).join([
      innerJoin(categorias, categorias.id.equalsExp(lancamentos.categoriaId)),
    ])..where(filtro);
    final linhas = await consulta.get();
    return [
      for (final linha in linhas)
        (
          categoriaId: linha.readTable(lancamentos).categoriaId,
          data: linha.readTable(lancamentos).dataLancamento,
          valor: linha.readTable(lancamentos).valor,
          tipo: linha.readTable(categorias).tipo,
        ),
    ];
  }

  static DateTime _diaSeguinte(final DateTime data) =>
      DateTime(data.year, data.month, data.day + 1);
}
