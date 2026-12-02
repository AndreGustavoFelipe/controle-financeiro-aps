import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/aportes_meta.dart';
import 'package:controle_financeiro/data/local/tables/metas_financeiras.dart';
import 'package:drift/drift.dart';

part 'meta_dao.g.dart';

@DriftAccessor(tables: [MetasFinanceiras, AportesMeta])
class MetaDao extends DatabaseAccessor<AppDatabase> with _$MetaDaoMixin {
  MetaDao(super.db);

  Future<int> inserir(final MetasFinanceirasCompanion registro) =>
      into(metasFinanceiras).insert(registro);

  Future<List<MetaFinanceira>> listar(final int usuarioId) =>
      (select(metasFinanceiras)
            ..where((final t) => t.usuarioId.equals(usuarioId))
            ..orderBy([
              (final t) => OrderingTerm.asc(t.titulo),
              (final t) => OrderingTerm.asc(t.id),
            ]))
          .get();

  Future<MetaFinanceira?> porId(final int id, final int usuarioId) =>
      (select(metasFinanceiras)..where(
            (final t) => t.id.equals(id) & t.usuarioId.equals(usuarioId),
          ))
          .getSingleOrNull();

  Future<int> inserirAporte(final AportesMetaCompanion registro) =>
      into(aportesMeta).insert(registro);

  Future<List<AporteMeta>> aportes(final int metaId) =>
      (select(aportesMeta)
            ..where((final t) => t.metaId.equals(metaId))
            ..orderBy([
              (final t) => OrderingTerm.desc(t.dataAporte),
              (final t) => OrderingTerm.desc(t.id),
            ]))
          .get();
}
