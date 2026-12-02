# Conferência visual no emulador

A sessão pai acrescenta um bloco por spec pronta. André roda `flutter run` (ou com `--dart-define=AMBIENTE=demo`
depois da spec 06), segue os passos e marca. Problema encontrado: escreva na linha "Ajustes" do bloco; a pai
transforma em tarefa antes da próxima spec.

Modelo de bloco:

```
## spec NN — título (commit abc1234)
- [ ] Tela X: passo 1, passo 2... — esperado: ...
- [ ] Tema escuro na tela X
Ajustes:
```


## spec 01 — base (commit 9f5c33f)
- [ ] Abrir o app: AppBar "Controle Financeiro" e o texto "Será implementada em breve." — esperado: centralizado, cores da marca
- [ ] Tema escuro na mesma tela (trocar o tema do celular)
- [ ] Ícone do app com o nome "Controle Financeiro"
Ajustes:

## spec 02 — conta (commit 2b3f266)
- [ ] Abrir sem sessão — esperado: tela Entrar
- [ ] "Criar conta" leva ao cadastro; tocar no botão apagado acende as marcas dos campos
- [ ] "Ler o termo" abre o texto do consentimento; revisar o texto
- [ ] Criar a conta leva a Mais; Sair pede confirmação e volta a Entrar
- [ ] Senha errada — "E-mail ou senha incorretos"; e-mail repetido — "Este e-mail já tem uma conta"
- [ ] Repetir no tema escuro
Ajustes:

## spec 03 — lançamentos (commit 596ac18)
- [ ] Criar conta — abre em Lançamentos com "Nenhum lançamento"
- [ ] Novo lançamento: despesa e receita; trocar o tipo limpa a categoria; data pelo calendário, aceita futura; Salvar vazio acende as marcas
- [ ] Lista: receita "+" em verde, despesa "-" em vermelho
- [ ] Painel, Orçamento, Metas e itens do Mais abrem "Será implementada em breve."
- [ ] Tudo em tema claro e escuro
Ajustes:

## spec 04 — orçamento (commit f061cf9)
- [ ] Orçamento → Definir limites: Alimentação 100; total no rodapé; Salvar
- [ ] Despesa de 80 e depois de 20 em Alimentação: a mensagem traz o alerta
- [ ] Voltar à aba: barras âmbar e vermelha e a seção "Alertas do mês"
- [ ] Subir o limite para 200: os alertas somem
- [ ] ‹ › troca de mês; tema claro e escuro
Ajustes:

## spec 05 — painel (commit a79e1d1)
- [ ] Login abre no Painel: saldo R$ 0,00 e "Sem lançamentos neste mês"
- [ ] Depois de uma receita e uma despesa, o Painel mostra saldo e totais atualizados
- [ ] ‹ › troca de mês e o saldo não muda; saldo negativo em vermelho
- [ ] Com alertas, "N alertas neste mês" leva ao Orçamento; "Ver análise de gastos" abre o em breve
- [ ] Tema claro e escuro; fonte grande (1,3×)
Ajustes:

## spec 06 — dados de exemplo (commit 89f1346)
- [ ] `flutter run --dart-define=AMBIENTE=demo`, criar conta
- [ ] Painel: saldo, totais e "5 alertas neste mês"
- [ ] Lançamentos: 21 itens; Orçamento: 3 barras e os alertas; Limites preenchidos
Ajustes:

## x1 — lançamentos completo (commit 1fd4c45)
- [ ] Lançamentos: chip "Período" (escolher intervalo, limpar no x) e chip de categoria (inclui desativada)
- [ ] Filtro sem resultado — "Nenhum lançamento neste filtro"
- [ ] Tocar num item abre "Editar lançamento" preenchido; Salvar — "Lançamento atualizado."
- [ ] Lixeira — "Excluir este lançamento?" — "Lançamento excluído."
- [ ] Editar despesa de outro mês e conferir os alertas no Orçamento
Ajustes:

## x2 — categorias (commit 7ff7a52)
- [ ] Mais → Categorias: Despesas por nome; alternar para Receitas
- [ ] "Nova categoria" a partir de Receitas abre em Receita; "salário" mostra "Já existe com esse nome" e bloqueia
- [ ] Criar outro nome volta à lista com ele; "Desativar" → confirmação → marca "Desativada"
- [ ] Tema claro e escuro
Ajustes:

## x3 — recorrências (commit 63d299d)
- [ ] Mais → Recorrências → Nova: despesa mensal com início há 3 meses; o Mais mostra 4 ao lado de Pendências
- [ ] Pendências: confirmar ajustando o valor ("Ocorrência confirmada.", alerta se passar de 80%) e ignorar outra ("Ocorrência ignorada.")
- [ ] Recorrências → Encerrar marca "Encerrada"; tema claro e escuro
Ajustes:

## x4 — análise de gastos (commit aedb720)
- [ ] Painel (demo): rolar até a rosca "Despesas por categoria"; conferir legenda e cores
- [ ] "Ver análise de gastos": setas e cores da variação, barras receitas x despesas, lista
- [ ] Seta "Mês anterior" até não ter dados — "Sem base de comparação"
- [ ] Fonte 1,3× nos rótulos dos meses; tema claro e escuro
Ajustes:

## x5 — metas (commit 50d06e5)
- [ ] Aba Metas vazia → Nova meta: Salvar vazio, título com mais de 100, com e sem prazo, o X "Sem prazo"
- [ ] Cartão com %, barra e prazo → tocar → Registrar aporte (valor e data de hoje)
- [ ] Aportar até passar de 100%: "Meta atingida", barra cheia; voltar e ver a lista atualizada
- [ ] Orçamento com as barras iguais às de antes; tema claro e escuro
Ajustes:

## x6 — acessibilidade (commit: ver ESTADO)
- [ ] Formulário vazio (Entrar, Novo lançamento ou Nova meta) no claro e no escuro: botão bloqueado agora cinza sólido; dá para distinguir do liberado?
Ajustes:
