import 'package:controle_financeiro/data/local/app_database.dart';
import 'package:controle_financeiro/data/local/dao/categoria_dao.dart';
import 'package:controle_financeiro/data/local/dao/usuario_dao.dart';
import 'package:controle_financeiro/data/services/dados_exemplo_service.dart';
import 'package:controle_financeiro/data/services/falha_da_conta.dart';
import 'package:controle_financeiro/data/services/sessao_service.dart';
import 'package:controle_financeiro/domain/model/categorias_padrao.dart';
import 'package:controle_financeiro/domain/model/email.dart';
import 'package:controle_financeiro/domain/model/senha.dart';

class ContaService {
  ContaService({
    required final AppDatabase db,
    required final UsuarioDao usuarios,
    required final CategoriaDao categorias,
    required final SessaoService sessao,
    final DadosExemploService? dadosExemplo,
    final String Function()? gerarSal,
    final DateTime Function()? agora,
  }) : _db = db,
       _usuarios = usuarios,
       _categorias = categorias,
       _sessao = sessao,
       _dadosExemplo = dadosExemplo,
       _gerarSal = gerarSal ?? gerarSalAleatorio,
       _agora = agora ?? DateTime.now;

  final AppDatabase _db;
  final UsuarioDao _usuarios;
  final CategoriaDao _categorias;
  final SessaoService _sessao;
  final DadosExemploService? _dadosExemplo;
  final String Function() _gerarSal;
  final DateTime Function() _agora;

  Future<void> cadastrar({
    required final String nome,
    required final String email,
    required final String senha,
    required final bool aceitouTermo,
  }) async {
    if (!aceitouTermo) {
      throw const FalhaDaConta('Aceite o termo para continuar');
    }
    final emailNormalizado = normalizarEmail(email);
    final senhaHash = gerarHashDeSenha(senha, _gerarSal());
    final id = await _db.transaction(() async {
      if (await _usuarios.porEmail(emailNormalizado) != null) {
        throw const FalhaDaConta('Este e-mail já tem uma conta');
      }
      final id = await _usuarios.inserir(
        UsuariosCompanion.insert(
          nome: nome.trim(),
          email: emailNormalizado,
          senhaHash: senhaHash,
          consentimentoEm: _agora(),
        ),
      );
      await _categorias.inserirVarias([
        for (final categoria in categoriasPadrao)
          CategoriasCompanion.insert(
            usuarioId: id,
            nome: categoria.nome,
            tipo: categoria.tipo,
          ),
      ]);
      await _dadosExemplo?.gerarPara(id);
      return id;
    });
    await _sessao.iniciar(id);
  }

  Future<void> entrar({
    required final String email,
    required final String senha,
  }) async {
    final usuario = await _usuarios.porEmail(normalizarEmail(email));
    if (usuario == null || !senhaConfere(senha, usuario.senhaHash)) {
      throw const FalhaDaConta('E-mail ou senha incorretos');
    }
    await _sessao.iniciar(usuario.id);
  }

  Future<void> sair() => _sessao.encerrar();
}
