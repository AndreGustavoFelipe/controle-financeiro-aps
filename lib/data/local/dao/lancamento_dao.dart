import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/lancamentos.dart';
import 'package:drift/drift.dart';

part 'lancamento_dao.g.dart';

typedef LancamentoComCategoria = ({Lancamento lancamento, Categoria categoria});

@DriftAccessor(tables: [Lancamentos, Categorias])
class LancamentoDao extends DatabaseAccessor<AppDatabase>
    with _$LancamentoDaoMixin {
  LancamentoDao(super.db);

  Future<int> inserir(final LancamentosCompanion registro) =>
      into(lancamentos).insert(registro);

  Future<List<LancamentoComCategoria>> listar(final int usuarioId) async {
    final consulta =
        select(lancamentos).join([
            innerJoin(
              categorias,
              categorias.id.equalsExp(lancamentos.categoriaId),
            ),
          ])
          ..where(lancamentos.usuarioId.equals(usuarioId))
          ..orderBy([
            OrderingTerm.desc(lancamentos.dataLancamento),
            OrderingTerm.desc(lancamentos.id),
          ]);
    final linhas = await consulta.get();
    return [
      for (final linha in linhas)
        (
          lancamento: linha.readTable(lancamentos),
          categoria: linha.readTable(categorias),
        ),
    ];
  }
}
