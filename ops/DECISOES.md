# Decisões

Como responder: escreva na linha "Resposta:" ou diga na sessão pai ("aceito as recomendações", "D9: B").
A sessão pai só usa decisão respondida. Decisão nova entra no fim.

## D1 — Documento A3 x arquitetura
O A3 especifica cliente-servidor (API Dart Frog, PostgreSQL, JWT, bcrypt, HTTPS, Riverpod, repositórios;
RNF02–RNF07, figuras 6 a 10). O código segue a arquitetura (só local, drift, get_it + provider).
- A (recomendado): o documento mantém a API como arquitetura-alvo; a 3.3.5 explica que o protótipo é local e
  que a API entra depois só nos services; trocar Riverpod por provider + get_it e incluir drift no quadro de
  ferramentas. Só o texto proposto, na spec 07.
- B: reescrever o documento para a versão só local.
Resposta: A (André, 01/12).

## D2 — Pacotes fora da stack da arquitetura
- (a) `fl_chart`: gráficos (só no extra x4). Alternativa: CustomPaint, sem pacote.
- (b) `path_provider`: pasta do log diário do AppLogger (§7 da arquitetura). Sem ele, log só no console.
- (c) `crypto`: hash da senha local. Necessário para a D3 = A.
- (d) `flutter_localizations` (vem com o SDK): calendário e textos do Material em português.
Recomendo aprovar os quatro.
Resposta: aprovados os quatro (André, 01/12): "ok, aprovo."

## D3 — Conta e login (RF01–RF03)
Resposta: A (André, 01/12): "segue no A. deve ter um login."

## D4 — Dados de exemplo
Resposta: A, mínimo para os prints (André, 01/12): "sim, os dados também serão cadastrados durante os testes."

## D5 — Escopo
Fluxo principal: conta → registrar lançamento → histórico → limites com alertas → painel (saldo e totais).
Demais telas com "Será implementada em breve.". Regra de corte: quinta 12h, semanal acima de 60% → orçamento
"em breve". Extras na ordem da specs/00-spec-pai.md §3.
Resposta: A (André, 01/12): "recomendado seguindo a regra de corte + em breve. caso tu termine tudo o que foi
decidido inicialmente, e sobrar limite, podes dar continuidade ao que faltar."

## D6 — Conferência visual (§11 da arquitetura)
- A (recomendado): a pai segue para a próxima spec e lista o que conferir em ops/CONFERENCIA.md; tuas correções
  entram como tarefa antes da spec seguinte.
- B: a pai para a cada spec até você conferir.
Resposta: A (André, 01/12).

## D7 — Vigia
Hook em 95% para qualquer ferramenta; abrir sub-sessão só abaixo de 85%; espera única até o reset.
Resposta: A (André, 01/12): "ok. sobre o corte, analise o que consegue finalizar, oque nao dá tenta 'acabar
incompleto' e usa o que sobrar do semanal pra fechar as pontas soltas."

## D8 — Modelo e esforço
Pai: Opus 5.5 medium. `executor`: Opus high. `executor-forte` (specs 01 e 04): Opus xhigh. `revisor`: Sonnet.
Resposta: A (André, 01/12): "ok, mas vamos ter que configurar as permissões pra tu conseguir ter a liberdade de
fazer essas trocas. coloque essa questão la no kit, ao dar inicio, para configurar certinho estas questões."
→ ops/CONFIGURACAO.md.

## D9 — Gasto do limite total do mês (RF17, RN05)
O limite total é a soma dos limites das categorias (RN05). O "valor gasto" do total:
- A (recomendado): todas as despesas do mês.
- B: só as despesas das categorias que têm limite.
Bloqueia: 04.
Resposta: A (André, 01/12).

## D10 — Detalhes assumidos nas specs
Valem se você não vetar. Vete pelo número.
1. Categorias padrão (RN03). Receitas: Salário, Renda extra, Rendimentos, Outras receitas.
   Despesas: Alimentação, Moradia, Transporte, Saúde, Educação, Lazer, Contas e serviços, Compras, Outras despesas.
2. Termo de consentimento: texto curto (os dados ficam só neste aparelho, usados só para o controle
   financeiro; apagar o app apaga os dados). Você revisa o texto na conferência.
