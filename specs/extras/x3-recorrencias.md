# Extra x3 — Recorrências e pendências

Extra: só começa com o fluxo principal pronto e o semanal abaixo de 85% (specs/00-spec-pai.md §3). As rotas já existem apontando para a TelaEmBreve; esta spec troca pela tela real.

Cobre: RF12, RF13, RF14; RN01, RN02, RN07, RN08; UC07, UC08 (com «include» UC09).
docs/dominio.md: tabelas recorrencia e ocorrencia_recorrencia, expansão UC08.
Depende de: 03. Usa o OrcamentoService da 04 se ela estiver pronta; se o orçamento virou "em breve", a confirmação não chama `verificarLimites`. Decisões: D10 (itens 9, 10, 11).

## Dados

Tabelas (próximo schemaVersion livre, com o seu passo):
- `recorrencia` → `Recorrencias` / `Recorrencia`: id, usuarioId (FK cascata), categoriaId (FK), descricao (1..140),
  valor (Decimal), periodicidade (`textEnum<Periodicidade>`), dataInicio, ativa (padrão true).
- `ocorrencia_recorrencia` → `OcorrenciasRecorrencia` / `OcorrenciaRecorrencia`: id, recorrenciaId
  (FK cascata), dataPrevista, status (`textEnum<StatusOcorrencia>`, padrão pendente), lancamentoId
  (FK opcional, único). Único: {recorrenciaId, dataPrevista}.

Domínio (`domain/model/datas_previstas.dart`, puro): `datasPrevistas(inicio, periodicidade, ate)` — a cada
1, 6 ou 12 meses a partir do início, até `ate` inclusive (RN07); dia inexistente cai no último dia do mês
(D10.9), sempre contado do dia original (31/01 → 28/02 → 31/03). Enums `Periodicidade` (com `meses`) e
`StatusOcorrencia`.

DAO: `RecorrenciaDao` (`inserir`, `listar(usuarioId)` com categoria, `ativas(usuarioId)`, `encerrar`),
`OcorrenciaDao` (`inserirSeNaoExiste`, `pendentes(usuarioId)` com recorrência e categoria, ordem por data,
`porId`, `marcar(id, status, lancamentoId)`).

Service `RecorrenciaService` (DAOs, LancamentoDao, OrcamentoService, AppDatabase, SessaoService, `agora`):
- `cadastrar({categoriaId, descricao, valor, periodicidade, dataInicio})`: RN01, RN02 (como o lançamento).
- `encerrar(id)`: ativa = false; pendências já geradas ficam (D10.10).
- `pendentes()` — passo 2 do UC08: numa transação, gera para cada recorrência ativa as datas previstas até
  hoje que faltam (idempotente pelo único) e devolve as pendentes. Recorrência encerrada não gera (RN08).
- `confirmar(ocorrenciaId, {valor, data})` — passo 4: só pendente; RN01; numa transação: cria o lançamento
  (categoria da recorrência, descrição da recorrência — D10.11), marca confirmada com o lancamentoId,
  `verificarLimites` da competência se for despesa. Devolve os alertas novos.
- `ignorar(ocorrenciaId)` — A1: marca ignorada, sem lançamento (RN08).
- Uma transação só por operação (§8). Se reaproveitar código do LancamentoService, não abra transação
  aninhada sem necessidade; registre a escolha no system-design.

Testes: datasPrevistas (mensal, semestral, anual, dia 31, início no futuro → nenhuma, até = início → uma);
pendentes gera uma vez só (chamar duas vezes não duplica); encerrada não gera novas e mantém as antigas;
confirmar cria lançamento com valor/data ajustados e liga a ocorrência; confirmar duas vezes falha;
ignorar não cria lançamento; confirmar despesa gera alerta quando passa de 80% (se a 04 estiver pronta); isolamento entre usuários.

## Tela

- `/recorrencias` — lista (descrição, categoria, valor, periodicidade, início; marca "Encerrada");
  ação "Encerrar" com `mostrarConfirmacao` → Command1. Rodapé "Nova recorrência".
- `/recorrencias/nova` — tipo, categoria (ativas do tipo), descrição, valor, periodicidade (SegmentedButton),
  data de início. Pendências como no lançamento (+ descrição vazia, oculta; > 140, bloqueia).
- `/recorrencias/pendencias` — lista das pendentes (data prevista, descrição, valor previsto). Toque abre
  bottom sheet (função + StatefulWidget, §9) com valor e data editáveis (preenchidos com os previstos),
  botões "Confirmar" e "Ignorar". Confirmar → mensagem de sucesso (+ alertas); Ignorar → "Ocorrência ignorada.".
  Vazio: "Não há ocorrências a confirmar" (A2).
- Troca a TelaEmBreve de `/recorrencias`, `/recorrencias/nova` e `/recorrencias/pendencias`; no Mais, "Pendências" passa a mostrar a contagem (lida na abertura da tela Mais).

Testes de VM: confirmar com valor ajustado; ignorar; lista vazia; contagem no Mais.

## Pronto quando

analyze limpo, testes verdes. Conferência: criar mensal com início há 3 meses → 4 pendências; confirmar
ajustando valor; ignorar; encerrar; claro/escuro.

## Fora do escopo

Editar recorrência, notificação push.
