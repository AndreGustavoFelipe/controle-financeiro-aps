import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/faixa_alerta.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apoio/conta.dart';

void main() {
  final bancos = <AppDatabase>[];

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  tearDown(() async {
    for (final db in bancos) {
      await db.close();
    }
    bancos.clear();
  });

  Future<(AppDatabase, int)> cadastrar({
    required final bool demo,
    final DateTime? agora,
  }) async {
    final db = AppDatabase(NativeDatabase.memory());
    bancos.add(db);
    final conta = criarConta(db, demo: demo, agora: agora);
    await conta.conta.cadastrar(
      nome: 'Ana',
      email: 'ana@exemplo.com',
      senha: 'segredo',
      aceitouTermo: true,
    );
    return (db, conta.sessao.usuarioId);
  }

  test(
    'no demo, o cadastro gera receitas e despesas válidas nos 2 meses',
    () async {
      final (db, ana) = await cadastrar(demo: true);

      final lancamentos = await db.lancamentoDao.listar(ana);
      final receitas = lancamentos.where(
        (final l) => l.categoria.tipo == TipoLancamento.receita,
      );
      final despesas = lancamentos.where(
        (final l) => l.categoria.tipo == TipoLancamento.despesa,
      );
      expect(receitas, hasLength(3));
      expect(
        receitas.where((final l) => l.categoria.nome == 'Salário'),
        hasLength(2),
      );
      expect(
        receitas.where((final l) => l.categoria.nome == 'Renda extra'),
        hasLength(1),
      );
      expect(despesas, hasLength(18));
      for (final (:lancamento, :categoria) in lancamentos) {
        expect(lancamento.valor > Decimal.zero, isTrue);
        expect(categoria.usuarioId, ana);
        expect(categoria.ativa, isTrue);
        expect(lancamento.dataLancamento.isBefore(DateTime(2026, 11)), isFalse);
        expect(lancamento.dataLancamento.isAfter(agoraFixo), isFalse);
      }
    },
  );

  test(
    'no demo, o mês atual tem 3 limites e os alertas de 80% e 100%',
    () async {
      final (db, ana) = await cadastrar(demo: true);
      final dezembro = DateTime(2026, 12);

      final limites = await db.limiteDao.doMes(ana, dezembro);
      expect(limites, hasLength(3));

      final nomes = {
        for (final c in await db.categoriaDao.listar(ana)) c.id: c.nome,
      };
      final alertas = {
        for (final a in await db.alertaDao.doMes(ana, dezembro))
          (nomes[a.categoriaId], a.faixa),
      };
      expect(alertas, {
        ('Alimentação', FaixaAlerta.oitenta),
        ('Transporte', FaixaAlerta.oitenta),
        ('Transporte', FaixaAlerta.cem),
        (null, FaixaAlerta.oitenta),
        (null, FaixaAlerta.cem),
      });
      expect(await db.alertaDao.doMes(ana, DateTime(2026, 11)), isEmpty);
    },
  );

  test('com o mesmo relógio, os dados saem iguais', () async {
    final agora = DateTime(2027, 1, 20, 9);
    Future<List<(DateTime, String, String?)>> gerados() async {
      final (db, ana) = await cadastrar(demo: true, agora: agora);
      final lancamentos = await db.lancamentoDao.listar(ana);
      bancos.remove(db);
      await db.close();
      return [
        for (final (:lancamento, :categoria) in lancamentos)
          (
            lancamento.dataLancamento,
            '${categoria.nome} ${lancamento.valor}',
            lancamento.descricao,
          ),
      ];
    }

    final primeiro = await gerados();
    expect(await gerados(), primeiro);
    expect(primeiro, hasLength(21));
    for (final (data, _, _) in primeiro) {
      expect(data.isBefore(DateTime(2026, 12)), isFalse);
      expect(data.isAfter(agora), isFalse);
    }
  });

  test('no dev, o cadastro não gera nada', () async {
    final (db, ana) = await cadastrar(demo: false);

    expect(await db.lancamentoDao.listar(ana), isEmpty);
    expect(await db.limiteDao.doMes(ana, DateTime(2026, 12)), isEmpty);
    expect(await db.alertaDao.doMes(ana, DateTime(2026, 12)), isEmpty);
  });
}
