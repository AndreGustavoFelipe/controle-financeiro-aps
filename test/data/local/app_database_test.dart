import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('abre em memória com as chaves estrangeiras ligadas', () async {
    final linha = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(linha.read<int>('foreign_keys'), 1);
    expect(db.schemaVersion, 5);
  });
}
