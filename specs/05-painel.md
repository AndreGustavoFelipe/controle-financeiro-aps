# Spec 05 — Painel (saldo e totais do mês)

Cobre: RF22, RF23; RN04 (saldo até hoje; mês pela data). UC13 sem o gráfico.
Depende de: 03 (e 04 para mostrar os alertas, se estiver pronta). Decisões: D10 (item 13).
Gráfico (RF24), comparação (RF25) e evolução (RF26) ficam "em breve" (extra x4).

## Dados

Domínio (`domain/model/analise_gastos.dart`, puro, recebe valores simples — Decimal, DateTime, records):
`saldo(receitas, despesas)`; somas por tipo a partir de uma lista de (data, valor, tipo).

DAO `LancamentoDao`: `ate(usuarioId, data)` e `noPeriodo(usuarioId, de, ate)` com o tipo da categoria
(somas em Dart, §8).

Service `AnaliseService` (LancamentoDao, AlertaDao se existir, SessaoService, `agora`):
- `painel(competencia)`: saldo até hoje (RN04; independe do mês, D10.13), receitas e despesas do mês,
  quantidade de alertas do mês (só se a 04 estiver pronta).

Testes: saldo ignora data futura; totais do mês pela data; mês sem lançamento; virada de ano.

## Tela

- Aba Painel (`/painel`, primeira aba e nova rota inicial) — `PainelView` + VM: saldo atual; seletor de mês
  (‹ dezembro de 2026 ›, começa no mês do `agora`); receitas e despesas do mês; se houver alertas,
  "N alertas neste mês" → aba Orçamento; botão "Ver análise de gastos" → `/analise` (em breve).
  Sem lançamentos no mês: "Sem lançamentos neste mês".
- Troca a TelaEmBreve da aba Painel.

Testes de VM: troca de mês relê; saldo não muda com o mês.

## Pronto quando

analyze limpo, testes verdes. Conferência: painel vazio e com dados, troca de mês, claro/escuro, fonte 1,3×.
