import 'package:controle_financeiro/data/local/tables/lancamentos.dart';
import 'package:controle_financeiro/data/local/tables/recorrencias.dart';
import 'package:controle_financeiro/domain/enums/status_ocorrencia.dart';
import 'package:drift/drift.dart';

@DataClassName('OcorrenciaRecorrencia')
class OcorrenciasRecorrencia extends Table {
  @override
  String get tableName => 'ocorrencia_recorrencia';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get recorrenciaId =>
      integer().references(Recorrencias, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get dataPrevista => dateTime()();
  TextColumn get status => textEnum<StatusOcorrencia>().withDefault(
    Constant(StatusOcorrencia.pendente.name),
  )();
  // Excluir o lançamento gerado não pode ser barrado pela chave nem reabrir a
  // ocorrência: ela continua confirmada, só sem o vínculo.
  IntColumn get lancamentoId => integer()
      .nullable()
      .unique()
      .references(Lancamentos, #id, onDelete: KeyAction.setNull)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {recorrenciaId, dataPrevista},
  ];
}
