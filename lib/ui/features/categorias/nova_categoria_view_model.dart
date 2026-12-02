import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/domain/model/nome_da_categoria.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';

enum CampoNovaCategoria { nome }

enum AcaoNovaCategoria { salvar }

class NovaCategoriaViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro, ComPendencias {
  NovaCategoriaViewModel({
    required final CategoriaService servico,
    final TipoLancamento? tipo,
  }) : _servico = servico,
       _tipo = tipo ?? TipoLancamento.despesa {
    salvar = ligar(Command0<bool>(_salvar));
  }

  static const tamanhoMaximoDoNome = tamanhoMaximoDoNomeDaCategoria;

  final CategoriaService _servico;

  /// Devolve se gravou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> salvar;

  Map<TipoLancamento, Map<String, Categoria>> _existentes = const {};
  bool _pronto = false;
  bool get pronto => _pronto;

  TipoLancamento _tipo;
  TipoLancamento get tipo => _tipo;
  String _nome = '';

  void alterarTipo(final TipoLancamento valor) {
    if (valor == _tipo) return;
    _tipo = valor;
    notifyListeners();
  }

  void alterarNome(final String valor) {
    _nome = valor;
    notifyListeners();
  }

  Future<void> ler() => rodarLeitura(() async {
    final existentes = {
      for (final tipo in TipoLancamento.values)
        tipo: {
          for (final categoria in await _servico.listar(tipo: tipo))
            chaveDoNomeDaCategoria(categoria.nome): categoria,
        },
    };
    if (descartado) return;
    _existentes = existentes;
    _pronto = true;
    notifyListeners();
  });

  @override
  List<Pendencia> conferir() {
    final nome = _nome.trim();
    final repetida = _existentes[_tipo]?[chaveDoNomeDaCategoria(nome)];
    return [
      if (nome.isEmpty)
        const Pendencia(
          campo: CampoNovaCategoria.nome,
          mensagem: 'Informe o nome',
          antesDaTentativa: AntesDaTentativa.oculta,
        )
      else if (nome.length > tamanhoMaximoDoNome)
        Pendencia(
          campo: CampoNovaCategoria.nome,
          mensagem: 'Nome longo demais',
          explicacao:
              'O nome tem ${nome.length} caracteres; o máximo é '
              '$tamanhoMaximoDoNome.',
          solucoes: const ['Resuma o nome'],
        )
      else if (repetida != null)
        Pendencia(
          campo: CampoNovaCategoria.nome,
          mensagem: 'Já existe com esse nome',
          explicacao:
              'Já existe a categoria de ${_tipo.rotulo.toLowerCase()} '
              '"${repetida.nome}"${repetida.ativa ? '' : ', desativada'}.',
          solucoes: const ['Use outro nome'],
        ),
    ];
  }

  Future<Result<bool>> _salvar() async {
    if (tentar(AcaoNovaCategoria.salvar) != null) return const Result.ok(false);
    try {
      await _servico.criar(nome: _nome, tipo: _tipo);
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(true);
  }
}