3. E-mail guardado em minúsculas, sem espaços; senha só obrigatória (o A3 não define tamanho mínimo).
4. Histórico sem filtro mostra tudo; filtros de período e de categoria, combináveis (extra x1).
5. Lançamento com data futura é permitido (o saldo só conta até hoje, RN04).
6. Editar lançamento cuja categoria foi desativada: pode manter a mesma (extra x1).
7. Limites do mês: campo vazio = sem limite (remove o que havia).
8. Ao passar de 100%, existem os dois alertas (80 e 100), cada um uma vez (RN06).
9. Recorrência que começa dia 29, 30 ou 31: no mês sem esse dia, cai no último dia do mês (extra x3).
10. Recorrência encerrada: as pendências já geradas continuam (extra x3).
11. Lançamento gerado pela confirmação usa a descrição da recorrência (extra x3).
12. Meta pode passar de 100% (extra x5).
13. Painel: o saldo é sempre até hoje (RN04), independente do mês escolhido.
14. Mapa de telas e rotas da specs/00-spec-pai.md §6.
15. `analysis_options.yaml` exclui `.claude/**` (o vigia é ferramenta, não é código do app).
Resposta: A, todos valem (André, 01/12): "Todos ok".

## D11 — Tela "em breve"
Componente único `TelaEmBreve(titulo)` em ui/core (TelaBase + "Será implementada em breve."), sem ViewModel,
para toda rota ainda não implementada.
Resposta: A (André, 01/12): "ok."

## D12 — Faixas do semanal
Abaixo de 85%: plano normal. 85% a 95%: não começa nada novo; fecha o que está pela metade ("acabar
incompleto") e as pontas soltas, uma por vez. 95%: o vigia segura tudo até o reset.
A trava de 85% para abrir sub-sessão vale só para a janela de 5 h (na semanal, 95%).
Resposta: André (01/12): "Sobe pra 85 e 95".

## D13 — Projeto Flutter de referência no teu PC
"aqui ja roda outro projeto flutter com muita coisa aproveitavel. depois vemos certinho."
Proposta: na configuração inicial você informa o caminho; as filhas só leem (nunca escrevem lá) e só aproveitam
o que estiver de acordo com a docs/arquitetura.md.
Resposta: seguir sem projeto de referência (André, 01/12).

## D14 — Ambiente e git
- Remoto: https://github.com/AndreGustavoFelipe/controle-financeiro-aps.git (repositório próprio na pasta do
  projeto, branch main).
- Commits com título curto e humano em português e um parágrafo do que mudou (substitui "spec NN: ...").
- Por enquanto só commit local; push total para o remoto depois, quando o André pedir (André, 01/12).
- Ferramentas: Flutter em C:\dev\flutter (SSD); JDK, Android SDK e Gradle em F:\dev (HD). Dispositivo: celular
  pelo adb; emulador sem Android Studio como reserva.
Resposta: A (André, 01/12): "pode instalar tudo o que falta... o restante segue no seu sugerido."

## D15 — Autonomia
O André fica fora quase o tempo todo. Conferência, pergunta ou decisão: a pai sempre segue a opção
recomendada, sem esperar, e anota na seção "Decididas sem o André" (o que era, impacto, opções, qual seguiu).
Vale também para CONFLITO/DÚVIDA de filha e para a conferência visual (fica listada em ops/CONFERENCIA.md).
Resposta: A (André, 01/12): "conferencia, pergunta, decisão, você SEMPRE segue no recomendado e anota".

## D16 — Compilar só quando necessário
Nada de `flutter build`/`flutter run` sem motivo. `flutter analyze` e `flutter test` continuam obrigatórios.
Resposta: A (André, 01/12): "só compila quando necessário."

## D17 — Vigia no app desktop
A barra de status não roda no app desktop, então o vigia em Dart ficava sem dados e liberava tudo.
Novo vigia em Python (.claude/vigia/vigia.py) que lê o uso real da conta e faz o mesmo papel no hook.
Resposta: A (André, 01/12): "instala o python aqui e cria um com ele."

## Decididas sem o André (D15)

