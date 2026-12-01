import 'package:controle_financeiro/data/platform/cofre_seguro.dart';
import 'package:controle_financeiro/data/services/falha_da_conta.dart';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

class SessaoService extends ChangeNotifier {
  SessaoService({required final CofreSeguro cofre}) : _cofre = cofre;

  static final Logger _log = Logger('SessaoService');

  final CofreSeguro _cofre;

  int? _usuarioIdAtual;
  int? get usuarioIdAtual => _usuarioIdAtual;
  bool get autenticado => _usuarioIdAtual != null;

  int get usuarioId =>
      _usuarioIdAtual ?? (throw const FalhaDaConta('Sessão encerrada'));

  Future<void> carregar() async {
    try {
      _usuarioIdAtual = await _cofre.lerUsuarioDaSessao();
    } on Exception catch (e, st) {
      // Cofre ilegível não pode travar a abertura: o usuário só entra de novo.
      _log.warning('não deu para ler a sessão do cofre', e, st);
      _usuarioIdAtual = null;
    }
    notifyListeners();
  }

  Future<void> iniciar(final int id) async {
    await _cofre.gravarUsuarioDaSessao(id);
    _usuarioIdAtual = id;
    notifyListeners();
  }

  Future<void> encerrar() async {
    await _cofre.apagarSessao();
    _usuarioIdAtual = null;
    notifyListeners();
  }
}
