# App de Controle Financeiro — regras do projeto

Protótipo Flutter do "Aplicativo de Controle Financeiro Pessoal com Análise de Gastos" (APS, UNIFEBE).
Prazo: sábado 05/12/2026, início da tarde. Um fluxo principal funcionando; o resto com "Será implementada em breve.".

## Fontes

- docs/arquitetura.md — a lei. Siga à risca. Se algo pedir para fugir dela, pare e pergunte antes.
- ops/DECISOES.md — o que o André decidiu. Decisão sem resposta não vale.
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

## Vigia

Se uma ferramenta voltar com "vigia: ...", é o limite de uso: repita a mesma chamada. Nunca desligue nem
contorne o vigia.
