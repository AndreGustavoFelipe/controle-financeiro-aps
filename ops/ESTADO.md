# Estado do projeto

Atualizado pela sessão pai ao fim de cada passo do loop.

Configuração inicial: feita (01/12)
Modo: concluído (fluxo principal e extras prontos) (normal | fechamento | parado — specs/00-spec-pai.md §3)
Remoto git: origin = github.com/AndreGustavoFelipe/controle-financeiro-aps (repo próprio na pasta, main)

| Spec | Status | Semanal ao iniciar | Commit | Testes | Observação |
|---|---|---|---|---|---|
| 01-base | PRONTA | 17% | 9f5c33f | 45/45 | revisor APROVADO; 4 decisões sozinhas (DECISOES) |
| 02-conta | PRONTA | 19% | 2b3f266 | 68/68 | 4 decisões sozinhas |
| 03-lancamentos | PRONTA | 21% | 596ac18 | 88/88 | 3 decisões sozinhas |
| 04-orcamento | PRONTA | 22% | f061cf9 | 127/127 | 3 decisões sozinhas |
| 05-painel | PRONTA | 24% | a79e1d1 | 139/139 | 3 decisões sozinhas |
| 06-dados-exemplo | PRONTA | 25% | 89f1346 | 143/143 | 3 decisões sozinhas |
| 07-fechamento | PRONTA | 25% | 979753d | 145/145 | revisor APROVADO; material em docs/para-o-documento.md |
| x1 lançamentos completo | PRONTA | 26% | 1fd4c45 | 167/167 | 3 decisões sozinhas |
| x2 categorias | PRONTA | 27% | 7ff7a52 | 184/184 | vigia segurou 2h38 até o reset; 4 decisões sozinhas |
| x3 recorrências | PRONTA | 29% | 63d299d | 214/214 | 3 decisões sozinhas |
| x4 análise | PRONTA | 31% | aedb720 | 233/233 | fl_chart (D2a); 4 decisões sozinhas |
| x5 metas | PRONTA | 32% | 50d06e5 | 254/254 | 26 de 26 RF; 4 decisões sozinhas |
| x6 acessibilidade | PRONTA | 34% | f7c9554 | 292/292 | contraste do botão bloqueado corrigido |

Status: PENDENTE, EM ANDAMENTO, BLOQUEADA (motivo), REDUZIDA (o que ficou em breve), PRONTA, EXTRA.

## Diário (uma linha por evento, mais recente embaixo)

- 01/12 Ambiente: Flutter 3.50.1 em C:\dev\flutter; JDK 21 e Android cmdline-tools em F:\dev; ANDROID_HOME, GRADLE_USER_HOME e ANDROID_AVD_HOME em F:\dev; telemetria desligada. Vigia compilado, teste 24/24; statusLine com caminho absoluto. Git init na pasta do projeto com remoto. Falta: licenças do Android SDK (André aceita) e pacotes do SDK.
- 01/12 Licenças aceitas (a pedido do André); platform-tools 37.0.3, Android 36 e build-tools 36.0.0 em F:\dev\android-sdk. flutter doctor ok para Android (Visual Studio não é necessário). D1 = A.
- 01/12 Configuração inicial feita: D6 = A, D9 = A, D10 todos ok, D13 sem projeto de referência. Agentes conferidos nos arquivos (executor Opus high, executor-forte Opus xhigh, revisor Sonnet).
- 01/12 Vigia trocado por vigia.py (D17), teste 25/25; uso gravado pela pai antes de cada filha. Windows sem suspensão/hibernação. Commits só locais (D14). Spec 01 iniciada.
- 01/12 Filha da 01 abriu em segundo plano mesmo com run_in_background false (CONFIGURACAO item 6). Efeito: a pai fica livre para ler o uso enquanto a filha roda; segue sem abrir outra filha até ela terminar.
- 01/12 Spec 01 PRONTA (9f5c33f): analyze 0, testes 45/45, revisor APROVADO. SQLite acha nos testes no Windows. Spec 02 iniciada (5 h 29%, semanal 19%).
- 01/12 Spec 02 PRONTA (2b3f266): analyze 0, testes 68/68.
- 01/12 Spec 03 PRONTA (596ac18): analyze 0, testes 88/88. Spec 04 iniciada (5 h 46%, semanal 22%).
- 01/12 Spec 04 PRONTA (f061cf9): analyze 0, testes 127/127. Spec 05 iniciada (5 h 63%, semanal 24%).
- 01/12 Spec 05 PRONTA (a79e1d1): analyze 0, testes 139/139. Spec 06 iniciada (5 h 69%, semanal 25%).
- 01/12 Spec 06 PRONTA (89f1346): analyze 0, testes 143/143. Spec 07 iniciada (5 h 73%, semanal 25%).
- 01/12 Spec 07 PRONTA (979753d): analyze 0, testes 145/145, revisor APROVADO. Fluxo principal completo. Próximo: extra x1.
- 01/12 x1 PRONTA (1fd4c45): analyze 0, testes 167/167. 5 h em 90%: x2 aberta, o vigia segura até o reset (23:50).
- 02/12 Vigia segurou a abertura da x2 de 21:12 a 23:51 (5 h em 90%) e retomou sozinho. x2 PRONTA (7ff7a52): analyze 0, testes 184/184. x3 iniciada (5 h 11%, semanal 29%).
- 02/12 x3 PRONTA (63d299d): analyze 0, testes 214/214. x4 iniciada (5 h 25%, semanal 31%).
- 02/12 x4 PRONTA (aedb720): analyze 0, testes 233/233. x5 iniciada (5 h 37%, semanal 32%).
- 02/12 x5 PRONTA (50d06e5): analyze 0, testes 254/254, 26 de 26 RF. x6 iniciada (5 h 49%, semanal 34%).
- 02/12 x6 PRONTA (f7c9554): analyze 0, testes 292/292. Todos os extras prontos (5 h 53%, semanal 35%). Próximo: build Android de verificação e revisão final.
- 02/12 D16: build Android de verificação (debug) — o app nunca tinha sido compilado para Android; necessário antes da entrega.
- 02/12 Build Android debug OK (build/app/outputs/flutter-apk/app-debug.apk). Primeiro build falhou por falta do NDK 28.2: instalado em F:\dev\android-sdk (o Gradle também instalou CMake 3.22.1). Revisão final dos extras: REPROVADO → correção 9390e6d, analyze 0, testes 293/293. Tudo pronto (5 h 58%, semanal 35%). Push pendente até o André pedir (D14).
- 02/12 Emulador: AEHD 2.2 instalado (André aceitou o UAC), AVD controle_financeiro (Android 15 x86_64, Pixel 6) em F:\dev\avd. APK release (60,5 MB) instalado e aberto: tela Entrar ok, sem erro no log.

