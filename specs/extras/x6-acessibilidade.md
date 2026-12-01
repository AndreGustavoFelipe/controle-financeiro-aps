# Extra x6 — Acessibilidade medida (RNF10, RNF11)

Extra: só começa com o fluxo principal pronto e o semanal abaixo de 85% (specs/00-spec-pai.md §3).

Cobre: RNF10 (contraste 4,5:1), RNF11 (rótulos de acessibilidade).
Depende de: 07.

- Testes de widget das telas funcionais, em claro e escuro, com `meetsGuideline(textContrastGuideline)`,
  `labeledTapTargetGuideline` e `androidTapTargetGuideline`. Banco em memória, sessão e `agora` fixos,
  ambiente demo para ter conteúdo.
- O que falhar: corrigir pelo tema e pelos componentes canônicos, não com cor solta na tela (§9).
- Atualizar a seção 3.4.1 do docs/para-o-documento.md com esses testes.

Pronto quando: analyze limpo, testes verdes.
