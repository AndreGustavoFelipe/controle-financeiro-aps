# Guia de design — Controle Financeiro

Quem lê: toda sessão e todo subagente que mexe em tela. Junto com a docs/arquitetura.md §9 e §10 e o
docs/system-design.md §6 e §10. Tema e componentes moram em `lib/ui/helper` e `lib/ui/core`; a tela só usa o que
está aqui, sempre pelo barrel `componentes.dart`. Quadro visual (privado): https://claude.ai/artifact/8rR2EsU6QYUUANzPKiXmJN

## 1. Princípios

1. **O número primeiro.** Cada tela responde uma pergunta ("quanto tenho?", "quanto gastei?", "estou no limite?").
   O valor que responde vem no topo, grande, com o rótulo curto em cima.
2. **Uma ação principal por tela**, no rodapé (`BotaoAcao`), sempre no mesmo lugar e ao alcance do polegar. Ações
   secundárias são texto (`TextButton`) ou ícone com `tooltip`.
3. **Calma e confiança.** Fundo neutro frio, cartões brancos sem sombra, um só tom de marca (índigo). Cor forte só
   para significado: verde = receita, vermelho = despesa, âmbar = aviso, vermelho de bloqueio = erro.
4. **Cor nunca sozinha.** Receita e despesa também têm ícone (↙ entrada, ↗ saída) e sinal (+ / −); alerta tem ícone
   e texto. Funciona para quem não distingue verde e vermelho e para o leitor de tela.
5. **Poucos toques e nada de beco sem saída.** Vazio explica o que fazer e oferece o botão; erro tem "Tentar de novo";
   formulário mostra o que falta ao tocar no botão apagado.
6. **Acessível de fábrica.** Contraste de 4,5:1 em todo texto, toque de 48 dp, rótulo em todo campo e ícone
   clicável, fonte do sistema até 1,3× sem cortar (nada de altura fixa em componente com texto). Claro e escuro.

## 2. Tokens

### Cores

`ColorScheme` próprio (fromSeed índigo com as superfícies e a marca trocadas) + `CoresDaMarca`. Em tela, só pelo
tema: `Theme.of(context).colorScheme.x`, `context.cores.x` ou `context.tom(Tom.x)`.

| Papel | Claro | Escuro | Uso |
|---|---|---|---|
| `primary` / `onPrimary` | #4338CA / #FFFFFF | #A5B4FC / #1E1B5C | botão principal, seleção, links |
| `primaryContainer` / `onPrimaryContainer` | #E0E7FF / #2E2A85 | #34309A / #E0E7FF | aba selecionada, segmento escolhido, tom marca |
| `surface` (fundo da tela) | #F6F7FB | #0E1120 | Scaffold, AppBar, rodapé |
| `surfaceContainerLowest` | #FFFFFF | #090B16 | cartão e campo no claro |
| `surfaceContainerLow` | #F0F2F8 | #141728 | barra de abas no escuro |
| `surfaceContainer` | #EBEDF4 | #191C2E | cartão no escuro |
| `surfaceContainerHigh` | #E5E8F0 | #212436 | seletor de mês, tom neutro, campo no escuro |
| `surfaceContainerHighest` | #DFE2EB | #2A2E42 | trilho da barra de progresso, botão apagado |
| `onSurface` | #14182B | #E5E7F2 | texto principal |
| `onSurfaceVariant` | #50566C | #A7ACC2 | texto secundário, rótulo, ícone neutro |
| `outline` | #767C92 | #80869C | borda de campo (3:1) |
| `outlineVariant` | #D3D7E2 | #3A3F55 | divisória, linha do rodapé |

`CoresDaMarca` (texto com 4,5:1 sobre todas as superfícies acima e sobre o próprio fundo):

