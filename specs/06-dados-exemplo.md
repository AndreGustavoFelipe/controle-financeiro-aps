# Spec 06 — Dados de exemplo (ambiente demo, mínimo)

Para as telas do fluxo principal terem conteúdo nos prints do documento. Nenhum RF novo.
Depende de: 05. Decisões: D4.

## Dados

- `config/environment.dart` (`Ambiente.demo` por `--dart-define=AMBIENTE=demo`).
- `data/services/dados_exemplo_service.dart` — `DadosExemploService` (DAOs, OrcamentoService se existir,
  `agora`, semente fixa): `gerarPara(usuarioId)`, chamado pelo `ContaService.cadastrar` só no ambiente demo,
  na mesma transação do cadastro (só banco).
- Conteúdo, nos 2 meses até o `agora`: salário mensal e uma renda extra; 15 a 20 despesas nas categorias
  padrão; se a 04 estiver pronta, limites do mês atual em 3 categorias, um acima de 80% e outro acima de 100%,
  e `verificarLimites` do mês.
- Tudo por DAO e com regras válidas (RN01, RN02).

## Testes

Com `agora` fixo e ambiente demo: o cadastro gera os dados; quantidade determinística; alertas existem no mês
atual (se a 04 estiver pronta); no ambiente dev o cadastro não gera nada.

## Pronto quando

analyze limpo, testes verdes. Conferência: `flutter run --dart-define=AMBIENTE=demo`, criar conta e passar
pelas telas do fluxo principal.
