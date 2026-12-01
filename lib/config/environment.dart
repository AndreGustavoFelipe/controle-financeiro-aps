enum Ambiente { dev, demo }

final Ambiente ambiente =
    Ambiente.values.asNameMap()[const String.fromEnvironment('AMBIENTE')] ??
    Ambiente.dev;
