import 'package:controle_financeiro/data/services/conta_service.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';

enum CampoEntrar { email, senha }

enum AcaoEntrar { entrar }

class EntrarViewModel extends ChangeNotifier
    with DescarteSeguro, ComPendencias {
  EntrarViewModel({required final ContaService servico}) : _servico = servico {
    entrar = ligar(Command0<bool>(_entrar));
  }

  final ContaService _servico;

  /// Devolve se entrou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> entrar;

  String _email = '';
  String _senha = '';

  void alterarEmail(final String valor) {
    _email = valor;
    notifyListeners();
  }

  void alterarSenha(final String valor) {
    _senha = valor;
    notifyListeners();
  }

  @override
  List<Pendencia> conferir() => [
    if (_email.trim().isEmpty)
      const Pendencia(
        campo: CampoEntrar.email,
        mensagem: 'Informe o e-mail',
        antesDaTentativa: AntesDaTentativa.oculta,
      ),
    if (_senha.isEmpty)
      const Pendencia(
        campo: CampoEntrar.senha,
        mensagem: 'Informe a senha',
        antesDaTentativa: AntesDaTentativa.oculta,
      ),
  ];

  Future<Result<bool>> _entrar() async {
    if (tentar(AcaoEntrar.entrar) != null) return const Result.ok(false);
    try {
      await _servico.entrar(email: _email, senha: _senha);
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(true);
  }
}
