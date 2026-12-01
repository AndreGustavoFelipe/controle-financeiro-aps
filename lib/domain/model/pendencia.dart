class Pendencia {
  const Pendencia({
    required this.campo,
    required this.mensagem,
    this.id,
    this.explicacao,
    this.solucoes = const [],
    this.bloqueia = true,
    this.antesDaTentativa = AntesDaTentativa.bloqueia,
    this.acoes = const {},
  });

  final Enum campo;            // o campo dono: constante do enum de campos da tela
  final int? id;               // numa lista, o registro dono
  final String mensagem;       // a frase curta sob o campo (~6 palavras, sem ponto)
  final String? explicacao;    // a ajuda do (?): o que aconteceu, com o número
  final List<String> solucoes; // "Possíveis soluções", da mais barata à mais cara
  final bool bloqueia;         // true trava a ação (vermelho); false só avisa (âmbar)
  final AntesDaTentativa antesDaTentativa;
  final Set<Enum> acoes;       // as ações que ela trava; vazio = todas

  Pendencia comoAviso() => Pendencia(
    campo: campo,
    id: id,
    mensagem: mensagem,
    explicacao: explicacao,
    solucoes: solucoes,
    bloqueia: false,
    acoes: acoes,
  );
}

enum AntesDaTentativa {
  oculta,   // obrigatório vazio: não acusa o erro que o usuário ainda não cometeu
  avisa,    // âmbar até a tentativa; depois trava
  bloqueia, // regra estourada: vermelho na hora (o padrão)
}

List<Pendencia> pendenciasVisiveis(
  final Iterable<Pendencia> conferidas,
  final Set<Enum> tentadas,
) => [
  for (final p in conferidas)
    if (!p.bloqueia ||
        p.antesDaTentativa == AntesDaTentativa.bloqueia ||
        _tentada(p, tentadas))
      p
    else if (p.antesDaTentativa == AntesDaTentativa.avisa)
      p.comoAviso(),
];

Pendencia? primeiroBloqueio(
  final Iterable<Pendencia> conferidas,
  final Enum acao,
) => conferidas
    .where((final p) => p.bloqueia && (p.acoes.isEmpty || p.acoes.contains(acao)))
    .firstOrNull;

bool _tentada(final Pendencia p, final Set<Enum> tentadas) =>
    p.acoes.isEmpty ? tentadas.isNotEmpty : p.acoes.any(tentadas.contains);
