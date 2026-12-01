import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/helper/tema.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

enum _Campo { valor }

Widget _tela({required final Widget child, final Widget? rodape}) =>
    MaterialApp(
      theme: temaClaro(),
      home: TelaBase(titulo: 'Teste', rodape: rodape, child: child),
    );

void main() {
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
}
