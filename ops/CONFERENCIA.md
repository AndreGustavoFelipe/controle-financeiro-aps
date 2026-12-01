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

