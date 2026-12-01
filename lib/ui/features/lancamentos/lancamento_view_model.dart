import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/lancamento_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/consumo.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/domain/model/valor.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/formato.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

enum CampoLancamento { valor, categoria, descricao }

enum AcaoLancamento { salvar }

class LancamentoViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro, ComPendencias {
  LancamentoViewModel({
    required final LancamentoService servico,
    final DateTime Function()? agora,
  }) : _servico = servico {
    final hoje = (agora ?? DateTime.now)();
    _data = DateTime(hoje.year, hoje.month, hoje.day);
    salvar = ligar(Command0<bool>(_salvar));
  }

  static const tamanhoMaximoDaDescricao =
      LancamentoService.tamanhoMaximoDaDescricao;

  final LancamentoService _servico;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> salvar;

  Map<TipoLancamento, List<Categoria>> _categorias = const {};
  bool _pronto = false;
  bool get pronto => _pronto;

  TipoLancamento _tipo = TipoLancamento.despesa;
  TipoLancamento get tipo => _tipo;
  Decimal? _valor;
  bool _valorVazio = true;
  late DateTime _data;
  DateTime get data => _data;
  int? _categoriaId;
  int? get categoriaId => _categoriaId;
  String _descricao = '';

  String _mensagemDeSucesso = '';
  String get mensagemDeSucesso => _mensagemDeSucesso;

  List<Categoria> get categoriasDoTipo => _categorias[_tipo] ?? const [];

  void alterarTipo(final TipoLancamento valor) {
    if (valor == _tipo) return;
    _tipo = valor;
    _categoriaId = null;
    notifyListeners();
  }

  /// O texto que não vira número também chega nulo; [vazio] separa o campo
  /// apagado do valor digitado errado.
  void alterarValor(final Decimal? valor, {required final bool vazio}) {
    _valor = vazio ? null : valor;
    _valorVazio = vazio;
    notifyListeners();
  }

  void alterarData(final DateTime valor) {
    _data = DateTime(valor.year, valor.month, valor.day);
    notifyListeners();
  }

  void alterarCategoria(final int? valor) {
    _categoriaId = valor;
    notifyListeners();
  }

  void alterarDescricao(final String valor) {
    _descricao = valor;
    notifyListeners();
  }

  Future<void> ler() => rodarLeitura(() async {
    final categorias = await _servico.categoriasAtivas();
    if (descartado) return;
    _categorias = categorias;
    _pronto = true;
    notifyListeners();
  });

  @override
  List<Pendencia> conferir() {
    final valor = _valor;
    final descricao = _descricao.trim();
    return [
      if (valor == null && _valorVazio)
        const Pendencia(
          campo: CampoLancamento.valor,
          mensagem: 'Informe o valor',
          antesDaTentativa: AntesDaTentativa.oculta,
        )
      else if (valor == null)
        const Pendencia(
          campo: CampoLancamento.valor,
          mensagem: 'Valor inválido',
          explicacao: 'Use só números e vírgula, como 1.234,56.',
          solucoes: ['Confira os dígitos e a vírgula'],
        )
      else
        ?_pendenciaDoValor(valor),
      if (_pronto && categoriasDoTipo.isEmpty)
        Pendencia(
          campo: CampoLancamento.categoria,
          mensagem: 'Nenhuma categoria ativa neste tipo',
          explicacao:
              'Não há categoria de ${_tipo.rotulo.toLowerCase()} ativa '
              'para escolher.',
          solucoes: const ['Troque o tipo do lançamento'],
        )
      else if (_categoriaId == null)
        const Pendencia(
          campo: CampoLancamento.categoria,
          mensagem: 'Escolha a categoria',
          antesDaTentativa: AntesDaTentativa.oculta,
        ),
      if (descricao.length > tamanhoMaximoDaDescricao)
        Pendencia(
          campo: CampoLancamento.descricao,
          mensagem: 'Descrição longa demais',
          explicacao:
              'A descrição tem ${descricao.length} caracteres; o máximo é '
              '$tamanhoMaximoDaDescricao.',
          solucoes: const ['Resuma a descrição'],
        ),
    ];
  }

  Pendencia? _pendenciaDoValor(final Decimal valor) =>
      switch (problemaDoValor(valor)) {
        ProblemaDoValor.naoPositivo => const Pendencia(
          campo: CampoLancamento.valor,
          mensagem: 'Informe um valor maior que zero',
          antesDaTentativa: AntesDaTentativa.oculta,
        ),
        ProblemaDoValor.casasDemais => const Pendencia(
          campo: CampoLancamento.valor,
          mensagem: 'Use no máximo 2 casas decimais',
          solucoes: ['Arredonde para os centavos'],
        ),
        ProblemaDoValor.acimaDoMaximo => Pendencia(
          campo: CampoLancamento.valor,
          mensagem: 'Valor acima do máximo',
          explicacao: 'O maior valor aceito é ${formatarMoeda(valorMaximo)}.',
          solucoes: const ['Confira os dígitos do valor'],
        ),
        null => null,
      };

  Future<Result<bool>> _salvar() async {
    if (tentar(AcaoLancamento.salvar) != null) return const Result.ok(false);
    try {
      final registrado = await _servico.registrar(
        tipo: _tipo,
        categoriaId: _categoriaId!,
        valor: _valor!,
        data: _data,
        descricao: _descricao,
      );
      _mensagemDeSucesso = mensagemComAlertas(
        'Lançamento registrado.',
        registrado.alertas,
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(true);
  }
}
