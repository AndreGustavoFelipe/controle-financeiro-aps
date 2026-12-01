# Spec 02 — Conta e sessão

Cobre: RF01, RF02, RF03; RN03 (categorias padrão na criação da conta); RNF08 (aceite com data e hora,
cadastro sem aceite bloqueado). UC01, UC02. docs/dominio.md: tabelas usuario e categoria.
Depende de: 01. Decisões: D3 = A, D2(c), D10 (itens 1, 2, 3).

## Dados

Tabelas (schemaVersion 2, passo cria as duas; se a 01 já as antecipou, não sobe versão):
- `usuario` → `Usuarios` / `Usuario`: id, nome (1..120), email (1..150, único), senhaHash (1..255),
  consentimentoEm (dateTime).
- `categoria` → `Categorias` / `Categoria`: id, usuarioId (FK cascata), nome (1..60),
  tipo (`textEnum<TipoLancamento>`), ativa (padrão true). Único: {usuarioId, nome, tipo}.
  A tabela nasce aqui porque o cadastro cria as categorias padrão; as telas de categoria são da spec 03.

Domínio:
- `domain/enums/tipo_lancamento.dart`: receita ("Receita"), despesa ("Despesa").
- `domain/model/categorias_padrao.dart`: a lista da D10.1 (nome + tipo), pura.
- `domain/model/senha.dart`: `gerarHashDeSenha(senha, sal)` e `senhaConfere(senha, guardado)`, com crypto
  (sha256 iterado com sal; guardado como "sal$hash" em hex). Gerador de sal injetado (teste determinístico).

DAO:
- `UsuarioDao`: `inserir`, `porEmail`, `porId`.
- `CategoriaDao` (começa aqui; a 03 completa): `inserirVarias` (batch).

Platform:
- `data/platform/cofre_seguro.dart`: adaptador do flutter_secure_storage, única classe que conhece a chave.
  `Future<int?> lerUsuarioDaSessao()`, `gravarUsuarioDaSessao(int)`, `apagarSessao()`.

Services:
- `SessaoService` (ChangeNotifier global, singleton): `int? usuarioIdAtual`, `bool get autenticado`,
  `int get usuarioId` (lança falha "Sessão encerrada" se nulo), `carregar()` (no startup, do cofre),
  `iniciar(int id)`, `encerrar()`. Avisa depois de gravar no cofre.
- `ContaService` (recebe UsuarioDao, CategoriaDao, AppDatabase para transação, SessaoService, gerador de sal, `agora`):
  - `cadastrar({nome, email, senha, aceitouTermo})`: e-mail normalizado (D10.3); sem aceite → falha;
    e-mail já usado → `FalhaComMensagem` "Este e-mail já tem uma conta". Numa transação: insere usuário
    (consentimentoEm = agora) + categorias padrão. Depois do commit: `sessao.iniciar(id)`.
  - `entrar({email, senha})`: errado → `FalhaComMensagem` "E-mail ou senha incorretos". Certo → `sessao.iniciar`.
  - `sair()`: `sessao.encerrar()`.
- Uma classe de falha da conta que implementa `FalhaComMensagem`.

Testes de service: cadastro cria usuário + 13 categorias padrão numa transação; e-mail repetido falha e não
grava nada; sem aceite falha; consentimentoEm = agora; entrar certo/errado; e-mail com maiúsculas e espaços
encontra a conta; sair limpa a sessão (SharedPreferences/secure storage com mocks do flutter_test);
hash: mesma senha e sal → mesmo hash, sal diferente → hash diferente, conferência certa/errada.
Mocks: `FlutterSecureStorage.setMockInitialValues({})` e `SharedPreferences.setMockInitialValues({})`.

## Tela

- `ui/features/conta/cadastro_view.dart` + `cadastro_view_model.dart` (`/cadastro`):
  campos nome, e-mail, senha (oculta), caixa "Li e aceito o termo de consentimento" com link "Ler o termo"
  (bottom sheet com o texto da D10.2). Pendências: nome vazio, e-mail vazio (oculta), e-mail sem formato
  (bloqueia), senha vazia (oculta), nome > 120 / e-mail > 150 (bloqueia), sem aceite (oculta; mensagem
  "Aceite o termo para continuar"). Command `cadastrar` → ao Ok: vai para a rota inicial.
  Link "Já tenho conta" → `/entrar`.
- `ui/features/conta/entrar_view.dart` + `entrar_view_model.dart` (`/entrar`): e-mail, senha; Command `entrar`;
  erro pela regra padrão (`mostrarErro(mensagemDeErro)`). Link "Criar conta" → `/cadastro`.
- `ui/features/mais/mais_view.dart` + VM (`/mais`): por enquanto só "Sair" (RF03), com `mostrarConfirmacao`
  ("Sair da conta?") → Command `sair`. A 03 acrescenta os itens "em breve".
- Router: `refreshListenable` = SessaoService; `redirect`: sem sessão → `/entrar` (exceto `/entrar` e
  `/cadastro`); com sessão em `/entrar` ou `/cadastro` → rota inicial. Rota inicial provisória = `/mais`
  (a 03 muda para `/lancamentos`). Remover a rota `/` provisória da spec 01.
- main: `await getIt<SessaoService>().carregar()` antes do `runApp`.
- DI: UsuarioDao, CategoriaDao, CofreSeguro, SessaoService (singleton), ContaService, VMs (factory).

Testes de VM: VM do cadastro — marcas só depois da tentativa; sem aceite não grava; e-mail repetido mostra
a falha; sucesso inicia sessão. VM de entrar — certo/errado. VM de mais — sair encerra a sessão.

## Pronto quando

analyze limpo, testes verdes, travas verdes. Conferência: criar conta, sair, entrar de novo, e-mail errado,
termo abre, tema escuro.

## Fora do escopo

Recuperar senha, editar perfil, excluir conta (não estão nos RF).
