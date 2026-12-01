# Extra x2 — Categorias

Extra: só começa com o fluxo principal pronto e o semanal abaixo de 85% (specs/00-spec-pai.md §3). As rotas já existem apontando para a TelaEmBreve; esta spec troca pela tela real.

Cobre: RF04, RF05; RN02 (base para lançamentos), RN03 (não excluir, só desativar; desativada continua nos
registros). UC03. docs/dominio.md: tabela categoria.
Depende de: 03 (shell). Decisões: D10.

## Dados

Sem tabela nova (a categoria nasceu na 02).

DAO `CategoriaDao` (completar):
- `listar(usuarioId, {TipoLancamento? tipo, bool apenasAtivas = false})`, ordenado por nome.
- `porId(id, usuarioId)`, `inserir`, `desativar(id, usuarioId)`.

Service `CategoriaService` (CategoriaDao, SessaoService):
- `criar({nome, tipo})`: nome sem espaços nas pontas; repetido (mesmo nome e tipo, ignorando maiúsculas)
  → `FalhaComMensagem` "Já existe uma categoria com esse nome". (A VM já barra antes; o service é a defesa.)
- `desativar(id)`: só do usuário; já desativada não é erro.
- `listar(...)` repassa ao DAO com o usuário da sessão.

Testes: criar; repetido falha (inclusive "alimentação" x "Alimentação"); mesmo nome em tipos diferentes
pode; desativar; listar só ativas; usuário A não vê nem desativa categoria do usuário B.

## Tela

- `/categorias` — `CategoriasView` + VM: alternância Despesas | Receitas (SegmentedButton); lista por nome;
  desativada aparece com a marca "Desativada" e sem ação; ativa tem ação "Desativar" com `mostrarConfirmacao`
  ("Desativar a categoria X? Ela continua nos lançamentos já feitos.") → Command1 `desativar`.
  Rodapé: "Nova categoria" → `/categorias/nova`. Volta recarrega a lista.
- `/categorias/nova` — `NovaCategoriaView` + VM: tipo (SegmentedButton, começa no tipo da lista de origem),
  nome. A leitura de abertura traz os nomes existentes; pendências: nome vazio (oculta), > 60 (bloqueia),
  repetido no tipo (bloqueia, "Já existe com esse nome"). Command `salvar` → Ok: `mostrarSucesso` e
  `fecharSeAtual`.
- Troca a TelaEmBreve de `/categorias` e `/categorias/nova`.
- DI e rotas.

Testes de VM: pendência de nome repetido aparece na hora; vazio só depois da tentativa; salvar grava;
desativar chama o service e recarrega.

## Pronto quando

analyze limpo, testes verdes. Conferência: listar padrão, criar, repetida barrada, desativar com confirmação,
claro/escuro.

## Fora do escopo

Excluir, renomear, reativar categoria (não estão nos RF).