Formato: data — assunto. O que era. Impacto. Opções. Seguida.
- 01/12 — material_ui. O Flutter 3.50 deprecia `flutter/material.dart` e o `flutter create` usa o pacote `material_ui`. Impacto: todo import de Material é `package:material_ui/material_ui.dart` (ADR-004). Opções: voltar ao import antigo (analyze reclama) ou usar `material_ui`. Seguida: `material_ui`.
- 01/12 — versão do Dart. Da 3.13 em diante `final` em parâmetro dá erro, e o código da §5 da arquitetura usa. Impacto: `sdk: ^3.10.0`; recurso de linguagem posterior à 3.10 não entra (ADR-005). Opções: sdk ^3.10.0 ou tirar os `final`. Seguida: sdk ^3.10.0 (código da arquitetura literal).
- 01/12 — flutter_localizations (D2d). Os delegates de localização já vêm do `material_ui`, que depende dele; a versão do SDK está depreciada. Impacto: o pacote não aparece no pubspec (ADR-006). Opções: dependência direta ou delegates do `material_ui`. Seguida: delegates do `material_ui`.
- 01/12 — utils sem uso. com_pendencias, conversores e leitura_com_erro ainda não são usados. Impacto: ficam na lista de exceções da regra 10 do teste de arquitetura até as specs que os usam (ADR-009). Opções: criar só quando usar ou criar agora com exceção. Seguida: criar agora com exceção.
- 01/12 — README do flutter create. Boilerplate fora da spec (revisor apontou). Opções: manter ou apagar. Seguida: apagado.
- 01/12 — hash da senha (D3). A spec não dá parâmetros. Impacto: só o custo do login. Opções: livres. Seguida: sha256 iterado 10.000x com sal aleatório de 16 bytes (hex).
- 01/12 — cofre ilegível ao abrir o app. Opções: quebrar ou seguir sem sessão. Impacto: o app não trava na abertura. Seguida: sem sessão, com aviso no log.
- 01/12 — validação do Entrar. A spec não lista pendências. Opções: sem validação ou pendência oculta para e-mail/senha vazios (padrão da arquitetura). Seguida: pendência oculta.
- 01/12 — classe de falha da conta. Opções: dentro do service ou arquivo próprio. Seguida: FalhaDaConta em data/services/falha_da_conta.dart (também usada por "Sessão encerrada").
- 01/12 — assinatura de `registrar`. Sem o tipo não dá para conferir "categoria do tipo escolhido" (RN02). Opções: como na spec ou com `tipo`. Seguida: com `tipo`.
- 01/12 — categorias da tela de lançamento. Opções: VM lê o DAO ou service lê. Seguida: `LancamentoService.categoriasAtivas()` (a VM não precisa saber quem está logado).
- 01/12 — valor com mais de 2 casas na tela. Opções: mexer no `CampoDecimal` ou não. Impacto: "10,555" mostra "Informe o valor" ao salvar, em vez de "Use no máximo 2 casas decimais" (a regra continua na VM e no service). Seguida: não mexer (ponta solta para a 07).
- 01/12 — texto inválido no campo de limite ("10,555"). Opções: tratar como vazio (apaga o limite) ou pendência. Impacto: o limite não some sem querer. Seguida: pendência "Valor inválido", que bloqueia.
- 01/12 — aba Orçamento com dados velhos ao voltar. Opções: não reler, serviço que avisa mudança, TickerMode. Seguida: TickerMode, a View relê ao voltar a ficar visível (ADR-019, sem pacote novo).
- 01/12 — menores da 04 (ADR-018): competência pela query `?mes=AAAA-MM`; mensagem de sucesso com os alertas vem da VM; percentual truncado em 1 casa; dica "Deixe em branco a categoria sem limite." na tela de limites.
- 01/12 — saldo do painel ao trocar de mês. Opções: tudo num carregamento só ou o saldo fica e só a parte do mês espera. Seguida: o saldo fica (não pisca).
- 01/12 — destino de "N alertas neste mês". Opções: Orçamento no mês que já mostra ou passar o mês do Painel. Impacto: se o Painel estiver em outro mês, o Orçamento abre no mês dele. Seguida: o mês que o Orçamento já mostra (a aba não recebe mês).
- 01/12 — seletor de mês do painel. Opções: copiar o do Orçamento ou virar componente. Seguida: copiado como widget privado (componente só na 3ª repetição).
- 01/12 — onde ler o ambiente demo. Opções: no service ou na DI. Seguida: na DI (`ContaService(dadosExemplo:)` recebe nulo fora do demo); `data/` não importa `config/`.
- 01/12 — `verificarLimites` durante o cadastro (ainda sem sessão). Opções: parâmetro opcional `usuarioId` ou duplicar a lógica. Seguida: parâmetro opcional.
- 01/12 — alerta do total nos dados de exemplo. Pela D9 o total também alerta (80% e 100%). Impacto: o demo mostra 5 alertas. Seguida: manter.
- 01/12 — Figuras 8 e 10 do A3 citam repositórios. Opções: mudar as figuras ou explicar no texto. Impacto: as figuras ficam como estão. Seguida: a abertura proposta da 3.3.5 explica que os services fazem esse papel (dentro da D1 = A).
- 01/12 — valor com mais de 2 casas (ponta solta da 03). Resolvida na 07: `lerDecimal` lê todas as casas e a tela recusa com "Use no máximo 2 casas decimais"; texto que não vira número ("10.5", "1.234") mostra "Valor inválido".
- 01/12 — botão excluir lançamento. Opções: AppBar ou rodapé. Impacto: `TelaBase` ganha o parâmetro opcional `acoes`, nada quebra. Seguida: lixeira na AppBar.
- 01/12 — id de rota que não é número. Opções: TelaEmBreve ou erro de leitura. Impacto: só com URL digitada. Seguida: "Lançamento não encontrado" com "Tentar de novo".
- 01/12 — teste da espera de 250 ms do filtro. Opções: fake_async (pacote novo) ou espera real injetável. Seguida: espera real, sem pacote novo.
- 02/12 — nome repetido com categoria desativada. Opções: contar ou ignorar. Seguida: conta como repetido (a chave única inclui as desativadas); a explicação avisa ", desativada".
- 02/12 — comparação de nome sem diferenciar maiúsculas. Opções: `lower()` do SQLite ou em Dart. Seguida: em Dart (o `lower()` do SQLite só trata ASCII).
- 02/12 — defesa extra no CategoriaService. Opções: só nome repetido ou também vazio e acima de 60. Impacto: sem isso a recusa do banco chegaria como mensagem genérica. Seguida: com vazio e acima de 60.
- 02/12 — avisos de sucesso em categorias. Seguida: "Categoria desativada." e "Categoria criada.".
- 02/12 — exclusão do lançamento gerado por recorrência. Opções: sem ação (exclusão falharia), cascata (a ocorrência voltaria como pendente) ou setNull. Seguida: setNull; a ocorrência continua confirmada, sem o vínculo.
- 02/12 — contagem de pendências no Mais. Opções: só as já geradas ou `pendentes()` (gera as que faltam antes de contar). Seguida: `pendentes()`.
- 02/12 — confirmar ocorrência com categoria desativada. Opções: recusar (RN02) ou aceitar (a spec pede só RN01 na confirmação). Impacto: a ocorrência nunca fica presa. Seguida: aceitar.
- 02/12 — seletor de mês na 3ª repetição. Seguida: virou o componente `SeletorDeMes` (Painel, Orçamento, Análise), sem mudança visual.
- 02/12 — arredondamento da variação e do %. Opções: truncar ou arredondar. Seguida: 1 casa, metade para longe do zero (-12,25% → -12,3%).
- 02/12 — ordem das listas e lugar da rosca. Seguida: categorias do maior para o menor valor; rosca abaixo do link de alertas (o link continua visível sem rolar).
- 02/12 — gráfico precisa de double. Seguida: Decimal vira double só na View para desenhar; o gráfico fica fora do leitor de tela (legenda e lista dizem o mesmo em texto).
- 02/12 — `agora` no MetaService. A spec pede, mas o service não usa "hoje". Seguida: sem `agora` no service; o relógio fica na VM do aporte (§11 da arquitetura).
- 02/12 — progresso da meta com 1 casa. Opções: truncar ou arredondar. Impacto: 99,96% aparece 99,9%, nunca 100% antes da hora. Seguida: truncar, como no orçamento.
- 02/12 — "Sem prazo" na meta. Opções: Cancelar do calendário apaga ou botão próprio. Impacto: fechar o calendário sem querer não apaga o prazo. Seguida: X "Sem prazo" no campo.
- 02/12 — barra de progresso repetida 3 vezes e TelaEmBreve sem uso. Seguida: componente `BarraDeProgresso` (Orçamento usa, visual igual); TelaEmBreve removida porque nenhuma rota usa mais (fica no histórico do git).
- 02/12 — revisão final dos extras (REPROVADO, 1 ciclo de correção). `pendenciaDoValor` foi para `domain/model/valor.dart` (ui/helper e utils quebrariam as travas 1 e 7); lançamento usa a mesma função; comentário repetido saiu de 6 VMs (fica só a cópia literal da §6); nova trava 11 no teste de arquitetura: feature não importa feature (ADR-029).