## Redesign (D18)

| Onda | Sessão | Status | Semanal ao iniciar | Commit | Testes | Observação |
|---|---|---|---|---|---|---|
| 1 | design-base | PRONTA | 1% | 62661a5 | 308 + 1 pulado | revisor APROVADO; quadro de design no artifact |
| 2 | design-conta | PRONTA | 8% | 9e3b513 | 31 nas pastas | revisor APROVADO; app_test na integração |
| 2 | design-painel | PRONTA | 8% | ba71c39 | 25 nas pastas | revisor APROVADO; app_test na integração |
| 2 | design-lancamentos | PRONTA | 8% | 38f8736 | 82 (pastas, arquitetura, acessibilidade) | revisor REPROVADO só por duplicação → integração |
| 2 | design-orcamento | PRONTA | 8% | 9b39509 | 21 nas pastas | revisor APROVADO |
| 3 | integração (pai) | PRONTA | 20% | f8fc7d9, 2f0fdb2 | 327 + 1 pulado | revisão final APROVADA; polimento das 3 ressalvas |

- 03/12 Vigia testado antes do redesign: autoteste 25/25; gate real libera filha com 5 h em 5%; gate simulado (limiar 1%, espera máxima 3 s) segurou e devolveu 2; ferramenta comum liberada; hook chamado há 1 s.
- 03/12 Emulador desligado a pedido do André (só liga quando ele pedir); design-base avisada; conferência visual por prints de teste de widget.
- 03/12 AVD desativado de forma reversível (F:\dev\avd\controle_financeiro.ini → .ini.desligado) para ninguém ligar o emulador sem o André pedir. Para religar: renomear de volta.
- 03/12 Onda 1 PRONTA (62661a5): analyze 0, 308 testes + 1 pulado (prints). 5 h 54%, semanal 8%. Onda 2 começa.
- 03/12 Onda 2 parou no limite de 5 h (reset 11:30): leitura do uso velha porque os subagentes das sessões rodavam em segundo plano. Correção D19: sessão vigia-leitor grava o uso a cada 3 min. Retomando as 4 sessões (5 h 7%, semanal 15%).
- 03/12 D19 ajustada: leitura pela pai a cada 4 min; 2 sessões de telas por vez.
- 03/12 design-conta (9e3b513) e design-painel (ba71c39) PRONTAS, revisor APROVADO. Retomando design-lancamentos e design-orcamento (5 h 30%, semanal 18%).
- 03/12 Onda 2 completa (38f8736, 9b39509). Onda 3 iniciada (5 h 46%, semanal 20%).
- 03/12 Redesign concluído: integração f8fc7d9, polimento 2f0fdb2; analyze 0, 327 testes + 1 pulado (prints), 84 prints. Uso: 5 h 72%, semanal 24%. Pendente do André: reverter a formatação de 6 arquivos (ver DECISOES, 03/12) e conferir o visual.
- 03/12 Emulador religado a pedido do André (AVD reativado: .ini.desligado → .ini). APK release com o demo (60,4 MB) instalado por cima do de 02/12 e aberto: abriu no Painel com a conta que já existia, sem erro no log.
- 04/12 Push feito a pedido do André (D14): main com 32 commits em origin (409ddcc), login dele pelo navegador no Git Credential Manager. Os 6 arquivos só reformatados seguem fora dos commits.
