import 'package:controle_financeiro/config/dependencies.dart';
import 'package:controle_financeiro/data/local/dao/ocorrencia_dao.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/ui/core/componentes.dart';
import 'package:controle_financeiro/ui/features/recorrencias/pendencias_view_model.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PendenciasView extends StatelessWidget {
  const PendenciasView({super.key});

  @override
  Widget build(final BuildContext context) =>
      ChangeNotifierProvider<PendenciasViewModel>(
        create: (_) => getIt<PendenciasViewModel>()..ler(),
        child: const _Corpo(),
      );
}

enum _Decisao { confirmar, ignorar }

class _Corpo extends StatelessWidget {
  const _Corpo();

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<PendenciasViewModel>();
    ouvirResultado(
      context,
      vm.confirmar,
      aoOk: (final confirmou) {
        if (confirmou) mostrarSucesso(context, vm.mensagemDeSucesso);
      },
    );
    ouvirResultado(
      context,
      vm.ignorar,
      aoOk: (_) => mostrarSucesso(context, 'Ocorrência ignorada.'),
    );
    final ocupado = vm.confirmar.running || vm.ignorar.running;
    return TelaBase(
      titulo: 'Pendências',
      child: ConteudoOuErro(
        pronto: vm.pronto,
        erro: vm.erroLeitura,
        aoTentarDeNovo: vm.ler,
        child: vm.pendentes.isEmpty
            ? Center(
                child: Text(
                  'Não há ocorrências a confirmar',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              )
            : ListView.separated(
                itemCount: vm.pendentes.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, final i) => _Item(
                  vm.pendentes[i],
                  aoTocar: ocupado
                      ? null
                      : () => _abrir(context, vm, vm.pendentes[i]),
                ),
              ),
      ),
    );
  }

  Future<void> _abrir(
    final BuildContext context,
    final PendenciasViewModel vm,
    final OcorrenciaComRecorrencia pendente,
  ) async {
    vm.escolher(pendente);
    final decisao = await showModalBottomSheet<_Decisao>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChangeNotifierProvider<PendenciasViewModel>.value(
        value: vm,
        child: const _Folha(),
      ),
    );
    switch (decisao) {
      case _Decisao.confirmar:
        await vm.confirmar.execute();
      case _Decisao.ignorar:
        await vm.ignorar.execute();
      case null:
    }
  }
}

class _Item extends StatelessWidget {
  const _Item(this.pendente, {required this.aoTocar});

  final OcorrenciaComRecorrencia pendente;
  final VoidCallback? aoTocar;

  @override
  Widget build(final BuildContext context) {
    final (:ocorrencia, :recorrencia, :categoria) = pendente;
    final receita = categoria.tipo == TipoLancamento.receita;
    return ListTile(
      title: Text(recorrencia.descricao),
      subtitle: Text(
        '${formatarData(ocorrencia.dataPrevista)} · ${categoria.nome}',
      ),
      trailing: Text(
        formatarMoeda(recorrencia.valor),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: receita ? context.cores.receita : context.cores.despesa,
        ),
      ),
      onTap: aoTocar,
    );
  }
}

class _Folha extends StatefulWidget {
  const _Folha();

  @override
  State<_Folha> createState() => _FolhaState();
}

class _FolhaState extends State<_Folha> {
  late final TextEditingController _valor;

  @override
  void initState() {
    super.initState();
    final valor = context.read<PendenciasViewModel>().valor;
    _valor = TextEditingController(
      text: valor == null ? '' : formatarValor(valor),
    );
  }

  @override
  void dispose() {
    _valor.dispose();
    super.dispose();
  }

  @override
  Widget build(final BuildContext context) {
    final vm = context.watch<PendenciasViewModel>();
    final data = vm.data;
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
              'Confirmar ocorrência',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Espacos.medio),
            CampoRotulado(
              rotulo: 'Valor',
              pendencia: vm.pendenciaDe(CampoOcorrencia.valor),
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
                  onTap: data == null ? null : () => _escolherData(vm, data),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(data == null ? '' : formatarData(data)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Espacos.medio),
            BotaoAcao(
              rotulo: 'Confirmar',
              bloqueio: vm.bloqueioDe(AcaoOcorrencia.confirmar),
              aoBloqueado: () => vm.tentar(AcaoOcorrencia.confirmar),
              onPressed: () => Navigator.of(context).pop(_Decisao.confirmar),
            ),
            const SizedBox(height: Espacos.pequeno),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(_Decisao.ignorar),
              child: const Text('Ignorar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _escolherData(
    final PendenciasViewModel vm,
    final DateTime atual,
  ) async {
    final escolhida = await showDatePicker(
      context: context,
      initialDate: atual,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (escolhida != null) vm.alterarData(escolhida);
  }
}
