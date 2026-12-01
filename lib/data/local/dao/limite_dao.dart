import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/limites_orcamento.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/drift.dart';

part 'limite_dao.g.dart';

@DriftAccessor(tables: [LimitesOrcamento])
class LimiteDao extends DatabaseAccessor<AppDatabase> with _$LimiteDaoMixin {
  LimiteDao(super.db);

  Future<List<LimiteOrcamento>> doMes(
    final int usuarioId,
    final DateTime competencia,
  ) =>
      (select(limitesOrcamento)
            ..where(
              (final t) =>
                  t.usuarioId.equals(usuarioId) &
                  t.competencia.equals(competencia),
            )
            ..orderBy([(final t) => OrderingTerm.asc(t.categoriaId)]))
          .get();

  Future<void> gravar({
    required final int usuarioId,
    required final int categoriaId,
    required final DateTime competencia,
    required final Decimal limite,
  }) => into(limitesOrcamento).insert(
    LimitesOrcamentoCompanion.insert(
      usuarioId: usuarioId,
      categoriaId: categoriaId,
      competencia: competencia,
      limite: limite,
    ),
    onConflict: DoUpdate(
      (_) => LimitesOrcamentoCompanion(limite: Value(limite)),
      target: [
        limitesOrcamento.usuarioId,
        limitesOrcamento.categoriaId,
        limitesOrcamento.competencia,
      ],
    ),
  );

  Future<void> remover({
    required final int usuarioId,
    required final int categoriaId,
    required final DateTime competencia,
  }) =>
      (delete(limitesOrcamento)..where(
            (final t) =>
                t.usuarioId.equals(usuarioId) &
                t.categoriaId.equals(categoriaId) &
                t.competencia.equals(competencia),
          ))
          .go();
}
