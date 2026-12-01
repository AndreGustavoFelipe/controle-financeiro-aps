# Spec pai — App de Controle Financeiro (Flutter)

Quem lê: a sessão pai (a conversa principal do Claude Code). As filhas recebem só a spec delas.

## 1. Objetivo e prazo

Implementar o protótipo do "Aplicativo de Controle Financeiro Pessoal com Análise de Gastos" (APS, UNIFEBE)
em Dart + Flutter, seguindo docs/arquitetura.md à risca, com os requisitos de docs/dominio.md.

- Prazo: sábado 05/12/2026, início da tarde. Conta Pro: o limite semanal é pouco e manda no plano (§3).
- Não precisa estar 100%: um fluxo principal funcionando de ponta a ponta; as outras telas existem e mostram
  "Será implementada em breve." (D5, D11). Sobrando limite, segue nos extras (specs/extras).

Fontes, em ordem de autoridade:
1. docs/arquitetura.md — a lei. Nada foge dela sem o André decidir (ops/DECISOES.md).
2. ops/DECISOES.md — o que o André decidiu. Decisão sem resposta = spec bloqueada.
3. docs/dominio.md — RF, RNF, RN, UC e dicionário de dados do documento A3 (texto literal).
4. Esta spec, as specs 01..07 e os extras.
5. docs/APS_Controle_Financeiro_A3.docx — o documento inteiro, só para consulta.

## 2. Papel da sessão pai

- Orquestra. Não escreve código de feature: abre filhas e confere o resultado.
- Contexto enxuto: depois de cada commit, retome só pelo ops/ESTADO.md; não releia esta spec inteira nem
  arquivos de código sem motivo.
- Única que faz commit, atualiza ops/ESTADO.md e ops/CONFERENCIA.md e fala com o André.
- Modelos (D8): pai em Opus 5.5 esforço medium; `executor` em Opus high; `executor-forte` em Opus xhigh
  (specs 01 e 04); `revisor` em Sonnet.

## 3. Plano

Fluxo principal (D5): conta → registrar lançamento → histórico → limites por categoria com alertas de 80% e
100% → painel com saldo e totais do mês.

| Spec | Conteúdo | RF | Filha | Marco |
|---|---|---|---|---|
| 01-base | base da §13.2 + TelaEmBreve | — | executor-forte + revisor | terça/quarta |
| 02-conta | cadastro, entrar, sair, sessão, categorias padrão | RF01–RF03 | executor | quarta |
| 03-lancamentos | registrar, histórico, shell com 5 abas, rotas "em breve" | RF06, RF09 | executor | quarta |
| 04-orcamento | limites, acompanhamento, alertas (UC09) | RF15–RF18 | executor-forte | quinta |
| 05-painel | saldo e totais do mês | RF22–RF23 | executor | quinta |
| 06-dados-exemplo | demo mínimo para os prints | — | executor | sexta |
| 07-fechamento | pontas soltas, varredura, material do documento | — | executor + revisor | sexta |

Extras, nesta ordem, só com o fluxo principal pronto (07 PRONTA) e o semanal abaixo de 85%:
x1 editar/excluir/filtros (RF07, RF08, RF10, RF11) → x2 categorias (RF04, RF05) → x3 recorrências
(RF12–RF14) → x4 gráfico, comparação e evolução (RF24–RF26) → x5 metas (RF19–RF21) → x6 acessibilidade.
Depois de cada extra, rode de novo a parte 3 da 07 (para-o-documento) numa filha curta.

Regras de orçamento (D12; antes de abrir cada filha: leia o uso pelo app (get_usage), grave com `F:/dev/python/python.exe .claude/vigia/vigia.py atualizar` e confira `F:/dev/python/python.exe .claude/vigia/vigia.py status`):
- Semanal abaixo de 85%: plano normal.
- Regra de corte: na quinta 12h, semanal acima de 60% → a 04 não começa; orçamento fica "em breve".
- Semanal entre 85% e 95%: modo fechamento. Nenhuma spec ou extra novo. A spec em andamento termina reduzida
  ("acabar incompleto": o que funciona fica, o resto vira TelaEmBreve), analyze e test verdes, commit.
  Depois, filhas pequenas, uma ponta solta por vez, commit depois de cada; a 07 (se ainda não feita) primeiro.
- Semanal em 95% ou mais: o vigia segura tudo até o reset. Antes disso, deixe commit, ESTADO e relatório feitos.
- Marco atrasado mais de meio dia: avise o André com a proposta de corte.

## 4. Loop da sessão pai

Ao começar: se ops/ESTADO.md diz "Configuração inicial: pendente", faça ops/CONFIGURACAO.md com o André
(inclui perguntar de novo D1, D6, D9 e D10).
Ao retomar: leia ops/ESTADO.md e ops/DECISOES.md e siga.

Para cada spec, na ordem:
1. Próxima spec PENDENTE com dependências PRONTA e decisões respondidas. Nenhuma? Avise (formato §9) e pare.
2. Uso lido do app e gravado no vigia (`atualizar`), `status` e as regras de orçamento da §3. Registre o % semanal na linha da spec no ESTADO.
   Marque EM ANDAMENTO.