| Cor | Claro | Escuro | Fundo (claro / escuro) | Uso |
|---|---|---|---|---|
| `receita` | #16713A | #6FD99A | `receitaFundo` #DDF3E4 / #123222 | valor e ícone de receita |
| `despesa` | #B42318 | #FF9E95 | `despesaFundo` #FDE6E3 / #3D1A1A | valor e ícone de despesa |
| `aviso` | #8A4B00 | #F5B952 | `avisoFundo` #FCEBD2 / #3A2A0E | 80% do limite, pendência que avisa |
| `bloqueio` | #B3261E | #FFB4AB | `bloqueioFundo` #FDE6E3 / #3D1A1A | 100% do limite, pendência que bloqueia, erro |
| `progressoOk` | = receita | = receita | — | barra abaixo de 80%, meta |

**Tom** (`enum Tom { neutro, marca, receita, despesa, aviso, bloqueio }`): par frente/fundo pronto para ícone,
etiqueta e destaque. `context.tom(Tom.aviso)` devolve `(frente: aviso, fundo: avisoFundo)`; `neutro` é
`onSurfaceVariant` sobre `surfaceContainerHigh`; `marca` é `primary` sobre `primaryContainer`.
`TipoLancamento` já sabe o seu: `tipo.tom` e `tipo.icone` (receita ↙ `Icons.south_west`, despesa ↗
`Icons.north_east`).

