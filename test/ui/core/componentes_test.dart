import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

enum _Campo { valor }

Widget _tela({required final Widget child, final Widget? rodape}) =>
    MaterialApp(
      theme: temaClaro(),
      home: TelaBase(titulo: 'Teste', rodape: rodape, child: child),
    );

void main() {
  setUpAll(() => initializeDateFormatting('pt_BR'));

  testWidgets('o toque no botão apagado avisa a VM e rola até o campo', (
    final tester,
  ) async {
    const falta = Pendencia(campo: _Campo.valor, mensagem: 'Informe o valor');
    var tentou = false;
    await tester.pumpWidget(
      _tela(
        rodape: BotaoAcao(
          rotulo: 'Salvar',
          onPressed: () {},
          bloqueio: falta,
          aoBloqueado: () => tentou = true,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (var i = 0; i < 20; i++)
                Padding(
                  padding: const EdgeInsets.all(Espacos.grande),
                  child: Text('linha $i'),
                ),
              const CampoRotulado(
                rotulo: 'Valor',
                pendencia: falta,
                child: TextField(),
              ),
            ],
          ),
        ),
      ),
    );
    final alturaDaTela =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getTopLeft(find.text('Valor')).dy, greaterThan(alturaDaTela));

    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(tentou, isTrue);
    expect(tester.getTopLeft(find.text('Valor')).dy, lessThan(alturaDaTela));
  });

  testWidgets('o botão ocupado mostra o progresso e não aceita toque', (
    final tester,
  ) async {
    var tocou = false;
    await tester.pumpWidget(
      _tela(
        rodape: BotaoAcao(
          rotulo: 'Salvar',
          ocupado: true,
          onPressed: () => tocou = true,
        ),
        child: const SizedBox.shrink(),
      ),
    );

    await tester.tap(find.text('Salvar'));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tocou, isFalse);
  });

  testWidgets('o (?) da pendência abre a explicação e as soluções', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(
        child: const CampoRotulado(
          rotulo: 'Valor',
          pendencia: Pendencia(
            campo: _Campo.valor,
            mensagem: 'Passa do limite',
            explicacao: r'Já foram R$ 90,00 de R$ 100,00.',
            solucoes: ['Diminua o valor'],
            bloqueia: false,
          ),
          child: TextField(),
        ),
      ),
    );

    expect(find.text('Passa do limite'), findsOneWidget);
    await tester.tap(find.byTooltip('Entenda'));
    await tester.pumpAndSettle();

    expect(find.text(r'Já foram R$ 90,00 de R$ 100,00.'), findsOneWidget);
    expect(find.text('• Diminua o valor'), findsOneWidget);
  });

  testWidgets('ConteudoOuErro mostra o erro com "Tentar de novo"', (
    final tester,
  ) async {
    var tentou = false;
    await tester.pumpWidget(
      _tela(
        child: ConteudoOuErro(
          pronto: false,
          erro: 'Não foi possível concluir. Tente novamente.',
          aoTentarDeNovo: () => tentou = true,
          child: const Text('conteúdo'),
        ),
      ),
    );

    await tester.tap(find.text('Tentar de novo'));

    expect(tentou, isTrue);
    expect(find.text('conteúdo'), findsNothing);
  });

  testWidgets('mostrarConfirmacao devolve a escolha', (final tester) async {
    late BuildContext contexto;
    await tester.pumpWidget(
      _tela(
        child: Builder(
          builder: (final c) {
            contexto = c;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    final resposta = mostrarConfirmacao(
      contexto,
      titulo: 'Excluir?',
      mensagem: 'Não dá para desfazer.',
      rotuloConfirmar: 'Excluir',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(await resposta, isTrue);
  });

  testWidgets('o botão com ícone mostra o ícone antes do rótulo', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(
        rodape: BotaoAcao(
          rotulo: 'Novo lançamento',
          icone: Icons.add,
          onPressed: () {},
        ),
        child: const SizedBox.shrink(),
      ),
    );

    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(
      tester.getCenter(find.byIcon(Icons.add)).dx,
      lessThan(tester.getCenter(find.text('Novo lançamento')).dx),
    );
  });

  testWidgets('CampoDeData abre o calendário e devolve a data', (
    final tester,
  ) async {
    DateTime? escolhida;
    await tester.pumpWidget(
      _tela(
        child: CampoDeData(
          data: null,
          abrirEm: DateTime(2026, 12, 3),
          textoVazio: 'Sem prazo',
          aoEscolher: (final data) => escolhida = data,
        ),
      ),
    );
    expect(find.text('Sem prazo'), findsOneWidget);

    await tester.tap(find.byType(CampoDeData));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(escolhida, DateTime(2026, 12, 15));
  });

  testWidgets('CampoDeData sem data nem abrirEm não abre o calendário', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(child: CampoDeData(data: null, aoEscolher: (_) {})),
    );

    await tester.tap(find.byType(CampoDeData));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testWidgets('CampoDeData com aoLimpar mostra o X que limpa', (
    final tester,
  ) async {
    var limpou = false;
    await tester.pumpWidget(
      _tela(
        child: CampoDeData(
          data: DateTime(2026, 12, 3),
          aoEscolher: (_) {},
          aoLimpar: () => limpou = true,
          rotuloLimpar: 'Sem prazo',
        ),
      ),
    );
    expect(find.text('03/12/2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Sem prazo'));

    expect(limpou, isTrue);
  });

  testWidgets('SeletorDeTipo devolve o tipo tocado', (final tester) async {
    TipoLancamento? escolhido;
    await tester.pumpWidget(
      _tela(
        child: SeletorDeTipo(
          tipo: TipoLancamento.despesa,
          aoMudar: (final tipo) => escolhido = tipo,
        ),
      ),
    );

    await tester.tap(find.text('Receita'));

    expect(escolhido, TipoLancamento.receita);
  });

  testWidgets('SeletorDeTipo no plural mostra os rótulos no plural', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(
        child: SeletorDeTipo(
          tipo: TipoLancamento.receita,
          plural: true,
          aoMudar: (_) {},
        ),
      ),
    );

    expect(find.text('Despesas'), findsOneWidget);
    expect(find.text('Receitas'), findsOneWidget);
  });

  testWidgets('EstadoVazio chama a ação do botão', (final tester) async {
    var agiu = false;
    await tester.pumpWidget(
      _tela(
        child: EstadoVazio(
          icone: Icons.receipt_long_outlined,
          titulo: 'Nenhum lançamento',
          mensagem: 'Registre o primeiro gasto do mês.',
          rotuloDaAcao: 'Novo lançamento',
          aoAgir: () => agiu = true,
        ),
      ),
    );

    await tester.tap(find.text('Novo lançamento'));

    expect(agiu, isTrue);
  });

  testWidgets('ValorEmDestaque mostra o rótulo e o valor formatado', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(
        child: ValorEmDestaque(
          rotulo: 'Saldo do mês',
          valor: Decimal.parse('1234.5'),
          tom: Tom.receita,
          icone: Icons.south_west,
        ),
      ),
    );

    expect(find.text('Saldo do mês'), findsOneWidget);
    expect(find.text(r'R$ 1.234,50'), findsOneWidget);
  });

  testWidgets('ItemDeLista chama aoTocar', (final tester) async {
    var tocou = false;
    await tester.pumpWidget(
      _tela(
        child: ItemDeLista(
          titulo: 'Mercado',
          subtitulo: '03/12/2026',
          icone: Icons.north_east,
          tom: Tom.despesa,
          fim: const Etiqueta(texto: 'Desativada'),
          aoTocar: () => tocou = true,
        ),
      ),
    );

    await tester.tap(find.text('Mercado'));

    expect(tocou, isTrue);
    expect(find.text('Desativada'), findsOneWidget);
  });

  testWidgets('CampoDecimal repassa foco e ação do teclado e, em destaque, '
      'usa o estilo do valor', (final tester) async {
    final controle = TextEditingController();
    addTearDown(controle.dispose);
    await tester.pumpWidget(
      _tela(
        child: CampoDecimal(
          controller: controle,
          aoMudar: (_) {},
          destaque: true,
          autofocus: true,
          textInputAction: TextInputAction.next,
        ),
      ),
    );

    final campo = tester.widget<TextField>(find.byType(TextField));
    expect(campo.autofocus, isTrue);
    expect(campo.textInputAction, TextInputAction.next);
    final contexto = tester.element(find.byType(TextField));
    expect(
      Theme.of(contexto).textTheme.bodyLarge?.fontSize,
      contexto.tipografia.valorMedio.fontSize,
    );
  });

  testWidgets('ChipsDeCategoria marca a escolhida e devolve o id tocado', (
    final tester,
  ) async {
    int? escolhida;
    await tester.pumpWidget(
      _tela(
        child: ChipsDeCategoria(
          categorias: const [
            Categoria(
              id: 1,
              usuarioId: 1,
              nome: 'Mercado',
              tipo: TipoLancamento.despesa,
              ativa: true,
            ),
            Categoria(
              id: 2,
              usuarioId: 1,
              nome: 'Academia',
              tipo: TipoLancamento.despesa,
              ativa: false,
            ),
          ],
          escolhida: 1,
          aoEscolher: (final id) => escolhida = id,
        ),
      ),
    );

    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Mercado'))
          .selected,
      isTrue,
    );
    await tester.tap(find.text('Academia (desativada)'));

    expect(escolhida, 2);
  });

  testWidgets('ValorComSinal põe + na receita e - na despesa', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(
        child: Column(
          children: [
            ValorComSinal(
              valor: Decimal.parse('10'),
              tipo: TipoLancamento.receita,
            ),
            ValorComSinal(
              valor: Decimal.parse('10'),
              tipo: TipoLancamento.despesa,
            ),
          ],
        ),
      ),
    );

    expect(find.text(r'+R$ 10,00'), findsOneWidget);
    expect(find.text(r'-R$ 10,00'), findsOneWidget);
  });

  testWidgets('LinhaDeProgresso mostra o percentual só quando há', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(
        child: Column(
          children: [
            LinhaDeProgresso(
              titulo: const Text('Mercado'),
              percentual: Decimal.parse('80'),
              cor: Colors.green,
              rotulo: 'Mercado',
            ),
            const LinhaDeProgresso(
              titulo: Text('Lazer'),
              percentual: null,
              cor: Colors.green,
              rotulo: 'Lazer',
            ),
          ],
        ),
      ),
    );

    expect(find.text('80,0%'), findsOneWidget);
    expect(find.byType(BarraDeProgresso), findsNWidgets(2));
  });

  testWidgets('TextoSecundario e ItemDaLegenda mostram o texto', (
    final tester,
  ) async {
    await tester.pumpWidget(
      _tela(
        child: const Column(
          children: [
            TextoSecundario('Sem prazo', icone: Icons.event_outlined),
            ItemDaLegenda(cor: Colors.indigo, rotulo: 'Receitas'),
            ItemDaLegenda(
              cor: Colors.indigo,
              rotulo: 'Mercado',
              fim: Text(r'R$ 10,00'),
            ),
          ],
        ),
      ),
    );

    expect(find.text('Sem prazo'), findsOneWidget);
    expect(find.byIcon(Icons.event_outlined), findsOneWidget);
    expect(find.text('Receitas'), findsOneWidget);
    expect(find.text(r'R$ 10,00'), findsOneWidget);
  });
}
