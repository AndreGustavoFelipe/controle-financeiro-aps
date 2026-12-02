import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/recorrencias.dart';
import 'package:drift/drift.dart';

part 'recorrencia_dao.g.dart';

typedef RecorrenciaComCategoria = ({
  Recorrencia recorrencia,
  Categoria categoria,
});

@DriftAccessor(tables: [Recorrencias, Categorias])
class RecorrenciaDao extends DatabaseAccessor<AppDatabase>
    with _$RecorrenciaDaoMixin {
  RecorrenciaDao(super.db);

  Future<int> inserir(final RecorrenciasCompanion registro) =>
      into(recorrencias).insert(registro);

  Future<List<RecorrenciaComCategoria>> listar(final int usuarioId) async {
    final consulta =
        select(recorrencias).join([
            innerJoin(
              categorias,
              categorias.id.equalsExp(recorrencias.categoriaId),
            ),
          ])
          ..where(recorrencias.usuarioId.equals(usuarioId))
          ..orderBy([
            OrderingTerm.desc(recorrencias.ativa),
            OrderingTerm.asc(recorrencias.descricao),
            OrderingTerm.asc(recorrencias.id),
          ]);
    return [
      for (final linha in await consulta.get())
        (
          recorrencia: linha.readTable(recorrencias),
          categoria: linha.readTable(categorias),
        ),
    ];
  }

  Future<List<Recorrencia>> ativas(final int usuarioId) =>
      (select(recorrencias)..where(
            (final t) => t.usuarioId.equals(usuarioId) & t.ativa.equals(true),
          ))
          .get();

  /// Devolve quantas linhas mudaram: zero quando a recorrência não é do usuário.
  Future<int> encerrar(final int id, final int usuarioId) =>
      (update(recorrencias)..where(
            (final t) => t.id.equals(id) & t.usuarioId.equals(usuarioId),
          ))
          .write(const RecorrenciasCompanion(ativa: Value(false)));
}