**Gráfico**: `context.paletaDoGrafico` = `CoresDaMarca.grafico`, 8 cores em ciclo, sem verde nem vermelho (que
significam receita e despesa): índigo, verde-azulado, âmbar, rosa, azul, roxo, laranja, ardósia (claro: #4338CA,
#0F766E, #B45309, #BE185D, #0369A1, #7E22CE, #C2410C, #64748B; escuro: #A5B4FC, #5EEAD4, #FCD34D, #F9A8D4, #7DD3FC,
#D8B4FE, #FDBA74, #CBD5E1), 3:1 ou mais sobre o cartão. Gráfico de receita x despesa usa `context.cores`.

### Tipografia

Fonte do sistema (Roboto no Android, SF no iOS): sem arquivo de fonte, sem download. A personalidade vem do peso e
dos algarismos tabulares.

| Estilo | Uso |
|---|---|
| `headlineSmall` (700) | título de estado vazio grande, diálogo |
| `titleLarge` (700) | título da AppBar |
| `titleMedium` (500) | título de cartão, valor escolhido no dropdown |
| `titleSmall` (600) | título de item de lista com destaque |
| `bodyLarge` | texto de campo (inclusive a data), título de item de lista |
| `bodyMedium` | texto corrido, subtítulo de item (`onSurfaceVariant`) |
| `bodySmall` | frase da pendência, legenda |
| `labelLarge` (600) | botões, rótulo do campo |
| `labelMedium` (600) | etiqueta, rótulo da aba |
| `context.tipografia.valorGrande` | saldo e valor principal da tela (36, 700, tabular) |
| `context.tipografia.valorMedio` | valores de resumo em cartão (22, 700, tabular) |
| `context.tipografia.valor` | valor na lista (16, 600, tabular) |
| `context.tipografia.rotuloCampo` | rótulo acima do campo (labelLarge 600) |
| `context.tipografia.tituloDeSecao` | cabeçalho de seção, título do estado vazio, mês do seletor (titleMedium 600) |

Rótulo da barra de abas: a escala da fonte para em 1,1× ali (em 1,3× "Lançamentos" quebraria no meio); o ícone
continua dizendo qual é a aba. No resto do app a fonte escala até 1,3× sem limite.

Dinheiro sempre por `formatarMoeda` e num estilo tabular (os dígitos não dançam). Receita com "+" na lista;
despesa com "−" (o `formatarMoeda` de valor negativo).

### Espaços e raios

`Espacos`: `minimo` 4, `pequeno` 8, `intermediario` 12, `medio` 16, `grande` 24, `extra` 32.
Margem lateral da tela: `medio`. Entre cartões: `intermediario`. Entre seções: `grande`. Dentro do cartão: `medio`.

`Raios`: `pequeno` 8 (etiqueta pequena), `medio` 12 (campo, ícone destacado), `grande` 16 (cartão),
`extra` 24 (diálogo, bottom sheet). Botões e chips são pílula (`StadiumBorder`, pelo tema).

Elevação: nenhuma. Cartão se separa do fundo pela cor (branco sobre cinza-azulado no claro; mais claro que o fundo
no escuro). Sombra só a do próprio Material em menu e diálogo.

## 3. Componentes (`ui/core`, pelo `componentes.dart`)

| Componente | Quando usar |
|---|---|
| `TelaBase(titulo:, child:, rodape:, acoes:)` | toda tela. AppBar à esquerda, fundo `surface`; o `rodape` fica fixo sobre uma linha fina, acima do teclado |
| `BotaoAcao(rotulo:, onPressed:, ocupado:, bloqueio:, aoBloqueado:, icone:)` | a ação principal, no rodapé (pílula, 52 de altura, largura toda). `icone` opcional à esquerda (ex.: `Icons.add` em "Novo lançamento"). Apagado mas tocável com `bloqueio` |
| `ConteudoOuErro(pronto:, erro:, aoTentarDeNovo:, child:)` | toda tela que lê dados: indicador enquanto lê; erro como `EstadoVazio` de bloqueio com "Tentar de novo" |
| `CampoRotulado(rotulo:, pendencia:, child:)` | todo campo de formulário (e grupo de escolha, como o `SeletorDeTipo`). Rótulo em cima; a pendência pinta a borda e mostra ícone + frase + (?) "Entenda" |
| `CampoDecimal(controller:, aoMudar:, destaque:, autofocus:, textInputAction:)` | todo valor em dinheiro: já traz "R$ " e a dica "0,00". `destaque: true` põe texto, dica e "R$" no `valorMedio` (o valor principal do formulário: lançamento, recorrência, confirmação da ocorrência). `autofocus` abre com o teclado (folha do aporte); `textInputAction: next` pula de campo pelo teclado (Limites) |
| `ChipsDeCategoria(categorias:, escolhida:, aoEscolher:)` | escolha da categoria num toque (formulários de lançamento e recorrência, filtro do histórico). A desativada aparece como "Nome (desativada)", pelo `categoria.rotulo` |
| `CampoDeData(data:, aoEscolher:, abrirEm:, textoVazio:, aoLimpar:, rotuloLimpar:)` | toda data: abre o calendário em `data ?? abrirEm` (sem os dois, fica desligado). Com `aoLimpar` e data escolhida, o ícone vira um X com `rotuloLimpar` (ex.: prazo opcional: `textoVazio: 'Sem prazo'`, `rotuloLimpar: 'Sem prazo'`) |
| `SeletorDeTipo(tipo:, aoMudar:, plural:)` | escolha entre Despesa e Receita (com ícone, largura toda). `plural: true` mostra "Despesas"/"Receitas" (filtro de lista) |
| `SeletorDeMes(competencia:, aoAnterior:, aoProximo:)` | troca de mês: pílula com as setas e o mês no meio |
| `BarraDeProgresso(percentual:, cor:, rotulo:)` | consumo do limite e progresso da meta (10 de altura, pontas redondas) |
| `LinhaDeProgresso(titulo:, percentual:, cor:, rotulo:, corDoPercentual:, destaque:, espaco:)` | título à esquerda, percentual à direita (some quando nulo) e a `BarraDeProgresso` embaixo (Orçamento, Metas). `destaque` põe o percentual em `valorMedio` (total do mês); `espaco` é a distância até a barra |
| `CartaoSecao(child:, titulo:, acao:, aoTocar:)` | agrupa um bloco da tela (resumo, gráfico, formulário curto). Com `titulo`, traz o `CabecalhoDeSecao` dentro; com `aoTocar`, o cartão inteiro é tocável |
| `CabecalhoDeSecao(titulo:, acao:)` | título de um grupo fora de cartão (lista agrupada, "Alertas do mês"); `acao` à direita (ex.: `TextButton` "Ver tudo") |
| `ValorEmDestaque(rotulo:, valor:, tamanho:, tom:, icone:)` | o número que responde a tela. `TamanhoDoValor.grande` (saldo, total) ou `.medio` (receitas e despesas lado a lado). `tom` pinta o valor (nulo = `onSurface`); `icone` põe um `IconeDestacado` pequeno antes do rótulo. O leitor lê rótulo e valor juntos |
| `IconeDestacado(icone:, tom:, tamanho:)` | ícone num quadrado arredondado com o fundo do tom (40 por padrão). Decorativo: fora do leitor de tela |
| `ItemDeLista(titulo:, subtitulo:, icone:, tom:, fim:, aoTocar:)` | linha de lista: `IconeDestacado` + título + subtítulo + `fim` (valor, etiqueta, botão). Tocável com `aoTocar` |
| `ValorComSinal(valor:, tipo:, apagado:)` | valor de item de lista com sinal e cor do tipo ("+R$ 10,00" receita, "-R$ 10,00" despesa) em `tipografia.valor`; `apagado` deixa cinza o que não vale mais (recorrência encerrada) |
| `TextoSecundario(texto, icone:)` | frase de apoio em `bodyMedium` `onSurfaceVariant` (dica, "Faltam R$ x", vazio dentro de cartão); com `icone`, um ícone pequeno antes (prazo da meta) |
| `ItemDaLegenda(cor:, rotulo:, fim:)` | legenda de gráfico: bolinha da cor e rótulo. Sem `fim`, chave compacta em `bodySmall` (Análise); com `fim` (valor), linha de largura toda lida junto pelo leitor de tela (Painel) |
| `Etiqueta(texto:, tom:, icone:)` | estado curto em pílula: "Desativada", "Encerrada", a faixa do alerta ("80% do limite" em aviso, "Limite atingido" em bloqueio) |
| `EstadoVazio(icone:, titulo:, mensagem:, rotuloDaAcao:, aoAgir:, tom:)` | lista ou tela sem dados: ícone grande, frase curta, explicação e o botão que resolve |
| `mostrarSucesso` / `mostrarErro` | aviso flutuante com ícone (nunca `SnackBar` na mão) |
| `mostrarConfirmacao(context, titulo:, mensagem:, rotuloConfirmar:)` | antes de excluir, desativar, encerrar, sair |
| `ouvirResultado` / `fecharSeAtual` | sem mudança (consumo do Command; pop depois de await) |

Tema dos widgets do Material (já vem pronto, não estilize na tela): AppBar, Card, campos (preenchidos, borda
`outline`, raio 12), FilledButton/OutlinedButton/TextButton (pílula, 48–52), chips, SegmentedButton (escolhido em
`primaryContainer`), NavigationBar, diálogo, bottom sheet (alça, raio 24), SnackBar (flutuante), ListTile,
Divider, indicadores de progresso, calendário.

## 4. Padrões de tela

- **Cabeçalho**: `TelaBase(titulo:)` com o nome curto da tela. Ação da tela que não é a principal vai em `acoes`
  (ícone com `tooltip`, ex.: excluir). Nada de subtítulo na AppBar.
- **Resumo com valor**: no topo, um `CartaoSecao` com `ValorEmDestaque` grande; abaixo, se houver, dois
  `ValorEmDestaque` médios lado a lado (receitas ↙ verde, despesas ↗ vermelha) num `Row` com `Expanded`.
- **Lista**: `ListView` com `padding` vertical `pequeno`; itens `ItemDeLista` direto no fundo, sem divisória (o ícone
  separa). Lista agrupada (por data, por estado) usa `CabecalhoDeSecao` entre os grupos. Lista curta de opções
  (Mais) pode ir dentro de um `CartaoSecao`.
- **Item**: ícone pelo tipo (`tipo.icone`, `tipo.tom`), título = o que a pessoa reconhece (categoria, descrição),
  subtítulo = data e detalhe, `fim` = `ValorComSinal`, ou `Etiqueta`.
- **Vazio**: `EstadoVazio` com o ícone da área, título curto ("Nenhum lançamento"), uma frase do que fazer
  e, se a ação principal não estiver no rodapé, o botão. Vazio por filtro diz que é o filtro ("Nenhum lançamento
  neste filtro") e oferece limpar.
- **Carregando**: o do `ConteudoOuErro` (indicador centrado). Parte da tela que relê (troca de mês) mostra o indicador
  só no lugar dela; o resto fica.
- **Erro de leitura**: o do `ConteudoOuErro`. Erro de ação: `mostrarErro` (o `ouvirResultado` já faz).
- **Formulário**: `ListView` com `padding` `medio`, um `CampoRotulado` por campo, na ordem de quem preenche:
  o que decide o resto primeiro (tipo), o valor em seguida, depois data, categoria e o opcional por último
  ("(opcional)" no rótulo). Teclado certo em cada campo e `textInputAction.next`. Ação no rodapé ("Salvar").
- **Ação principal**: `BotaoAcao` no `rodape` da `TelaBase`, verbo no infinitivo ou o nome do que cria
  ("Novo lançamento", "Salvar", "Definir limites"). Em bottom sheet, `BotaoAcao` no fim do conteúdo e a
  alternativa em `OutlinedButton` abaixo.
- **Confirmação**: só para o irreversível, por `mostrarConfirmacao`, título em pergunta ("Excluir este
  lançamento?"), mensagem com a consequência e o verbo no botão ("Excluir").
- **Filtros**: em cima da lista, numa linha que rola na horizontal se precisar: chips (período, categoria) e o
  `SeletorDeTipo(plural: true)` quando o tipo filtra. Filtro ativo mostra o X para limpar.
- **Mês**: `SeletorDeMes` logo abaixo do resumo (Painel) ou no topo (Orçamento, Análise), largura toda.
- **Alerta dentro da tela**: `CartaoSecao` tocável com `ItemDeLista` de tom `aviso` (ícone + "3 alertas neste mês"
  + seta), levando à tela que resolve.
- **Progresso**: `LinhaDeProgresso` (título e percentual na mesma linha, a barra embaixo) e "R$ x de R$ y" abaixo,
  com a `Etiqueta` da faixa quando houver.
- **Bottom sheet**: `showModalBottomSheet` com `isScrollControlled` e `showDragHandle`; título `titleLarge`, conteúdo
  com padding `grande`; resultado pelo `Navigator.pop(ctx, valor)` (arquitetura §9).

## 5. Telas-chave (referência do quadro)

- **Entrar**: no topo, `IconeDestacado` grande de tom marca (`Icons.account_balance_wallet_outlined`), o nome do app
  em `headlineSmall` e uma frase curta; campos E-mail e Senha; "Entrar" no rodapé; "Criar conta" em `TextButton`.
- **Painel**: cartão do saldo (`ValorEmDestaque` grande; negativo em `Tom.despesa`); `SeletorDeMes`; receitas e
  despesas do mês lado a lado; alerta tocável; cartão "Despesas por categoria" com a rosca e a legenda, com
  "Ver análise" como `acao` do cartão.
- **Lançamentos**: filtros em chips; lista de `ItemDeLista` (ícone do tipo, categoria, data · descrição, valor com
  sinal); vazio com `EstadoVazio`; "Novo lançamento" com `Icons.add` no rodapé.
- **Novo lançamento**: `SeletorDeTipo` no topo, Valor (`CampoDecimal` em destaque), Data (`CampoDeData`), Categoria
  (`ChipsDeCategoria`), Descrição (opcional); "Salvar" no rodapé; excluir na AppBar quando edita.

## 6. Conferência

Toda tela nova ou mudada: em claro e escuro, com fonte em 1,3×, teclado aberto, lista vazia e cheia. O
test/acessibilidade_test.dart confere contraste, área de toque e rótulo; o que falhar se corrige no tema ou no
componente, não na tela. O emulador só sobe quando o André pedir; o visual se confere pelos prints de
test/visual/prints_test.dart (todas as telas com os dados de exemplo, claro e escuro, fonte 1× e 1,3×, e as marcas
de validação do novo lançamento, a folha de confirmar ocorrência e as recorrências ativas e encerradas juntas,
numa tela de 411×914 com Roboto e os ícones reais):
`flutter test test/visual --tags visual --run-skipped` grava os PNG em build/prints/ (fora do git). A tag `visual`
fica pulada no `flutter test` normal (dart_test.yaml).