3. Abra UMA filha (a da tabela) com o prompt da §5, em primeiro plano (`run_in_background: false`), e espere
   ela terminar antes de qualquer outra ação.
4. Revisor só na 01 e na 07. REPROVADO → uma filha de correção só com os achados (no máximo 1 ciclo; depois,
   pare e avise o André).
5. Confira você mesmo: `flutter analyze` (0 issues) e `flutter test --reporter failures-only`
   (ou `--reporter compact` se a versão não tiver esse). Falhou → uma filha de correção.
6. Commit: `git add -A` e commit com título curto e humano em português e um parágrafo do que mudou (D14).
   Com remoto configurado, `git push`.
7. Atualize ESTADO (PRONTA, commit, testes) e CONFERENCIA (telas e passos para conferir no emulador).
8. Relatório curto ao André (§9). Não espere a conferência visual para seguir (D6).
9. Ajuste vindo da conferência do André vira filha de correção antes da próxima spec.

Nunca duas filhas ao mesmo tempo: as specs mexem nos mesmos arquivos (AppDatabase, DI, router).

## 5. Prompt padrão da filha

```
Spec: specs/NN-xxx.md (ou specs/extras/xN-xxx.md). Tipo: <spec | correção>.
Leia inteiros: docs/arquitetura.md, a spec, docs/system-design.md (se existir).
Em docs/dominio.md, só as seções citadas na spec.
Faça só o que a spec pede. Se algo conflitar com a arquitetura ou faltar informação de requisito,
pare e devolva "CONFLITO:" ou "DÚVIDA:" com uma linha.
<achados do revisor ou do André, se for correção>
<se o modo fechamento estiver ativo: "Modo fechamento: entregue a versão reduzida que der; o resto vira TelaEmBreve.">
Termine com o relatório do agente (no máximo 8 linhas).
```

## 6. Regras transversais

- Usuário corrente: todo registro tem dono. Tabela com `usuario_id` filtra por ele em toda consulta; tabela
  filha sem `usuario_id` (ocorrencia_recorrencia, aporte_meta) filtra pelo dono da tabela pai (join ou
  conferência do pai antes). O id vem do `SessaoService` (spec 02).
- Relógio injetado: VM e service que usam "hoje" recebem `agora` no construtor (§11 da arquitetura).
- Dinheiro: `Decimal`, gravado como texto pelo `DecimalConverter`; soma em Dart. Valor válido: maior que zero
  (RN01), até 2 casas decimais e no máximo 9.999.999.999,99 (equivale ao NUMERIC(12,2) do RNF09).
- Formatação: `formatarMoeda` sem passar por `double`; datas dd/MM/aaaa; mês por extenso ("dezembro de 2026").
- Datas sem hora (DATE do A3): meia-noite local `DateTime(a, m, d)` no service. Competência = dia 1 do mês.
- Textos de tela em português, sem jargão interno (§9 da arquitetura). Tema claro e escuro em toda tela.
- RNF10/RNF11: todo campo pelo `CampoRotulado`; todo ícone clicável com `tooltip`.
- Alertas só dentro do app (o A3 diz que não faz notificação push).
- Telas fora do fluxo: rota real apontando para `TelaEmBreve(titulo)` (D11). Nada de botão morto.
- Nada de requisito novo. O que não está em docs/dominio.md nem numa spec não entra.
- Comentários (regra do André, importantíssima): o código não pode ter comentário com cara de IA.
  Só comentário de extrema importância: o porquê que não dá para ler no código (§12 da arquitetura).
  Proibido: comentário que repete o código, doc comment óbvio em todo membro, banner de seção, "Passo 1",
  referência à spec ou ao "requisito" no código, emoji, TODO. Os comentários que vêm copiados da
  docs/arquitetura.md (§5) ficam como estão. Na dúvida, sem comentário. O revisor reprova por isso.
- Saída de comandos: testes com `--reporter failures-only` (ou `compact`); build_runner sempre com
  `--delete-conflicting-outputs`.

### Mapeamento de tipos (A3 → drift)

| A3 | drift |
|---|---|
| tabela `usuario` etc. | classe plural (`Usuarios`), `@DataClassName('Usuario')`, `tableName` igual ao A3 |
| id BIGINT gerado | `integer().autoIncrement()()` |
| FK → usuario (cascata) | `integer().references(Usuarios, #id, onDelete: KeyAction.cascade)()` |
| outras FK | `integer().references(...)()` sem cascata, salvo indicação na spec |
| NUMERIC(12,2) | `text().map(const DecimalConverter())()` |
| DATE / TIMESTAMP | `dateTime()()` |
| VARCHAR(n) NN | `text().withLength(min: 1, max: n)()`; opcional: `text().withLength(max: n).nullable()()` |
| BOOLEAN padrão TRUE | `boolean().withDefault(const Constant(true))()` |
| CHECK IN (...) de texto | `textEnum<EnumDoDominio>()()` (enum em domain/enums, com `.rotulo`) |
| faixa SMALLINT (80, 100) | `integer().map(const FaixaAlertaConverter())()` gravando 80 ou 100 |
| UQ composta | `uniqueKeys` na tabela |

