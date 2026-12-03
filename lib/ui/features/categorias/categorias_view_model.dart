import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/services/categoria_service.dart';
import 'package:controle_financeiro/domain/enums/tipo_lancamento.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/leitura_com_erro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';

class CategoriasViewModel extends ChangeNotifier
    with DescarteSeguro, LeituraComErro {
  CategoriasViewModel({required final CategoriaService servico})
    : _servico = servico {
    desativar = ligar(Command1<void, int>(_desativar));
  }

  final CategoriaService _servico;

  late final Command1<void, int> desativar;

  Map<TipoLancamento, List<Categoria>> _categorias = const {};
  bool _pronto = false;
  bool get pronto => _pronto;

  TipoLancamento _tipo = TipoLancamento.despesa;
  TipoLancamento get tipo => _tipo;

  List<Categoria> get categoriasDoTipo => _categorias[_tipo] ?? const [];

  List<Categoria> get ativasDoTipo =>
      categoriasDoTipo.where((final c) => c.ativa).toList();

  List<Categoria> get desativadasDoTipo =>
      categoriasDoTipo.where((final c) => !c.ativa).toList();

  void alterarTipo(final TipoLancamento valor) {
    if (valor == _tipo) return;
    _tipo = valor;
    notifyListeners();
  }

  Future<void> ler() => rodarLeitura(() async {
    final categorias = {
      for (final tipo in TipoLancamento.values)
        tipo: await _servico.listar(tipo: tipo),
    };
    if (descartado) return;
    _categorias = categorias;
    _pronto = true;
    notifyListeners();
  });

  Future<Result<void>> _desativar(final int id) async {
    try {
      await _servico.desativar(id);
    } on Exception catch (e) {
      return Result.error(e);
    }
    await ler();
    return const Result.ok(null);
  }
}
