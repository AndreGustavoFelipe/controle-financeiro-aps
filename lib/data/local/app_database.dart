import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DriftDatabase()
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (final m) => m.createAll(),
    onUpgrade: (final m, final de, final para) async {
      // um passo por versão; nunca editar um passo antigo:
      // if (de < 2) await m.addColumn(despesas, despesas.categoria);
    },
    beforeOpen: (final detalhes) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
