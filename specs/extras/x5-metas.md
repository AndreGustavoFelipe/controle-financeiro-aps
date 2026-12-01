# Extra x5 — Metas financeiras

Extra: só começa com o fluxo principal pronto e o semanal abaixo de 85% (specs/00-spec-pai.md §3). As rotas já existem apontando para a TelaEmBreve; esta spec troca pela tela real.

Cobre: RF19, RF20, RF21; RN01, RN09 (progresso = soma dos aportes ÷ valor-alvo; aporte não mexe no saldo).
UC12. docs/dominio.md: tabelas meta_financeira e aporte_meta.
Depende de: 03 (shell). Decisões: D10 (item 12).

## Dados

Tabelas (próximo schemaVersion livre, com o seu passo):
- `meta_financeira` → `MetasFinanceiras` / `MetaFinanceira`: id, usuarioId (FK cascata), titulo (1..100),
  valorAlvo (Decimal), prazo (opcional).
- `aporte_meta` → `AportesMeta` / `AporteMeta`: id, metaId (FK cascata), valor (Decimal), dataAporte.

Domínio (`domain/model/progresso_meta.dart`, puro): `progressoDaMeta(somaAportes, valorAlvo)` → percentual com
1 casa (pode passar de 100, D10.12); `faltaParaMeta` (nunca negativo).

DAO `MetaDao`: `inserir`, `listar(usuarioId)`, `porId`, `inserirAporte`, `aportes(metaId)` (data desc).

Service `MetaService` (MetaDao, SessaoService, `agora`):
- `criar({titulo, valorAlvo, prazo})`: RN01.
- `registrarAporte(metaId, {valor, data})`: RN01; meta do usuário.
- `listar()` → cada meta com acumulado (soma em Dart) e percentual.
- `detalhe(metaId)` → meta, acumulado, percentual, aportes.

Testes: RN01 em meta e aporte; progresso (0, 50, 100, 120); aporte em meta de outro usuário falha;
aporte não aparece em lançamentos nem muda o saldo (confira que nenhum lançamento é criado).

## Tela

- Aba Metas (`/metas`): cartões (título, acumulado de alvo, percentual, barra, prazo se houver). Vazio:
  "Nenhuma meta ainda". Rodapé "Nova meta". Toque → `/metas/:id`.
- `/metas/nova`: título, valor-alvo, prazo opcional (DatePicker com "Sem prazo"). Pendências: título vazio
  (oculta), > 100 (bloqueia), valor como os demais.
- `/metas/:id`: progresso, quanto falta, lista de aportes (data, valor). Rodapé "Registrar aporte" → bottom
  sheet (valor, data = hoje) → Command → sucesso e relê.
- Troca a TelaEmBreve da aba Metas, de `/metas/nova` e de `/metas/:id`.

Testes de VM: criar; aporte relê o progresso; marcas.

## Pronto quando

analyze limpo, testes verdes. Conferência: criar meta com e sem prazo, aportar, passar de 100%, claro/escuro.

## Fora do escopo

Editar/excluir meta ou aporte (não estão nos RF).