## D18 — Redesign
Pedido do André (03/12): design intuitivo, moderno, fácil de usar, ótima experiência; sub-sessões que trabalham
com subagentes, uma análise por tela; a pai guia até o fim, anota as decisões e vigia o uso; testar o vigia antes.
Plano em specs/design/00-design-pai.md: onda 1 fundação (tema, componentes, navegação, direção visual) sozinha;
onda 2 quatro sessões em paralelo, cada uma dona das suas pastas de feature; onda 3 integração e conferência
visual no emulador. Só apresentação: regra, rota, banco e service não mudam.
Resposta: A (André, 03/12): "o projeto subiu corretamente, mas agora preciso que tu trabalhe no design dele."
- 03/12 — sub-sessões na mesma pasta ou em worktrees. Opções: worktree por sessão (exige merge das branches
  no fim) ou mesma pasta com donos de arquivos separados. Impacto: na mesma pasta não há merge; o risco de
  uma sessão pisar na outra fica coberto pela divisão de pastas. Seguida: mesma pasta, sem commit nas
  sessões; a pai comita por sessão.
- 03/12 — ferramenta de design. Opções: só código ou direção visual na ferramenta de design dos artifacts
  antes. Seguida: a fundação monta a direção visual na ferramenta de design (se disponível na sessão) e
  depois implementa; o guia fica em docs/design.md.
