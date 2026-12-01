# Spec 03 — Lançamentos (registrar e histórico) e shell de abas

Cobre: RF06, RF09; RN01, RN02, RN04 (mês pela data). UC04 (sem o passo 5, que a 04 liga), UC06 sem filtros.
docs/dominio.md: tabela lancamento, expansão UC04.
Depende de: 02. Decisões: D10 (item 5), D11.
Editar, excluir e filtros (RF07, RF08, RF10, RF11) ficam "em breve" (extra x1).

## Dados

Tabela (schemaVersion 3): `lancamento` → `Lancamentos` / `Lancamento`: id, usuarioId (FK cascata),
categoriaId (FK, sem cascata), valor (Decimal), dataLancamento (dateTime, sem hora), descricao (max 140,
opcional). O tipo não é coluna: vem da categoria (A3).

DAO `LancamentoDao`:
- `typedef LancamentoComCategoria = ({Lancamento lancamento, Categoria categoria});`
- `inserir`, `listar(usuarioId)` com join na categoria, ordem: data desc, id desc.

DAO `CategoriaDao`: `listar(usuarioId, {TipoLancamento? tipo, bool apenasAtivas = false})`, ordenado por nome;
`porId(id, usuarioId)`.

Service `LancamentoService` (LancamentoDao, CategoriaDao, AppDatabase, SessaoService):
- `registrar({categoriaId, valor, data, descricao})` → record com o id. Regras: valor válido (RN01 + 2 casas +
  teto); categoria do usuário, ativa e do tipo escolhido (RN02) — `FalhaComMensagem` com frase de tela;
  data normalizada sem hora; descrição vazia → nula. Dentro de `transaction` (a 04 acrescenta a verificação
  de limites no mesmo bloco e estende o record com os alertas novos).
- `historico()`.

Testes: RN01 (zero, negativo, 3 casas); RN02 (categoria de outro usuário, inativa, tipo trocado); histórico em
ordem desc; isolamento entre usuários.

## Shell e rotas "em breve" (D11)

- StatefulShellRoute + NavigationBar com as 5 abas de uma vez: Painel, Lançamentos, Orçamento, Metas, Mais.
  Painel, Orçamento e Metas apontam para `TelaEmBreve` até as specs delas. Rota inicial: `/lancamentos`
  (a 05 muda para `/painel`).
- Todas as rotas do mapa (specs/00-spec-pai.md §6) passam a existir agora. As que ainda não têm tela real
  apontam para `TelaEmBreve(titulo)`: `/lancamentos/:id`, `/categorias`, `/categorias/nova`, `/recorrencias`,
  `/recorrencias/nova`, `/recorrencias/pendencias`, `/orcamento/limites`, `/metas/nova`, `/metas/:id`, `/analise`.
- Mais: Categorias, Recorrências, Pendências, Análise de gastos (todas para as rotas acima) e Sair (da 02).

## Telas

- `/lancamentos` — `LancamentosView` + VM (RF09): lista (data, categoria, descrição, valor com sinal e cor do
  tema por tipo). Vazio: "Nenhum lançamento". Toque no item → `/lancamentos/:id` (em breve).
  Rodapé: "Novo lançamento". Volta do formulário relê a lista.
- `/lancamentos/novo` — `LancamentoView` + VM (RF06): tipo (SegmentedButton Despesa | Receita; trocar limpa
  a categoria), valor (CampoDecimal), data (DatePicker, começa em hoje pelo `agora`; data futura é permitida,
  D10.5), categoria (só ativas do tipo), descrição opcional. A abertura lê as categorias.
  Pendências: valor vazio/≤ 0 (oculta), mais de 2 casas ou acima do teto (bloqueia), sem categoria (oculta),
  descrição > 140 (bloqueia), sem categoria ativa no tipo (bloqueia).
  Command `salvar` → Ok: `mostrarSucesso` "Lançamento registrado." e `fecharSeAtual`. Falha (A2 do UC04):
  os dados continuam preenchidos.
- DI e rotas.

Testes de VM: marcas só após a tentativa; troca de tipo limpa categoria; salvar grava; histórico relê.

## Pronto quando

analyze limpo, testes verdes. Conferência: registrar receita e despesa, histórico, abas e itens do Mais
abrem a tela "em breve", claro/escuro.
