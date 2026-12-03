# Redesign — plano comum (D18)

Quem lê: toda sessão e todo subagente do redesign. A sessão pai coordena, faz os commits e fala com o André.

## Objetivo

Design intuitivo, moderno, fácil de usar e com ótima experiência de uso em todas as telas do app. Muda a
apresentação, não o que o app faz: nenhuma regra de negócio, rota, tabela, DAO ou service muda. A ViewModel
só muda quando a tela precisa de um estado de apresentação que ainda não existe.

## Limites (valem para todos)

- docs/arquitetura.md continua a lei, em especial a §9 (UI) e a §10 (travas). Cor só do tema; texto só do
  `textTheme` e das extensões da marca; em `ui/features` nada de `Color(...)`, `Colors.x`, `fontSize`,
  `fontWeight`. Componentes só pelo barrel `componentes.dart`. Padrão repetido 3 vezes vira componente.
- Nada de requisito novo, nada de texto fora do português, nada de jargão interno na tela.
- Nenhum pacote novo sem decisão anotada. Fonte própria só como arquivo em `assets/` com licença livre
  (OFL), nunca por download em tempo de execução: o app funciona sem internet.
- `flutter analyze` limpo e `flutter test` verde, incluindo test/acessibilidade_test.dart (contraste de
  4,5:1, área de toque, rótulos) e a fonte do sistema em 1,3×. Toda tela em claro e escuro.
- Comentários: a regra do CLAUDE.md, à risca.
- Não fazer commit, não trocar de branch. Emulador: proibido; só sobe quando o André pedir (03/12). Conferência
  visual por prints gerados em teste de widget (PNG em build/prints/). `flutter build`: só a fundação
  (onda 1) e a pai (onda 3).

## Ondas

1. Fundação (sessão `design-base`, sozinha). Direção visual, tema, componentes, navegação por abas e o guia
   docs/design.md. Dona de: `lib/ui/helper/**`, `lib/ui/core/**`, `lib/ui/features/abas/**`,
   `test/ui/core/**`, `test/ui/helper/**`, docs/design.md (novo) e as seções de UI e componentes do
   docs/system-design.md. Se mudar o contrato de um componente, ajusta os pontos de uso nas features
   (só o mínimo) e os testes compartilhados (test/app_test.dart, test/acessibilidade_test.dart,
   test/apoio/**) para ficar tudo verde.
2. Telas (4 sessões em paralelo), cada uma dona só das suas pastas em `lib/ui/features/` e
   `test/ui/features/`:
   - `design-conta`: conta (Entrar, Criar conta), mais, categorias (lista e nova)
   - `design-painel`: painel, analise
   - `design-lancamentos`: lancamentos (histórico e formulário), recorrencias (lista, nova, pendências)
   - `design-orcamento`: orcamento (acompanhamento e limites), metas (lista, nova, detalhe)
   Não mexem em `ui/core`, `ui/helper`, `config`, `data`, `domain`, docs/, test/app_test.dart,
   test/acessibilidade_test.dart nem test/apoio/**. Precisou de um componente que serviria a outras
   telas: cria privado na própria feature e lista no relatório (a pai consolida). Teste compartilhado que
   deve quebrar por texto ou estrutura que mudou: lista no relatório (nome do teste e o que mudou); a pai
   corrige na onda 3. Verificação: `flutter analyze` no projeto (erro só em pasta de outra sessão não é
   seu: reporte) e `flutter test test/ui/features/<suas pastas>`.
3. Integração (pai): testes compartilhados, consolidação dos componentes privados, revisão geral, prints por teste com
   dados de exemplo e conferência visual (sem emulador), correções, commit.

## Como cada sessão trabalha

1. Lê CLAUDE.md, docs/arquitetura.md §9 e §10, docs/system-design.md §6 e §10, docs/design.md (depois da
   onda 1), este arquivo e a seção "Decididas sem o André" de ops/DECISOES.md.
2. Para cada tela, analisa a View e a VM pelo lado de quem usa: o que a pessoa quer fazer ali, o que é mais
   importante, quantos toques custa, estado vazio, carregando, erro, teclado aberto, fonte grande, tema
   escuro. Escreve um plano curto da tela.
3. Abre um subagente `executor` por tela (ou por par View/VM) com o plano e as regras. Telas diferentes podem
   ir em paralelo, se não mexerem no mesmo arquivo.
4. No fim, um subagente `revisor` confere as telas contra docs/design.md, a arquitetura e as regras.
   REPROVADO: um ciclo de correção.
5. Vigia: antes de abrir cada subagente, leia o uso pelo app (ferramenta de uso do Claude, janelas
   "5-hour limit" e "Weekly · all models") e grave o JSON dela com
   `echo '<json>' | F:/dev/python/python.exe .claude/vigia/vigia.py atualizar`. Se uma ferramenta voltar
   com "vigia: ...", repita a mesma chamada. Nunca desligue nem contorne o vigia.
6. Decisão: o André está fora. Siga a opção recomendada e registre no relatório como
   `DECIDIDO: <o que era> | <opções> | <seguida> | <impacto>`.
7. Relatório final (no máximo 12 linhas): telas feitas, arquivos, analyze, testes, componentes privados
   criados, testes compartilhados que podem quebrar, DECIDIDO.

## Ambiente

Flutter 3.50.1 em `C:/dev/flutter/bin` (`export PATH="/c/dev/flutter/bin:$PATH"`). Android SDK em
`F:/dev/android-sdk`, JDK 21 em `F:/dev/jdk21`, Gradle em `F:/dev/gradle`. Emulador: AVD `controle_financeiro`
(`F:/dev/android-sdk/emulator/emulator.exe -avd controle_financeiro`, com `ANDROID_AVD_HOME=F:/dev/avd`),
adb em `F:/dev/android-sdk/platform-tools/adb.exe`. Dados de exemplo: `--dart-define=AMBIENTE=demo` (a conta
criada já vem com dois meses de lançamentos, limites e alertas). Não reformate os arquivos copiados da
arquitetura (pendencia.dart, ouvir_resultado.dart, com_pendencias.dart).