- 03/12 — D16 no redesign. Conferir design exige ver a tela. Seguida: build de depuração com dados de
  exemplo na fundação e na integração, com prints pelo adb.
- 03/12 — emulador (André): "desliga o emulador. Só ligue quando eu pedir." Desligado; a fundação tinha ligado às 07:01 e foi avisada. Conferência visual do redesign passa a ser por prints gerados em teste de widget (PNG em build/prints/), sem emulador.
- 03/12 — fundação do redesign (design-base, revisor APROVADO). Quadro de design privado: https://claude.ai/artifact/8rR2EsU6QYUUANzPKiXmJN. Decididas lá:
  fonte do sistema (Inter exigiria download ou pacote); paleta índigo #4338CA com fundo frio e cartões sem
  sombra (contraste 4,5:1 testado); gráfico com 8 cores fixas fora do verde/vermelho (categoria de despesa
  não parece receita); padrões repetidos (tipo 4×, data 5×) viraram componente já, com um uso cada, e a onda 2
  migra o resto; barra de abas limita a escala de fonte a 1,1× (o resto escala até 1,3×) para "Lançamentos"
  não quebrar; conferência visual por prints de teste (test/visual, tag `visual`, 76 PNG em build/prints).

## D19 — Leitura contínua do uso (vigia)
O que era: na onda 2 as 4 sessões rodaram subagentes em segundo plano; a última leitura gravada foi às 07:28
(5 h em 75%) e a janela estourou sem o vigia ver (todas pararam com "You've hit your 5-hour limit"; nada
perdido, o trabalho ficou nos arquivos). Impacto: com leitura velha o vigia não segura nada. Opções: menos
sessões em paralelo; a pai acordar a cada poucos minutos para ler (caro, o contexto dela é grande); uma
sessão pequena só para ler o uso a cada 3 min e gravar com `vigia.py atualizar`. Seguida: sessão
`vigia-leitor` (modelo barato), ativa enquanto houver sessão de trabalho rodando; a lógica do vigia não muda.
  Ajuste no mesmo dia: o app não deixa a pai abrir sessão nova num turno que não veio do André. Seguida no
  lugar: a pai lê o uso a cada 4 min (sleep em segundo plano) e grava; e só 2 sessões de telas por vez
  (conta + painel, depois lançamentos + orçamento), para o uso subir mais devagar que a leitura.
