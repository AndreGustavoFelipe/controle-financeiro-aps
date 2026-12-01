import 'package:controle_financeiro/data/services/conta_service.dart';
import 'package:controle_financeiro/domain/model/email.dart';
import 'package:controle_financeiro/domain/model/pendencia.dart';
import 'package:controle_financeiro/utils/com_pendencias.dart';
import 'package:controle_financeiro/utils/command.dart';
import 'package:controle_financeiro/utils/descarte_seguro.dart';
import 'package:controle_financeiro/utils/result.dart';
import 'package:flutter/foundation.dart';

enum CampoCadastro { nome, email, senha, termo }

enum AcaoCadastro { cadastrar }

class CadastroViewModel extends ChangeNotifier
    with DescarteSeguro, ComPendencias {
  CadastroViewModel({required final ContaService servico})
    : _servico = servico {
    cadastrar = ligar(Command0<bool>(_cadastrar));
  }

  static const tamanhoMaximoDoNome = 120;
  static const tamanhoMaximoDoEmail = 150;

  final ContaService _servico;

  /// Devolve se cadastrou: com bloqueio, Ok(false) e a marca acende.
  late final Command0<bool> cadastrar;

  String _nome = '';
  String _email = '';
  String _senha = '';
  bool _aceitouTermo = false;
  bool get aceitouTermo => _aceitouTermo;

  void alterarNome(final String valor) {
    _nome = valor;
    notifyListeners();
  }

  void alterarEmail(final String valor) {
    _email = valor;
    notifyListeners();
  }

  void alterarSenha(final String valor) {
    _senha = valor;
    notifyListeners();
  }

  void alterarAceite(final bool valor) {
    _aceitouTermo = valor;
    notifyListeners();
  }

  @override
  List<Pendencia> conferir() {
    final nome = _nome.trim();
    final email = normalizarEmail(_email);
    return [
      if (nome.isEmpty)
        const Pendencia(
          campo: CampoCadastro.nome,
          mensagem: 'Informe o nome',
          antesDaTentativa: AntesDaTentativa.oculta,
        )
      else if (nome.length > tamanhoMaximoDoNome)
        Pendencia(
          campo: CampoCadastro.nome,
          mensagem: 'Nome longo demais',
          explicacao:
              'O nome tem ${nome.length} caracteres; o máximo é '
              '$tamanhoMaximoDoNome.',
          solucoes: const ['Abrevie o nome'],
        ),
      if (email.isEmpty)
        const Pendencia(
          campo: CampoCadastro.email,
          mensagem: 'Informe o e-mail',
          antesDaTentativa: AntesDaTentativa.oculta,
        )
      else if (email.length > tamanhoMaximoDoEmail)
        Pendencia(
          campo: CampoCadastro.email,
          mensagem: 'E-mail longo demais',
          explicacao:
              'O e-mail tem ${email.length} caracteres; o máximo é '
              '$tamanhoMaximoDoEmail.',
          solucoes: const ['Use outro e-mail'],
        )
      else if (!emailTemFormato(email))
        const Pendencia(
          campo: CampoCadastro.email,
          mensagem: 'Confira o formato do e-mail',
          explicacao: 'O e-mail precisa ser como nome@exemplo.com.',
        ),
      if (_senha.isEmpty)
        const Pendencia(
          campo: CampoCadastro.senha,
          mensagem: 'Informe a senha',
          antesDaTentativa: AntesDaTentativa.oculta,
        ),
      if (!_aceitouTermo)
        const Pendencia(
          campo: CampoCadastro.termo,
          mensagem: 'Aceite o termo para continuar',
          antesDaTentativa: AntesDaTentativa.oculta,
        ),
    ];
  }

  Future<Result<bool>> _cadastrar() async {
    if (tentar(AcaoCadastro.cadastrar) != null) return const Result.ok(false);
    try {
      await _servico.cadastrar(
        nome: _nome,
        email: _email,
        senha: _senha,
        aceitouTermo: _aceitouTermo,
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
    return const Result.ok(true);
  }
}
