import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/metas/meta_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MetaView extends StatelessWidget {
  const MetaView({required this.id, this.aportar = false, super.key});

  final int id;
  final bool aportar;

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<MetaViewModel>(
        create: (_) => getIt<MetaViewModel>(param1: id)..ler(),
        child: _Corpo(aportar: aportar),
      );
}

class _Corpo extends StatefulWidget {
  const _Corpo({required this.aportar});

  final bool aportar;

  @override
  State<_Corpo> createState() => _CorpoState();
}

class _CorpoState extends State<_Corpo> {
  late bool _aportarAoAbrir = widget.aportar;

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<MetaViewModel>();
    ouvirResultado(
      context,
      vm.registrarAporte,
      aoOk: (final registrou) {
        if (registrou) mostrarSucesso(context, 'Aporte registrado.');
      },
    );
    if (_aportarAoAbrir && vm.pronto) {
      _aportarAoAbrir = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _aportar(context, vm);
      });
    }
    return TelaBase(
      titulo: vm.meta?.titulo ?? 'Meta',
      rodape: BotaoAcao(
        rotulo: 'Registrar aporte',
        icone: Icons.add,
        ocupado: vm.registrarAporte.running,
        onPressed: vm.pronto ? () => _aportar(context, vm) : null,
      ),
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: const _Detalhe(),
      ),
    );
  }

  Future<void> _aportar(
    final BuildContext context,
    final MetaViewModel vm,
  ) async {
    vm.novoAporte();
    final registrar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider<MetaViewModel>.value(
        value: vm,
        child: const _Folha(),
      ),
    );
    if (registrar ?? false) await vm.registrarAporte.execute();
  }
}

class _Detalhe extends StatelessWidget {
  const _Detalhe();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<MetaViewModel>();
    final meta = vm.meta!;
    final prazo = meta.prazo;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: Espacos.medio),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Espacos.medio),
          child: CartaoSecao(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: ValorEmDestaque(
                        rotulo: 'Guardado',
                        valor: vm.acumulado,
                      ),
                    ),
                    const SizedBox(width: Espacos.pequeno),
                    Text(
                      formatarPercentual(vm.percentual),
                      style: context.tipografia.valorMedio,
                    ),
                  ],
                ),
                const SizedBox(height: Espacos.intermediario),
                BarraDeProgresso(
                  percentual: vm.percentual,
                  cor: context.cores.progressoOk,
                  rotulo: meta.titulo,
                ),
                const SizedBox(height: Espacos.pequeno),
                TextoSecundario('Meta de ${formatarMoeda(meta.valorAlvo)}'),
                const SizedBox(height: Espacos.intermediario),
                Wrap(
                  spacing: Espacos.medio,
                  runSpacing: Espacos.pequeno,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (vm.falta > Decimal.zero)
                      TextoSecundario(
                        'Faltam ${formatarMoeda(vm.falta)}',
                        icone: Icons.flag_outlined,
                      )
                    else
                      const Etiqueta(
                        texto: 'Meta atingida',
                        tom: Tom.receita,
                        icone: Icons.check_circle_outline,
                      ),
                    TextoSecundario(
                      prazo == null
                          ? 'Sem prazo'
                          : 'Prazo: ${formatarData(prazo)}',
                      icone: Icons.event_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(
            Espacos.medio,
            Espacos.grande,
            Espacos.medio,
            Espacos.pequeno,
          ),
          child: CabecalhoDeSecao(titulo: 'Aportes'),
        ),
        if (vm.aportes.isEmpty)
          const ItemDeLista(
            icone: Icons.savings_outlined,
            titulo: 'Nenhum aporte ainda',
            subtitulo: 'Cada valor guardado aparece aqui.',
          )
        else
          for (final aporte in vm.aportes)
            ItemDeLista(
              icone: Icons.savings_outlined,
              tom: Tom.marca,
              titulo: formatarData(aporte.dataAporte),
              fim: Text(
                formatarMoeda(aporte.valor),
                style: context.tipografia.valor,
              ),
            ),
      ],
    );
  }
}

class _Folha extends StatefulWidget {
  const _Folha();

  @override
  State<_Folha> createState() => _FolhaState();
}

class _FolhaState extends State<_Folha> {
  final _valor = TextEditingController();

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<MetaViewModel>();
    final tema = Theme.of(context);
    final meta = vm.meta;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Espacos.grande,
          0,
          Espacos.grande,
          Espacos.grande + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Registrar aporte', style: tema.textTheme.titleLarge),
            if (meta != null && vm.falta > Decimal.zero) ...[
              const SizedBox(height: Espacos.minimo),
              TextoSecundario(
                'Faltam ${formatarMoeda(vm.falta)} para ${meta.titulo}',
              ),
            ],
            const SizedBox(height: Espacos.grande),
            CampoRotulado(
              rotulo: 'Valor',
              pendencia: vm.pendenciaDe(CampoAporte.valor),
              child: CampoDecimal(
                controller: _valor,
                autofocus: true,
                aoMudar: (final valor) =>
                    vm.alterarValor(valor, vazio: _valor.text.trim().isEmpty),
              ),
            ),
            CampoRotulado(
              rotulo: 'Data',
              child: CampoDeData(data: vm.data, aoEscolher: vm.alterarData),
            ),
            const SizedBox(height: Espacos.pequeno),
            BotaoAcao(
              rotulo: 'Registrar',
              bloqueio: vm.bloqueioDe(AcaoAporte.registrar),
              aoBloqueado: () => vm.tentar(AcaoAporte.registrar),
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: Espacos.pequeno),
            OutlinedButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }
}