- 03/12 — design-conta (revisor APROVADO): olho de mostrar senha, começando oculta (`CampoDeSenha` privado em conta/); aceite do termo também pelo sheet ("Aceitar o termo"), a caixa continua; Sair numa seção "Conta" separada no Mais; categorias ativas primeiro e desativadas sob cabeçalho próprio; dois executores (economia de uso).
- 03/12 — design-painel (revisor APROVADO): ação principal do Painel passa a ser "Novo lançamento" no rodapé e "Ver análise" fica no cartão do gráfico (docs/design.md §5); cartões Receitas/Despesas em `Row` simples (o `IntrinsicHeight` sobrava espaço em 1,3×); um executor só (economia de uso). Faltam testes de "mês só com receitas" e "saldo não pisca" (ponta para a integração).
- 03/12 — design-lancamentos (revisor REPROVADO só por duplicação entre lançamentos e recorrências, que a
  sessão não podia resolver; vai para a integração): tipo fixo no topo do formulário (sempre à mão, e o
  alvo "Tipo" passou a 48 de altura); categoria por chips em vez de lista suspensa (um toque); ignorar
  ocorrência pede confirmação (não tem volta); histórico agrupado por dia ("Hoje", "Ontem"), e o rótulo não
  é recalculado na virada da meia-noite com a tela aberta (relê ao voltar).
- 03/12 — design-orcamento (revisor APROVADO): categorias do Orçamento da mais consumida para a menos (a VM
  ordena, com teste); alertas no fim da tela (as etiquetas das categorias já avisam de cara); aportes
  vazios como `ItemDeLista`; Limites sem categoria de despesa mostra vazio com Salvar desligado; folha do
  aporte com Cancelar.
- 03/12 — integração do redesign: consolidados em ui/core `ChipsDeCategoria`, `ValorComSinal` (era
  `ValorDoTipo`, nome já usado no domínio), `TextoSecundario`, `ItemDaLegenda`, `LinhaDeProgresso`;
  `CampoDecimal` ganhou `destaque` (campo de valor grande), `autofocus` e `textInputAction`. Ficaram
  privados os de uso único (`CartaoComAcoes`, faixa de alerta, `CampoDeSenha`). Detalhe da meta fora da
  `LinhaDeProgresso` (alinhamento pela base do valor). `ChipsDeCategoria` importa a classe `Categoria` do
  drift: primeiro import de `data/` em `ui/core`, aceito pela §3 como modelo de UI.
- 03/12 — revisão final do redesign: APROVADO com 3 ressalvas visuais, corrigidas no polimento.
  "Confirmar" da pendência virou botão cheio (ação principal) e "Ignorar" ficou secundário; o cartão da meta
  ganhou "Aportar", que abre o detalhe já com a folha de aporte (opções: só o detalhe, 2 toques, ou detalhe
  com a folha via `Rotas.meta(id, aportar:)` → `?aportar=1`, sem regra nova; seguida: a segunda, 1 toque;
  impacto: mudança pequena no router, só um parâmetro de consulta); a data das recorrências e pendências
  foi para uma linha própria (com `\n` ainda sobravam palavras soltas em 1,3×).
- 03/12 — o executor do polimento rodou `dart format` e mexeu só na formatação de 6 arquivos fora do escopo
  (ocorrencia_dao, ocorrencias_recorrencia, pendencia, ouvir_resultado, com_pendencias e o teste do service
  de recorrência), quebrando o alinhamento dos comentários copiados da arquitetura. A reversão foi bloqueada
  para ele pelas permissões, e a pai não a faz no lugar dele: ficam fora dos commits, para o André reverter.
- 03/12 — o André pediu o emulador com o app para testar depois do redesign. Era: qual APK instalar. Opções:
  release sem dados de exemplo (como no 02/12), release com `--dart-define=AMBIENTE=demo`, ou debug. Seguida:
  release com o demo (impacto: a conta nova já vem com dois meses de lançamentos, limites e alertas, então
  Painel, Análise e Orçamento aparecem cheios; nada muda no código).
