import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/metas/meta_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:decimal/decimal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class MetaView extends StatelessWidget {
  const MetaView({required this.id, super.key});

  final int id;

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<MetaViewModel>(
        create: (_) => getIt<MetaViewModel>(param1: id)..ler(),
        child: const _Corpo(),
      );
}

class _Corpo extends StatelessWidget {
  const _Corpo();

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
    return TelaBase(
      titulo: vm.meta?.titulo ?? 'Meta',
      rodape: BotaoAcao(
        rotulo: 'Registrar aporte',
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
    final tema = Theme.of(context);
    final textos = tema.textTheme;
    final prazo = meta.prazo;
    return ListView(
      padding: const EdgeInsets.all(Espacos.medio),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Espacos.medio),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  formatarPercentual(vm.percentual),
                  style: context.tipografia.valorGrande,
                ),
                const SizedBox(height: Espacos.pequeno),
                BarraDeProgresso(
                  percentual: vm.percentual,
                  cor: context.cores.progressoOk,
                  rotulo: meta.titulo,
                ),
                const SizedBox(height: Espacos.pequeno),
                Text(
                  '${formatarMoeda(vm.acumulado)} de '
                  '${formatarMoeda(meta.valorAlvo)}',
                  style: textos.titleMedium,
                ),
                Text(
                  vm.falta > Decimal.zero
                      ? 'Faltam ${formatarMoeda(vm.falta)}'
                      : 'Meta atingida',
                  style: textos.bodyLarge,
                ),
                if (prazo != null)
                  Text(
                    'Prazo: ${formatarData(prazo)}',
                    style: textos.bodyMedium,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Espacos.grande),
        Text('Aportes', style: textos.titleMedium),
        const SizedBox(height: Espacos.pequeno),
        if (vm.aportes.isEmpty)
          Text(
            'Nenhum aporte ainda',
            style: textos.bodyMedium?.copyWith(
              color: tema.colorScheme.onSurfaceVariant,
            ),
          )
        else
          for (final aporte in vm.aportes)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(formatarData(aporte.dataAporte)),
              trailing: Text(
                formatarMoeda(aporte.valor),
                style: textos.titleMedium,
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
            Text(
              'Registrar aporte',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Espacos.medio),
            CampoRotulado(
              rotulo: 'Valor',
              pendencia: vm.pendenciaDe(CampoAporte.valor),
              child: CampoDecimal(
                controller: _valor,
                aoMudar: (final valor) =>
                    vm.alterarValor(valor, vazio: _valor.text.trim().isEmpty),
              ),
            ),
            CampoRotulado(
              rotulo: 'Data',
              child: Semantics(
                button: true,
                child: InkWell(
                  onTap: () => _escolherData(vm),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(formatarData(vm.data)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Espacos.medio),
            BotaoAcao(
              rotulo: 'Registrar',
              bloqueio: vm.bloqueioDe(AcaoAporte.registrar),
              aoBloqueado: () => vm.tentar(AcaoAporte.registrar),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _escolherData(final MetaViewModel vm) async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: vm.data,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) vm.alterarData(escolhida);
  }
}
