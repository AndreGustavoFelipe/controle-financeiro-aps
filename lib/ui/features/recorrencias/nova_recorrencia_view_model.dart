import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/recorrencia_service.dart';
import 'package:controle_financeiro/domain/enums/periodicidade.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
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

enum CampoRecorrencia { valor, categoria, descricao }

enum AcaoRecorrencia { salvar }

/// O texto que não vira número também chega nulo; [vazio] separa o campo
/// apagado do valor digitado errado.
Pendencia? pendenciaDoValor(
  final Enum campo,
  final Decimal? valor, {
  required final bool vazio,
}) {
  if (valor == null) {
    return vazio
        ? Pendencia(
            campo: campo,
            mensagem: 'Informe o valor',
            antesDaTentativa: AntesDaTentativa.oculta,
          )
        : Pendencia(
            campo: campo,
            mensagem: 'Valor inválido',
            explicacao: 'Use só números e vírgula, como 1.234,56.',
            solucoes: const ['Confira os dígitos e a vírgula'],
          );
  }
  return switch (problemaDoValor(valor)) {
    ProblemaDoValor.naoPositivo => Pendencia(
      campo: campo,
      mensagem: 'Informe um valor maior que zero',
      antesDaTentativa: AntesDaTentativa.oculta,
    ),
    ProblemaDoValor.casasDemais => Pendencia(
      campo: campo,
      mensagem: 'Use no máximo 2 casas decimais',
      solucoes: const ['Arredonde para os centavos'],
    ),
    ProblemaDoValor.acimaDoMaximo => Pendencia(
      campo: campo,
      mensagem: 'Valor acima do máximo',
      explicacao: 'O maior valor aceito é ${formatarMoeda(valorMaximo)}.',
      solucoes: const ['Confira os dígitos do valor'],
    ),
    null => null,
  };
}

class NovaRecorrenciaViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro, ComPendencias {
  NovaRecorrenciaViewModel({
    required final RecorrenciaService servico,
    final DateTime Function()? agora,
  }) : _servico = servico {
    final hoje = (agora ?? DateTime.now)();
    _dataInicio = DateTime(hoje.year, hoje.month, hoje.day);
    salvar = ligar(Command0<bool>(_salvar));
  }

  static const tamanhoMaximoDaDescricao =
      RecorrenciaService.tamanhoMaximoDaDescricao;

  final RecorrenciaService _servico;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> salvar;

  Map<TipoLancamento, List<Categoria>> _categorias = const {};
  bool _pronto = false;
  bool get pronto => _pronto;

  TipoLancamento _tipo = TipoLancamento.despesa;
  TipoLancamento get tipo => _tipo;
  int? _categoriaId;
  int? get categoriaId => _categoriaId;
  String _descricao = '';
  Decimal? _valor;
  bool _valorVazio = true;
  Periodicidade _periodicidade = Periodicidade.mensal;
  Periodicidade get periodicidade => _periodicidade;
  late DateTime _dataInicio;
  DateTime get dataInicio => _dataInicio;

  List<Categoria> get categoriasDoTipo => _categorias[_tipo] ?? const [];

  void alterarTipo(final TipoLancamento valor) {
    if (valor == _tipo) return;
    _tipo = valor;
    _categoriaId = null;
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

  void alterarValor(final Decimal? valor, {required final bool vazio}) {
    _valor = vazio ? null : valor;
    _valorVazio = vazio;
    notifyListeners();
  }

  void alterarPeriodicidade(final Periodicidade valor) {
    _periodicidade = valor;
    notifyListeners();
  }

  void alterarDataInicio(final DateTime valor) {
    _dataInicio = DateTime(valor.year, valor.month, valor.day);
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
    final descricao = _descricao.trim();
    return [
      ?pendenciaDoValor(CampoRecorrencia.valor, _valor, vazio: _valorVazio),
      if (_pronto && categoriasDoTipo.isEmpty)
        Pendencia(
          campo: CampoRecorrencia.categoria,
          mensagem: 'Nenhuma categoria ativa neste tipo',
          explicacao:
              'Não há categoria de ${_tipo.rotulo.toLowerCase()} ativa '
              'para escolher.',
          solucoes: const ['Troque o tipo da recorrência'],
        )
      else if (_categoriaId == null)
        const Pendencia(
          campo: CampoRecorrencia.categoria,
          mensagem: 'Escolha a categoria',
          antesDaTentativa: AntesDaTentativa.oculta,
        ),
      if (descricao.isEmpty)
        const Pendencia(
          campo: CampoRecorrencia.descricao,
          mensagem: 'Informe a descrição',
          antesDaTentativa: AntesDaTentativa.oculta,
        )
      else if (descricao.length > tamanhoMaximoDaDescricao)
        Pendencia(
          campo: CampoRecorrencia.descricao,
          mensagem: 'Descrição longa demais',
          explicacao:
              'A descrição tem ${descricao.length} caracteres; o máximo é '
              '$tamanhoMaximoDaDescricao.',
          solucoes: const ['Resuma a descrição'],
        ),
    ];
  }

  Future<Result<bool>> _salvar() async {
    if (tentar(AcaoRecorrencia.salvar) != null) return const Result.ok(false);
    try {
      await _servico.cadastrar(
        tipo: _tipo,
        categoriaId: _categoriaId!,
        descricao: _descricao,
        valor: _valor!,
        periodicidade: _periodicidade,
        dataInicio: _dataInicio,
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(true);
  }
}
