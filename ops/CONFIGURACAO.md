# Configuração inicial (a sessão pai conduz, com o André presente)

Feita uma vez, antes da spec 01. A pai roda o que pode e pede ao André os comandos `/` (só ele digita).
Ao terminar, a pai marca no ops/ESTADO.md "Configuração inicial: feita".

1. Decisões: a pai lista as que estão sem resposta em ops/DECISOES.md (D1, D6, D9, D10 e o caminho da D13)
   e pergunta numa mensagem só, com a recomendação de cada uma.
2. Modelos e esforço (D8):
   - André roda `/model`: precisa aparecer Opus 5.5 e Sonnet 5.5.
   - André roda `/agents`: precisam aparecer `executor` (Opus, high), `executor-forte` (Opus, xhigh) e
     `revisor` (Sonnet).
   - A sessão pai deve estar em Opus 5.5 com esforço medium (`/status`). Se não, André roda `/effort medium`.
   - Se algum modelo ou esforço não existir no Pro, a pai propõe o substituto e o André decide.
3. Permissões:
   - Pasta confiável (o Claude Code pergunta na primeira abertura).
   - Modo de permissão `auto` (`/status`). Se não existir, `acceptEdits` com a lista do `.claude/settings.json`.
   - André roda `/permissions` e confere a lista do projeto.
   - Abrir sub-sessão sem pedir confirmação (testar na spec 01).
   - Projeto de referência (D13): André informa o caminho; a pai põe em `.claude/settings.local.json`
     `{"permissions": {"additionalDirectories": ["C:/caminho/do/projeto"]}}`. Só leitura: nenhuma filha
     escreve lá.
4. Git: `git config user.name` e `git config user.email` preenchidos (dados do André). Remoto fica para depois.
5. Vigia:
   - `F:/dev/python/python.exe .claude/vigia/vigia.py teste` → "vigia teste: OK".
   - A pai troca, no `.claude/settings.json`, o comando da `statusLine` pelo caminho absoluto com barras `/`
     (pegue com `pwd`; ex.: `C:/Users/andre/projetos/controle_financeiro/vigia.py statusline`).
   - Depois da primeira resposta da sessão, a barra mostra 5h e semana e o `uso.json` existe.
   - André roda `/hooks`: aparece o PreToolUse do vigia.
   - Se a barra ou o hook não rodarem (Git Bash x PowerShell, aspas, caminho), a pai ajusta só a forma de chamar
     e registra no ESTADO. Não muda a lógica do vigia sem avisar o André.
6. Sub-sessão em primeiro plano: na spec 01, confirmar que a pai esperou a filha terminar. Se o Claude Code
   rodar em segundo plano mesmo assim, registrar no ESTADO e avisar o André.
7. SQLite nos testes: o primeiro teste da spec 01 mostra se o `flutter test` acha o SQLite no Windows.
