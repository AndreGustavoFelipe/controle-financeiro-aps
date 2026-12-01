# Como colocar para rodar

## Antes

- Flutter 3.47+ (Dart 3.9+): `flutter --version`. Emulador Android funcionando. Git.
- Claude Code atualizado (`claude update`), logado na tua conta Pro do claude.ai (só assim aparecem os
  limites de 5 h e semana na barra).
- PC ligado na tomada e sem dormir enquanto trabalha (se dormir, tudo para).

## Passos

1. Crie a pasta do projeto e extraia o kit nela (inclui a pasta oculta `.claude`).
2. Na pasta:
   `git init`
   `git config user.name "Teu Nome"` e `git config user.email "teu-email"`
   `git add -A` e `git commit -m "kit de orquestração"`
3. Compile e teste o vigia:
   (vigia em Python desde a D17: nada a compilar)
   `F:/dev/python/python.exe .claude/vigia/vigia.py teste` → tem que dar "vigia teste: OK". Se der erro de compilação, me mande a saída.
4. Abra a sessão pai na pasta:
   `claude --model claude-opus-5-5 --effort medium --permission-mode auto`
   (sem o modo `auto`, use `--permission-mode acceptEdits`; aí ele pede confirmação para alguns comandos).
5. Confie na pasta quando o Claude Code perguntar (sem isso o hook e as permissões do projeto não valem).
6. Diga: `inicie`. A pai faz contigo a configuração inicial (ops/CONFIGURACAO.md): decisões pendentes,
   modelos e esforço, permissões, git, vigia. Depois começa pela spec 01.

## No dia a dia

- A barra de status mostra, por exemplo: `5h 42% (reset 01/12 18:30) | semana 71% (reset 02/12 00:00) | ctx 35%`.
- Em 95% (5 h ou semana), toda chamada espera o reset e depois segue sozinha; abrir sub-sessão espera já em 85%
  da janela de 5 h.
  Enquanto uma chamada espera, a barra mostra "PAUSADO até ...".
- Faixas do semanal (D12): abaixo de 85% segue o plano; de 85% a 95% só fecha o que está aberto; em 95%, para e
  te avisa.
- `F:/dev/python/python.exe .claude/vigia/vigia.py status` mostra o estado e as últimas pausas.
- Conferência visual: quando a pai disser "Conferir no emulador", rode `flutter run` (depois da spec 06,
  `flutter run --dart-define=AMBIENTE=demo`) e marque no ops/CONFERENCIA.md. Ajustes: escreva lá ou diga na sessão.
- Se fechar o terminal: abra com o mesmo comando e diga `continue` (a pai retoma pelo ops/ESTADO.md).
- Se o Claude Code mostrar o aviso de limite atingido (100%), depois do reset digite `continue`.
- GitHub: quando criar o repositório na tua conta pessoal, passe o endereço à pai; ela dá push a cada spec.

## Se algo der errado

- Barra ou hook não aparecem: `/hooks` e `/status` no Claude Code e `claude doctor` no terminal. A pai ajusta
  só a forma de chamar o vigia no `.claude/settings.json`.
- Desligar o vigia na emergência: apague o bloco `hooks` do `.claude/settings.json`.
