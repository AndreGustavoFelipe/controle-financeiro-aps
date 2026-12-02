import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/meta_service.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/features/metas/nova_meta_view_model.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../apoio/conta.dart';
import '../../../apoio/lancamentos.dart';

void main() {
  late AppDatabase db;
  late MetaService servico;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    final conta = criarConta(db);
    servico = MetaService(dao: db.metaDao, sessao: conta.sessao);
    await cadastrarUsuario(conta, 'ana@exemplo.com');
  });
  tearDown(() => db.close());

  NovaMetaViewModel criarVm() =>
      NovaMetaViewModel(servico: servico, agora: () => agoraFixo);

  test('cria a meta com prazo', () async {
    final vm = criarVm()
      ..alterarTitulo('Reformar a cozinha')
      ..alterarValorAlvo(Decimal.fromInt(5000), vazio: false)
      ..alterarPrazo(DateTime(2027, 3, 31, 10));

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isTrue);
    final meta = (await servico.listar()).single.meta;
    expect(meta.titulo, 'Reformar a cozinha');
    expect(meta.valorAlvo, Decimal.fromInt(5000));
    expect(meta.prazo, DateTime(2027, 3, 31));
  });

  test('o prazo pode voltar a ficar vazio', () async {
    final vm = criarVm()
      ..alterarTitulo('Reserva')
      ..alterarValorAlvo(Decimal.fromInt(100), vazio: false)
      ..alterarPrazo(DateTime(2027, 1, 10))
      ..alterarPrazo(null);
    expect(vm.dataDoCalendario, DateTime(2026, 12, 1));

    await vm.salvar.execute();

    expect((await servico.listar()).single.meta.prazo, isNull);
  });

  test('vazios só acendem a marca no toque e nada grava', () async {
    final vm = criarVm();
    expect(vm.pendenciaDe(CampoMeta.titulo), isNull);
    expect(vm.pendenciaDe(CampoMeta.valorAlvo), isNull);
    expect(vm.bloqueioDe(AcaoMeta.salvar), isNotNull);

    await vm.salvar.execute();

    expect((vm.salvar.result! as Ok<bool>).value, isFalse);
    expect(vm.pendenciaDe(CampoMeta.titulo)?.mensagem, 'Informe o título');
    expect(vm.pendenciaDe(CampoMeta.valorAlvo)?.mensagem, 'Informe o valor');
    expect(await servico.listar(), isEmpty);
  });

  test('título acima de 100 e valor inválido bloqueiam na hora', () {
    final vm = criarVm()
      ..alterarTitulo('x' * 101)
      ..alterarValorAlvo(null, vazio: false);

    final titulo = vm.pendenciaDe(CampoMeta.titulo)!;
    expect(titulo.mensagem, 'Título longo demais');
    expect(titulo.bloqueia, isTrue);
    expect(titulo.antesDaTentativa, AntesDaTentativa.bloqueia);
    expect(vm.pendenciaDe(CampoMeta.valorAlvo)?.mensagem, 'Valor inválido');

    vm.alterarValorAlvo(Decimal.parse('10.555'), vazio: false);
    expect(
      vm.pendenciaDe(CampoMeta.valorAlvo)?.mensagem,
      'Use no máximo 2 casas decimais',
    );
  });
}
