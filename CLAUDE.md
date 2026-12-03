# App de Controle Financeiro — regras do projeto

Protótipo Flutter do "Aplicativo de Controle Financeiro Pessoal com Análise de Gastos" (APS, UNIFEBE).
Prazo: sábado 05/12/2026, início da tarde. Um fluxo principal funcionando; o resto com "Será implementada em breve.".

## Fontes

- docs/arquitetura.md — a lei. Siga à risca. Se algo pedir para fugir dela, siga a opção recomendada e anote (D15).
- ops/DECISOES.md — o que o André decidiu e o que foi decidido sozinho pela D15.
- docs/dominio.md — requisitos, regras, casos de uso e dicionário de dados (texto literal do documento A3).
- specs/ — a spec pai (00), as specs do fluxo principal (01..07) e os extras (specs/extras).
- docs/system-design.md — padrões do código e log de decisões (nasce na spec 01).

## Regras para todo código

- Nada fora da spec, nada de requisito inventado, nenhum pacote fora da stack sem decisão em ops/DECISOES.md.
- Comentários: só o de extrema importância (o porquê que o código não mostra). Nada de comentário com cara de
  IA: sem repetir o código, sem doc comment óbvio, sem banner, sem "Passo 1", sem citar spec ou requisito,
  sem emoji, sem TODO. Os comentários copiados da docs/arquitetura.md ficam. Na dúvida, sem comentário.
- Entrega só com `flutter analyze` limpo e `flutter test` verde. O visual quem confere é o André.
- Textos de tela em português do Brasil.

## Sessão pai

Se você é a conversa principal (não uma filha): leia specs/00-spec-pai.md e siga o loop dela.
Fale com o André só o essencial, curto, sem enrolação.

## Autonomia (D15, D16, D14)

- O André fica fora quase o tempo todo. Conferência, pergunta ou decisão: nunca pare para esperar. Siga a
  opção recomendada e anote em ops/DECISOES.md (seção "Decididas sem o André"): o que era, o impacto, as
  opções e qual foi seguida. Filha que devolver CONFLITO ou DÚVIDA: a pai escolhe a recomendada, anota e
  abre a filha seguinte com a escolha.
- Só compila quando necessário: nada de `flutter build` nem `flutter run` sem motivo; `flutter analyze` e
  `flutter test` continuam obrigatórios; build_runner só quando mexer em código gerado.
- Git: só commit local. Push só quando o André pedir.
- Emulador: desligado. Só liga quando o André pedir (03/12).

## Vigia

Se uma ferramenta voltar com "vigia: ...", é o limite de uso: repita a mesma chamada. Nunca desligue nem
contorne o vigia.
