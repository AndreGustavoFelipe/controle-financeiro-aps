import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/tables/categorias.dart';
import 'package:controle_financeiro/data/local/tables/ocorrencias_recorrencia.dart';
import 'package:controle_financeiro/data/local/tables/recorrencias.dart';
import 'package:controle_financeiro/domain/enums/status_ocorrencia.dart';
import 'package:drift/drift.dart';

part 'ocorrencia_dao.g.dart';

typedef OcorrenciaComRecorrencia = ({
  OcorrenciaRecorrencia ocorrencia,
  Recorrencia recorrencia,
  Categoria categoria,
});

@DriftAccessor(tables: [OcorrenciasRecorrencia, Recorrencias, Categorias])
class OcorrenciaDao extends DatabaseAccessor<AppDatabase>
    with _$OcorrenciaDaoMixin {
  OcorrenciaDao(super.db);

  /// A chave única {recorrência, data prevista} torna a geração idempotente.
  Future<void> inserirSeNaoExiste(
    final int recorrenciaId,
    final DateTime dataPrevista,
  ) => into(ocorrenciasRecorrencia).insert(
    OcorrenciasRecorrenciaCompanion.insert(
      recorrenciaId: recorrenciaId,
      dataPrevista: dataPrevista,
    ),
    mode: InsertMode.insertOrIgnore,
  );

  Future<List<OcorrenciaComRecorrencia>> pendentes(final int usuarioId) async {
    final consulta = _comRecorrencia()
      ..where(
        recorrencias.usuarioId.equals(usuarioId) &
            ocorrenciasRecorrencia.status.equalsValue(StatusOcorrencia.pendente),
      )
      ..orderBy([
        OrderingTerm.asc(ocorrenciasRecorrencia.dataPrevista),
        OrderingTerm.asc(ocorrenciasRecorrencia.id),
      ]);
    return [for (final linha in await consulta.get()) _ler(linha)];
  }

  Future<OcorrenciaComRecorrencia?> porId(
    final int id,
    final int usuarioId,
  ) async {
    final linha =
        await (_comRecorrencia()..where(
              ocorrenciasRecorrencia.id.equals(id) &
                  recorrencias.usuarioId.equals(usuarioId),
            ))
            .getSingleOrNull();
    return linha == null ? null : _ler(linha);
  }

  Future<void> marcar(
    final int id,
    final StatusOcorrencia status, {
    final int? lancamentoId,
  }) =>
      (update(
        ocorrenciasRecorrencia,
      )..where((final t) => t.id.equals(id))).write(
        OcorrenciasRecorrenciaCompanion(
          status: Value(status),
          lancamentoId: Value(lancamentoId),
        ),
      );

  JoinedSelectStatement<HasResultSet, dynamic> _comRecorrencia() =>
      select(ocorrenciasRecorrencia).join([
        innerJoin(
          recorrencias,
          recorrencias.id.equalsExp(ocorrenciasRecorrencia.recorrenciaId),
        ),
        innerJoin(
          categorias,
          categorias.id.equalsExp(recorrencias.categoriaId),
        ),
      ]);

  OcorrenciaComRecorrencia _ler(final TypedResult linha) => (
    ocorrencia: linha.readTable(ocorrenciasRecorrencia),
    recorrencia: linha.readTable(recorrencias),
    categoria: linha.readTable(categorias),
  );
}
