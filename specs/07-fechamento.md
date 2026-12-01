# Spec 07 — Fechamento do fluxo principal

Depende de: 06 (ou do ponto em que o orçamento semanal mandou fechar, §3 da 00). Decisões: D1.

## Etapa única (filha `executor`, depois um `revisor` final)

1. Pontas soltas: o que ficou pela metade passa a funcionar em versão reduzida ou vira `TelaEmBreve`
   ("acabar incompleto", D5). Nada quebrado na navegação: toda rota abre algo.
2. Varredura: travas da §10 verdes; nenhum `// ignore` sem motivo; nenhum TODO; comentários dentro da regra
   do projeto; componente sem uso sai; docs/system-design.md e o log de decisões em dia.
3. `docs/para-o-documento.md` (curto):
   - Rastreabilidade: RF01–RF26 → "funcional" (tela/rota, service, teste) ou "em breve".
   - 3.3.6 Operacionalidade: telas do fluxo principal na ordem de uso, com rota, RF, como chegar e qual print
     tirar (o André tira no emulador, ambiente demo).
   - 3.4.1 Testes: arquivos de teste, o que verificam (RF/RN), totais do `flutter test` e resultado do
     `flutter analyze`.
   - 3.3.5 Codificação: 3 trechos sugeridos (arquivo e linhas) com uma frase cada.
   - Ajustes do documento conforme a D1.

## Pronto quando

analyze limpo, testes verdes, revisor APROVADO, para-o-documento.md feito. Relatório final ao André:
o que funciona, o que está em breve, total de testes, pendências de conferência.
