# Extra x4 — Gráfico, comparação e evolução

Extra: só começa com o fluxo principal pronto e o semanal abaixo de 85% (specs/00-spec-pai.md §3). As rotas
já existem apontando para a TelaEmBreve; esta spec troca pela tela real.

Cobre: RF24, RF25, RF26; RN10 (variação e "sem base de comparação"). UC13 (gráfico), UC14.
Depende de: 05. Decisões: D2(a) (fl_chart; sem ele, desenhar com CustomPaint).

## Dados

Domínio (`domain/model/analise_gastos.dart`):
- `variacao(atual, anterior)` → Decimal com 1 casa, ou null quando anterior = 0 (RN10).
- `ultimosMeses(competencia, quantidade)` → da mais antiga para a atual.
- Agrupamentos por categoria e por mês a partir de (data, valor, tipo, categoriaId).

Service `AnaliseService`:
- `painel(competencia)` passa a trazer as despesas do mês por categoria (gráfico).
- `comparacao(competencia)` — RF25: por categoria de despesa com gasto em algum dos dois meses: atual,
  anterior, variação (ou "sem base").
- `evolucao(competencia)` — RF26: 6 meses (a atual e as 5 anteriores) com receitas e despesas.

Testes: variação (+25%, −50%, anterior zero → sem base, atual zero → −100%); evolução com meses vazios;
janeiro compara com dezembro.

## Telas

- Painel: gráfico de rosca das despesas do mês por categoria (cores do tema) com legenda em texto (categoria,
  valor, %).
- `/analise` — `AnaliseView` + VM: seletor de mês; comparação com o mês anterior (categoria, este mês, mês
  anterior, variação com seta/cor do tema; "Sem base de comparação"); evolução de 6 meses (barras agrupadas
  receitas x despesas + lista em texto).

Testes de VM: troca de mês relê; textos de "sem base".

## Pronto quando

analyze limpo, testes verdes. Conferência: gráfico em claro/escuro, comparação, evolução.
