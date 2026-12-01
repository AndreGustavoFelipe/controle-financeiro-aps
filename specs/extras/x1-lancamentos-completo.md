# Extra x1 — Editar, excluir e filtrar lançamentos

Extra: só começa com o fluxo principal pronto e o semanal abaixo de 85% (specs/00-spec-pai.md §3). As rotas
já existem apontando para a TelaEmBreve; esta spec troca pela tela real.

Cobre: RF07, RF08, RF10, RF11; RN01, RN02; UC05 (com «include» UC09 se a 04 estiver pronta), UC06 completo.
Depende de: 03. Decisões: D10 (itens 4, 6).

## Dados

DAO `LancamentoDao`: `atualizar`, `excluir(id, usuarioId)`, `porId(id, usuarioId)` (com categoria),
`listar(usuarioId, {DateTime? de, DateTime? ate, int? categoriaId})` com o filtro no `where` (§8).

Service `LancamentoService`:
- `editar(id, {...})`: mesmas regras do registrar; pode manter a categoria atual mesmo desativada (D10.6).
- `excluir(id)`.
- Se a 04 estiver pronta: editar e excluir chamam `verificarLimites` no mesmo bloco de transação para cada
  competência afetada (na edição que muda de mês, as duas); editar devolve os alertas novos.
- `historico({de, ate, categoriaId})`.

Testes: editar mantendo categoria desativada pode, trocando para desativada não pode; excluir; filtro por
período (bordas inclusivas), por categoria e os dois juntos; com a 04: excluir despesa que levou a 100% remove
os alertas; edição que troca o mês recalcula os dois.

## Telas

- `/lancamentos/:id` — o mesmo `LancamentoView` em modo edição: carrega o lançamento; categoria atual aparece
  mesmo desativada; Command `excluir` com `mostrarConfirmacao` ("Excluir este lançamento?") → Ok:
  `mostrarSucesso` e `fecharSeAtual`.
- `/lancamentos`: filtros na VM com debounce de 250 ms — período (DateRangePicker; chip com o período; limpar)
  e categoria (todas, inclusive desativadas). Vazio com filtro: "Nenhum lançamento neste filtro" (D10.4).

Testes de VM: editar carrega e grava; excluir; filtros aplicam após o debounce (relógio injetado ou fakeAsync).

## Pronto quando

analyze limpo, testes verdes. Conferência: editar, excluir com confirmação, filtros.
