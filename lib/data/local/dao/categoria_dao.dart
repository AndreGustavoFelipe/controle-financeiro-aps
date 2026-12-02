import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:drift/drift.dart';

part 'categoria_dao.g.dart';

@DriftAccessor(tables: [Categorias])
class CategoriaDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriaDaoMixin {
  CategoriaDao(super.db);

  Future<void> inserirVarias(final List<CategoriasCompanion> registros) =>
      batch((final lote) => lote.insertAll(categorias, registros));

  Future<List<Categoria>> listar(
    final int usuarioId, {
    final TipoLancamento? tipo,
    final bool apenasAtivas = false,
  }) =>
      (select(categorias)
            ..where((final t) {
              var filtro = t.usuarioId.equals(usuarioId);
              if (tipo != null) filtro = filtro & t.tipo.equalsValue(tipo);
              if (apenasAtivas) filtro = filtro & t.ativa.equals(true);
              return filtro;
            })
            ..orderBy([(final t) => OrderingTerm.asc(t.nome)]))
          .get();

  Future<Categoria?> porId(final int id, final int usuarioId) =>
      (select(categorias)..where(
            (final t) => t.id.equals(id) & t.usuarioId.equals(usuarioId),
          ))
          .getSingleOrNull();

  Future<int> inserir(final CategoriasCompanion registro) =>
      into(categorias).insert(registro);

  /// Devolve quantas linhas mudaram: zero quando a categoria não é do usuário.
  Future<int> desativar(final int id, final int usuarioId) =>
      (update(categorias)..where(
            (final t) => t.id.equals(id) & t.usuarioId.equals(usuarioId),
          ))
          .write(const CategoriasCompanion(ativa: Value(false)));
}
