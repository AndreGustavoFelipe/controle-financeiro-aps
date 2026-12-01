import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/alertas.dart';
import 'package:drift/drift.dart';

part 'alerta_dao.g.dart';

@DriftAccessor(tables: [Alertas])
class AlertaDao extends DatabaseAccessor<AppDatabase> with _$AlertaDaoMixin {
  AlertaDao(super.db);

  Future<List<Alerta>> doMes(final int usuarioId, final DateTime competencia) =>
      (select(alertas)
            ..where(
              (final t) =>
                  t.usuarioId.equals(usuarioId) &
                  t.competencia.equals(competencia),
            )
            ..orderBy([
              (final t) => OrderingTerm.desc(t.geradoEm),
              (final t) => OrderingTerm.desc(t.id),
            ]))
          .get();

  Future<int> inserir(final AlertasCompanion registro) =>
      into(alertas).insert(registro);

  Future<void> remover(final int usuarioId, final int id) => (delete(
    alertas,
  )..where((final t) => t.id.equals(id) & t.usuarioId.equals(usuarioId))).go();
}