- `PRAGMA foreign_keys = ON` no `beforeOpen` (SQL cru só em data/local).
- Cada spec que cria tabela sobe o `schemaVersion` em 1 e acrescenta o seu passo (`createTable`).
  Nunca editar passo antigo. Extras usam o próximo número livre.
- Enums do domínio: `TipoLancamento` (receita, despesa), `Periodicidade` (mensal 1, semestral 6, anual 12 meses),
  `StatusOcorrencia` (pendente, confirmada, ignorada), `FaixaAlerta` (oitenta = 80, cem = 100). Cada um com `.rotulo`.

### Mapa de telas e rotas (D10.14)

Fora das abas: `/entrar`, `/cadastro`.
Abas (StatefulShellRoute + NavigationBar), criadas todas na 03: Painel `/painel`, Lançamentos `/lancamentos`,
Orçamento `/orcamento`, Metas `/metas`, Mais `/mais`. Aba sem spec feita aponta para `TelaEmBreve`.
Empilhadas: `/lancamentos/novo`, `/lancamentos/:id`, `/categorias`, `/categorias/nova`, `/recorrencias`,
`/recorrencias/nova`, `/recorrencias/pendencias`, `/orcamento/limites`, `/metas/nova`, `/metas/:id`, `/analise`.
Mais: Categorias, Recorrências, Pendências, Análise de gastos, Sair.
Caminhos em constantes em `config/router.dart`; proteção pelo `redirect` (sem sessão → `/entrar`).

## 7. Quando parar e chamar o André

D15 vale por cima desta seção: nos casos abaixo (menos o semanal em 95%), a pai não para; segue a opção
recomendada, anota em ops/DECISOES.md ("Decididas sem o André") e continua.

- Decisão sem resposta que a próxima spec precisa.
- Filha devolveu CONFLITO (algo pede para fugir da arquitetura) ou DÚVIDA de requisito.
- Correção reprovada de novo na mesma spec.
- Pacote novo, mudança de pasta, de camada ou de padrão: só com decisão nova em ops/DECISOES.md
  (o porquê e o impacto, §13.4 da arquitetura).
- Erro de ambiente que a filha não resolve (SDK, SQLite nos testes, emulador).
- Semanal em 95% ou mais (§3).
Ao parar: registre no ESTADO, mande a mensagem (§9) e espere.

## 8. Vigia (limites de uso)

- A barra de status recebe do Claude Code `rate_limits.five_hour` e `rate_limits.seven_day` (percentual e
  horário do reset); no app desktop a barra não roda; a pai grava o uso lido do app com `vigia.py atualizar` (D17). No terminal, `vigia.py statusline` grava em `.claude/vigia/uso.json`.
- O hook `PreToolUse` (`vigia.py pre`) roda antes de toda ferramenta, na pai e nas filhas:
  - qualquer ferramenta com 5 h ou semanal em 95% ou mais → a chamada espera até o reset (+90 s) e segue;
  - abrir filha (ferramenta Agent/Task) com a janela de 5 h em 85% ou mais → mesma espera (o uso pode não
    atualizar durante a filha; se a 5 h estourar, o Claude Code para e não volta sozinho).
  A espera é única até o reset, sem acordar o modelo no meio.
- Sem dados (antes da primeira resposta da sessão, ou conta sem esses campos), o vigia libera e a barra
  mostra "sem dados".
- Se o vigia quebrar, ele não trava as ferramentas (sem `onFailure: block`): a pai percebe pelo
  `vigia.py status` antes de cada filha, para e avisa o André.
- Abrir filha com leitura ausente ou com mais de 6 h: o vigia recusa; leia o uso de novo e grave.
- Nunca contorne o vigia (não desligue hook; uso.json só pelo modo `atualizar`, com o número real do app).

## 9. Como falar com o André

Curto, em português, sem enrolação. Técnico quando precisa, mas simples. Modelos:

```
[spec 03] pronta. analyze limpo, testes 37/37, commit a1b2c3d. Semanal 41%.
Conferir no emulador: Lançamentos — novo, histórico, abas "em breve" (passos no ops/CONFERENCIA.md).
Próxima: 04 orçamento.
```
```
[corte] quinta 12h, semanal 63%: orçamento fica "em breve". Sigo para 05 painel.
```
```
[parado] semanal 95%. Fluxo principal: conta, lançamentos e painel funcionando; orçamento em breve. Commit e ESTADO feitos.
```

## 10. Git

- Commit só pela pai, um por spec (e um por correção). Os `.g.dart` gerados vão no commit.
- Remoto: GitHub na conta pessoal do André — a configurar depois. Sem remoto, só commit local.
- Nunca commitar segredo. O `.gitignore` do kit já tira os arquivos do vigia.
