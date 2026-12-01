# Spec 04 — Orçamento e alertas (esforço xhigh: `executor-forte`)

Cobre: RF15–RF18; RN05, RN06; liga o UC09 ao UC04 e ao UC10 (UC05 liga no extra x1; UC08 no extra x3). UC09, UC10, UC11.
docs/dominio.md: tabelas limite_orcamento e alerta.
Depende de: 03. Decisões: D9, D10 (itens 7, 8). Regra de corte: se na quinta 12h o semanal passar de 60%, esta spec não começa e o orçamento fica "em breve" (D5).

## Dados

Tabelas (schemaVersion 4):
- `limite_orcamento` → `LimitesOrcamento` / `LimiteOrcamento`: id, usuarioId (FK cascata), categoriaId (FK),
  competencia (1º dia do mês), limite (Decimal). Único: {usuarioId, categoriaId, competencia}.
- `alerta` → `Alertas` / `Alerta`: id, usuarioId (FK cascata), categoriaId (FK, opcional: nulo = total do mês),
  competencia, faixa (`FaixaAlertaConverter`, 80/100), geradoEm. Único: {usuarioId, competencia, categoriaId, faixa}.
  Atenção: no SQLite, NULL não colide em índice único; para o alerta do total, o service confere antes de inserir.

Domínio (`domain/model/consumo.dart`, puro):
- `percentualConsumido(gasto, limite)` → Decimal com 1 casa (limite zero → null).
- `faixasAtingidas(gasto, limite)` → {} | {oitenta} | {oitenta, cem} (D10.8).
- `domain/enums/faixa_alerta.dart` com `.rotulo` ("80% do limite", "Limite atingido").

DAO: `LimiteDao` (`doMes(usuarioId, competencia)`, `gravar` (insere ou atualiza pelo único), `remover`),
`AlertaDao` (`doMes`, `inserir`, `remover`). `LancamentoDao`: despesas do mês por categoria
(lista com valor e categoriaId; soma em Dart).

Service `OrcamentoService` (LimiteDao, AlertaDao, LancamentoDao, CategoriaDao, AppDatabase, SessaoService, `agora`):
- `verificarLimites(competencia)` — UC09. Roda dentro da transação de quem chama (só banco). Calcula o gasto
  de cada categoria com limite e o total (limite total = soma dos limites, RN05; gasto total conforme D9);
  insere o alerta de cada faixa atingida que ainda não existe (geradoEm = agora); remove o alerta de faixa que
  deixou de ser atingida, inclusive quando o limite some (RN06). Devolve os alertas novos.
- `definirLimites(competencia, Map<int, Decimal?> porCategoria)` — UC10: valor válido (RN01); vazio = remove
  (D10.7); só categorias de despesa do usuário. Numa transação: grava + `verificarLimites`. Devolve alertas novos.
- `acompanhamento(competencia)` — UC11: por categoria (nome, gasto, limite, percentual), total (gasto, limite,
  percentual), alertas do mês.
- Ligação com a 03: `LancamentoService.registrar` chama `verificarLimites` no mesmo bloco de transação e devolve
  também os alertas novos. (Editar e excluir ligam no extra x1.)

Testes de service (os de RN06 são os mais importantes): 79% sem alerta; 80% gera um; repetir despesa não duplica;
100% gera o segundo; aumentar o limite para o consumo cair a 70% remove os dois; remover o
limite remove; total do mês gera e remove igual (e não duplica com categoria nula); mês diferente não interfere;
definirLimites com valor inválido falha sem gravar.

## Tela

- Aba Orçamento (`/orcamento`) — `OrcamentoView` + VM (RF16–RF18): seletor de mês (‹ dezembro de 2026 ›,
  começa no mês do `agora`); cartão do total (gasto de limite, percentual, barra); lista por categoria com
  limite (barra com cor do tema por faixa: normal, aviso ≥ 80, estourado ≥ 100); seção "Alertas do mês"
  (texto: "Alimentação atingiu 80% do limite", "O total do mês atingiu o limite"). Sem limites:
  "Nenhum limite definido para este mês". Rodapé: "Definir limites" → `/orcamento/limites`.
- `/orcamento/limites` — `LimitesView` + VM (RF15): recebe a competência; lista as categorias de despesa
  ativas com CampoDecimal cada (preenchido com o limite atual); total somado na tela (RN05).
  Pendência por campo (`id` = categoriaId): valor ≤ 0 ou mais de 2 casas (bloqueia). Command `salvar` →
  Ok: `mostrarSucesso` ("Limites salvos." + alertas novos, se houver) e `fecharSeAtual`.
- Lançamento (03): ao salvar despesa que gera alerta, a mensagem de sucesso inclui o alerta
  ("Lançamento registrado. Alimentação atingiu 80% do limite.") — passo 6 do UC04.
- Troca a TelaEmBreve da aba Orçamento e de `/orcamento/limites`.

Testes de VM: troca de mês relê; limites gravam e somam; alerta aparece na mensagem do lançamento.

## Pronto quando

analyze limpo, testes verdes. Conferência: definir limites, lançar despesa até 80% e 100%, ver alertas,
aumentar o limite e ver sumir, trocar de mês, claro/escuro.

## Fora do escopo

Copiar limites do mês anterior, notificação push (o A3 exclui).
