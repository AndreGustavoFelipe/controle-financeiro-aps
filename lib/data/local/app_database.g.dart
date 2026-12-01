// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsuariosTable extends Usuarios with TableInfo<$UsuariosTable, Usuario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 120,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 150,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _senhaHashMeta = const VerificationMeta(
    'senhaHash',
  );
  @override
  late final GeneratedColumn<String> senhaHash = GeneratedColumn<String>(
    'senha_hash',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _consentimentoEmMeta = const VerificationMeta(
    'consentimentoEm',
  );
  @override
  late final GeneratedColumn<DateTime> consentimentoEm =
      GeneratedColumn<DateTime>(
        'consentimento_em',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nome,
    email,
    senhaHash,
    consentimentoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuario';
  @override
  VerificationContext validateIntegrity(
    Insertable<Usuario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('senha_hash')) {
      context.handle(
        _senhaHashMeta,
        senhaHash.isAcceptableOrUnknown(data['senha_hash']!, _senhaHashMeta),
      );
    } else if (isInserting) {
      context.missing(_senhaHashMeta);
    }
    if (data.containsKey('consentimento_em')) {
      context.handle(
        _consentimentoEmMeta,
        consentimentoEm.isAcceptableOrUnknown(
          data['consentimento_em']!,
          _consentimentoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_consentimentoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Usuario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Usuario(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      senhaHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senha_hash'],
      )!,
      consentimentoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}consentimento_em'],
      )!,
    );
  }

  @override
  $UsuariosTable createAlias(String alias) {
    return $UsuariosTable(attachedDatabase, alias);
  }
}

class Usuario extends DataClass implements Insertable<Usuario> {
  final int id;
  final String nome;
  final String email;
  final String senhaHash;
  final DateTime consentimentoEm;
  const Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.senhaHash,
    required this.consentimentoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nome'] = Variable<String>(nome);
    map['email'] = Variable<String>(email);
    map['senha_hash'] = Variable<String>(senhaHash);
    map['consentimento_em'] = Variable<DateTime>(consentimentoEm);
    return map;
  }

  UsuariosCompanion toCompanion(bool nullToAbsent) {
    return UsuariosCompanion(
      id: Value(id),
      nome: Value(nome),
      email: Value(email),
      senhaHash: Value(senhaHash),
      consentimentoEm: Value(consentimentoEm),
    );
  }

  factory Usuario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Usuario(
      id: serializer.fromJson<int>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
      email: serializer.fromJson<String>(json['email']),
      senhaHash: serializer.fromJson<String>(json['senhaHash']),
      consentimentoEm: serializer.fromJson<DateTime>(json['consentimentoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nome': serializer.toJson<String>(nome),
      'email': serializer.toJson<String>(email),
      'senhaHash': serializer.toJson<String>(senhaHash),
      'consentimentoEm': serializer.toJson<DateTime>(consentimentoEm),
    };
  }

  Usuario copyWith({
    int? id,
    String? nome,
    String? email,
    String? senhaHash,
    DateTime? consentimentoEm,
  }) => Usuario(
    id: id ?? this.id,
    nome: nome ?? this.nome,
    email: email ?? this.email,
    senhaHash: senhaHash ?? this.senhaHash,
    consentimentoEm: consentimentoEm ?? this.consentimentoEm,
  );
  Usuario copyWithCompanion(UsuariosCompanion data) {
    return Usuario(
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
      email: data.email.present ? data.email.value : this.email,
      senhaHash: data.senhaHash.present ? data.senhaHash.value : this.senhaHash,
      consentimentoEm: data.consentimentoEm.present
          ? data.consentimentoEm.value
          : this.consentimentoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Usuario(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('email: $email, ')
          ..write('senhaHash: $senhaHash, ')
          ..write('consentimentoEm: $consentimentoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nome, email, senhaHash, consentimentoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Usuario &&
          other.id == this.id &&
          other.nome == this.nome &&
          other.email == this.email &&
          other.senhaHash == this.senhaHash &&
          other.consentimentoEm == this.consentimentoEm);
}

class UsuariosCompanion extends UpdateCompanion<Usuario> {
  final Value<int> id;
  final Value<String> nome;
  final Value<String> email;
  final Value<String> senhaHash;
  final Value<DateTime> consentimentoEm;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.email = const Value.absent(),
    this.senhaHash = const Value.absent(),
    this.consentimentoEm = const Value.absent(),
  });
  UsuariosCompanion.insert({
    this.id = const Value.absent(),
    required String nome,
    required String email,
    required String senhaHash,
    required DateTime consentimentoEm,
  }) : nome = Value(nome),
       email = Value(email),
       senhaHash = Value(senhaHash),
       consentimentoEm = Value(consentimentoEm);
  static Insertable<Usuario> custom({
    Expression<int>? id,
    Expression<String>? nome,
    Expression<String>? email,
    Expression<String>? senhaHash,
    Expression<DateTime>? consentimentoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (email != null) 'email': email,
      if (senhaHash != null) 'senha_hash': senhaHash,
      if (consentimentoEm != null) 'consentimento_em': consentimentoEm,
    });
  }

  UsuariosCompanion copyWith({
    Value<int>? id,
    Value<String>? nome,
    Value<String>? email,
    Value<String>? senhaHash,
    Value<DateTime>? consentimentoEm,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      senhaHash: senhaHash ?? this.senhaHash,
      consentimentoEm: consentimentoEm ?? this.consentimentoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (senhaHash.present) {
      map['senha_hash'] = Variable<String>(senhaHash.value);
    }
    if (consentimentoEm.present) {
      map['consentimento_em'] = Variable<DateTime>(consentimentoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosCompanion(')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('email: $email, ')
          ..write('senhaHash: $senhaHash, ')
          ..write('consentimentoEm: $consentimentoEm')
          ..write(')'))
        .toString();
  }
}

class $CategoriasTable extends Categorias
    with TableInfo<$CategoriasTable, Categoria> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuario (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 60,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoLancamento, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoLancamento>($CategoriasTable.$convertertipo);
  static const VerificationMeta _ativaMeta = const VerificationMeta('ativa');
  @override
  late final GeneratedColumn<bool> ativa = GeneratedColumn<bool>(
    'ativa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativa" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [id, usuarioId, nome, tipo, ativa];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categoria';
  @override
  VerificationContext validateIntegrity(
    Insertable<Categoria> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('ativa')) {
      context.handle(
        _ativaMeta,
        ativa.isAcceptableOrUnknown(data['ativa']!, _ativaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {usuarioId, nome, tipo},
  ];
  @override
  Categoria map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Categoria(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      tipo: $CategoriasTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      ativa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativa'],
      )!,
    );
  }

  @override
  $CategoriasTable createAlias(String alias) {
    return $CategoriasTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoLancamento, String, String> $convertertipo =
      const EnumNameConverter<TipoLancamento>(TipoLancamento.values);
}

class Categoria extends DataClass implements Insertable<Categoria> {
  final int id;
  final int usuarioId;
  final String nome;
  final TipoLancamento tipo;
  final bool ativa;
  const Categoria({
    required this.id,
    required this.usuarioId,
    required this.nome,
    required this.tipo,
    required this.ativa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    map['nome'] = Variable<String>(nome);
    {
      map['tipo'] = Variable<String>(
        $CategoriasTable.$convertertipo.toSql(tipo),
      );
    }
    map['ativa'] = Variable<bool>(ativa);
    return map;
  }

  CategoriasCompanion toCompanion(bool nullToAbsent) {
    return CategoriasCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      nome: Value(nome),
      tipo: Value(tipo),
      ativa: Value(ativa),
    );
  }

  factory Categoria.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Categoria(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      nome: serializer.fromJson<String>(json['nome']),
      tipo: $CategoriasTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      ativa: serializer.fromJson<bool>(json['ativa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'nome': serializer.toJson<String>(nome),
      'tipo': serializer.toJson<String>(
        $CategoriasTable.$convertertipo.toJson(tipo),
      ),
      'ativa': serializer.toJson<bool>(ativa),
    };
  }

  Categoria copyWith({
    int? id,
    int? usuarioId,
    String? nome,
    TipoLancamento? tipo,
    bool? ativa,
  }) => Categoria(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    nome: nome ?? this.nome,
    tipo: tipo ?? this.tipo,
    ativa: ativa ?? this.ativa,
  );
  Categoria copyWithCompanion(CategoriasCompanion data) {
    return Categoria(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      nome: data.nome.present ? data.nome.value : this.nome,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      ativa: data.ativa.present ? data.ativa.value : this.ativa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Categoria(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('ativa: $ativa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, usuarioId, nome, tipo, ativa);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Categoria &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.nome == this.nome &&
          other.tipo == this.tipo &&
          other.ativa == this.ativa);
}

class CategoriasCompanion extends UpdateCompanion<Categoria> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<String> nome;
  final Value<TipoLancamento> tipo;
  final Value<bool> ativa;
  const CategoriasCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.nome = const Value.absent(),
    this.tipo = const Value.absent(),
    this.ativa = const Value.absent(),
  });
  CategoriasCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    required String nome,
    required TipoLancamento tipo,
    this.ativa = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       nome = Value(nome),
       tipo = Value(tipo);
  static Insertable<Categoria> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<String>? nome,
    Expression<String>? tipo,
    Expression<bool>? ativa,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (nome != null) 'nome': nome,
      if (tipo != null) 'tipo': tipo,
      if (ativa != null) 'ativa': ativa,
    });
  }

  CategoriasCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<String>? nome,
    Value<TipoLancamento>? tipo,
    Value<bool>? ativa,
  }) {
    return CategoriasCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      nome: nome ?? this.nome,
      tipo: tipo ?? this.tipo,
      ativa: ativa ?? this.ativa,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $CategoriasTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (ativa.present) {
      map['ativa'] = Variable<bool>(ativa.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriasCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nome: $nome, ')
          ..write('tipo: $tipo, ')
          ..write('ativa: $ativa')
          ..write(')'))
        .toString();
  }
}

class $LancamentosTable extends Lancamentos
    with TableInfo<$LancamentosTable, Lancamento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LancamentosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuario (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categoria (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> valor =
      GeneratedColumn<String>(
        'valor',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Decimal>($LancamentosTable.$convertervalor);
  static const VerificationMeta _dataLancamentoMeta = const VerificationMeta(
    'dataLancamento',
  );
  @override
  late final GeneratedColumn<DateTime> dataLancamento =
      GeneratedColumn<DateTime>(
        'data_lancamento',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 140),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    categoriaId,
    valor,
    dataLancamento,
    descricao,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lancamento';
  @override
  VerificationContext validateIntegrity(
    Insertable<Lancamento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('data_lancamento')) {
      context.handle(
        _dataLancamentoMeta,
        dataLancamento.isAcceptableOrUnknown(
          data['data_lancamento']!,
          _dataLancamentoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dataLancamentoMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Lancamento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Lancamento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      )!,
      valor: $LancamentosTable.$convertervalor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}valor'],
        )!,
      ),
      dataLancamento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data_lancamento'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      ),
    );
  }

  @override
  $LancamentosTable createAlias(String alias) {
    return $LancamentosTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $convertervalor =
      const DecimalConverter();
}

class Lancamento extends DataClass implements Insertable<Lancamento> {
  final int id;
  final int usuarioId;
  final int categoriaId;
  final Decimal valor;
  final DateTime dataLancamento;
  final String? descricao;
  const Lancamento({
    required this.id,
    required this.usuarioId,
    required this.categoriaId,
    required this.valor,
    required this.dataLancamento,
    this.descricao,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    map['categoria_id'] = Variable<int>(categoriaId);
    {
      map['valor'] = Variable<String>(
        $LancamentosTable.$convertervalor.toSql(valor),
      );
    }
    map['data_lancamento'] = Variable<DateTime>(dataLancamento);
    if (!nullToAbsent || descricao != null) {
      map['descricao'] = Variable<String>(descricao);
    }
    return map;
  }

  LancamentosCompanion toCompanion(bool nullToAbsent) {
    return LancamentosCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      categoriaId: Value(categoriaId),
      valor: Value(valor),
      dataLancamento: Value(dataLancamento),
      descricao: descricao == null && nullToAbsent
          ? const Value.absent()
          : Value(descricao),
    );
  }

  factory Lancamento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Lancamento(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      categoriaId: serializer.fromJson<int>(json['categoriaId']),
      valor: serializer.fromJson<Decimal>(json['valor']),
      dataLancamento: serializer.fromJson<DateTime>(json['dataLancamento']),
      descricao: serializer.fromJson<String?>(json['descricao']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'categoriaId': serializer.toJson<int>(categoriaId),
      'valor': serializer.toJson<Decimal>(valor),
      'dataLancamento': serializer.toJson<DateTime>(dataLancamento),
      'descricao': serializer.toJson<String?>(descricao),
    };
  }

  Lancamento copyWith({
    int? id,
    int? usuarioId,
    int? categoriaId,
    Decimal? valor,
    DateTime? dataLancamento,
    Value<String?> descricao = const Value.absent(),
  }) => Lancamento(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    categoriaId: categoriaId ?? this.categoriaId,
    valor: valor ?? this.valor,
    dataLancamento: dataLancamento ?? this.dataLancamento,
    descricao: descricao.present ? descricao.value : this.descricao,
  );
  Lancamento copyWithCompanion(LancamentosCompanion data) {
    return Lancamento(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      valor: data.valor.present ? data.valor.value : this.valor,
      dataLancamento: data.dataLancamento.present
          ? data.dataLancamento.value
          : this.dataLancamento,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Lancamento(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('valor: $valor, ')
          ..write('dataLancamento: $dataLancamento, ')
          ..write('descricao: $descricao')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, usuarioId, categoriaId, valor, dataLancamento, descricao);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Lancamento &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.categoriaId == this.categoriaId &&
          other.valor == this.valor &&
          other.dataLancamento == this.dataLancamento &&
          other.descricao == this.descricao);
}

class LancamentosCompanion extends UpdateCompanion<Lancamento> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<int> categoriaId;
  final Value<Decimal> valor;
  final Value<DateTime> dataLancamento;
  final Value<String?> descricao;
  const LancamentosCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.valor = const Value.absent(),
    this.dataLancamento = const Value.absent(),
    this.descricao = const Value.absent(),
  });
  LancamentosCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    required int categoriaId,
    required Decimal valor,
    required DateTime dataLancamento,
    this.descricao = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       categoriaId = Value(categoriaId),
       valor = Value(valor),
       dataLancamento = Value(dataLancamento);
  static Insertable<Lancamento> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<int>? categoriaId,
    Expression<String>? valor,
    Expression<DateTime>? dataLancamento,
    Expression<String>? descricao,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (valor != null) 'valor': valor,
      if (dataLancamento != null) 'data_lancamento': dataLancamento,
      if (descricao != null) 'descricao': descricao,
    });
  }

  LancamentosCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<int>? categoriaId,
    Value<Decimal>? valor,
    Value<DateTime>? dataLancamento,
    Value<String?>? descricao,
  }) {
    return LancamentosCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      categoriaId: categoriaId ?? this.categoriaId,
      valor: valor ?? this.valor,
      dataLancamento: dataLancamento ?? this.dataLancamento,
      descricao: descricao ?? this.descricao,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(
        $LancamentosTable.$convertervalor.toSql(valor.value),
      );
    }
    if (dataLancamento.present) {
      map['data_lancamento'] = Variable<DateTime>(dataLancamento.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LancamentosCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('valor: $valor, ')
          ..write('dataLancamento: $dataLancamento, ')
          ..write('descricao: $descricao')
          ..write(')'))
        .toString();
  }
}

class $LimitesOrcamentoTable extends LimitesOrcamento
    with TableInfo<$LimitesOrcamentoTable, LimiteOrcamento> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LimitesOrcamentoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuario (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categoria (id)',
    ),
  );
  static const VerificationMeta _competenciaMeta = const VerificationMeta(
    'competencia',
  );
  @override
  late final GeneratedColumn<DateTime> competencia = GeneratedColumn<DateTime>(
    'competencia',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Decimal, String> limite =
      GeneratedColumn<String>(
        'limite',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Decimal>($LimitesOrcamentoTable.$converterlimite);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    categoriaId,
    competencia,
    limite,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'limite_orcamento';
  @override
  VerificationContext validateIntegrity(
    Insertable<LimiteOrcamento> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaIdMeta);
    }
    if (data.containsKey('competencia')) {
      context.handle(
        _competenciaMeta,
        competencia.isAcceptableOrUnknown(
          data['competencia']!,
          _competenciaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competenciaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {usuarioId, categoriaId, competencia},
  ];
  @override
  LimiteOrcamento map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LimiteOrcamento(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      )!,
      competencia: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}competencia'],
      )!,
      limite: $LimitesOrcamentoTable.$converterlimite.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}limite'],
        )!,
      ),
    );
  }

  @override
  $LimitesOrcamentoTable createAlias(String alias) {
    return $LimitesOrcamentoTable(attachedDatabase, alias);
  }

  static TypeConverter<Decimal, String> $converterlimite =
      const DecimalConverter();
}

class LimiteOrcamento extends DataClass implements Insertable<LimiteOrcamento> {
  final int id;
  final int usuarioId;
  final int categoriaId;
  final DateTime competencia;
  final Decimal limite;
  const LimiteOrcamento({
    required this.id,
    required this.usuarioId,
    required this.categoriaId,
    required this.competencia,
    required this.limite,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    map['categoria_id'] = Variable<int>(categoriaId);
    map['competencia'] = Variable<DateTime>(competencia);
    {
      map['limite'] = Variable<String>(
        $LimitesOrcamentoTable.$converterlimite.toSql(limite),
      );
    }
    return map;
  }

  LimitesOrcamentoCompanion toCompanion(bool nullToAbsent) {
    return LimitesOrcamentoCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      categoriaId: Value(categoriaId),
      competencia: Value(competencia),
      limite: Value(limite),
    );
  }

  factory LimiteOrcamento.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LimiteOrcamento(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      categoriaId: serializer.fromJson<int>(json['categoriaId']),
      competencia: serializer.fromJson<DateTime>(json['competencia']),
      limite: serializer.fromJson<Decimal>(json['limite']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'categoriaId': serializer.toJson<int>(categoriaId),
      'competencia': serializer.toJson<DateTime>(competencia),
      'limite': serializer.toJson<Decimal>(limite),
    };
  }

  LimiteOrcamento copyWith({
    int? id,
    int? usuarioId,
    int? categoriaId,
    DateTime? competencia,
    Decimal? limite,
  }) => LimiteOrcamento(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    categoriaId: categoriaId ?? this.categoriaId,
    competencia: competencia ?? this.competencia,
    limite: limite ?? this.limite,
  );
  LimiteOrcamento copyWithCompanion(LimitesOrcamentoCompanion data) {
    return LimiteOrcamento(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      competencia: data.competencia.present
          ? data.competencia.value
          : this.competencia,
      limite: data.limite.present ? data.limite.value : this.limite,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LimiteOrcamento(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('competencia: $competencia, ')
          ..write('limite: $limite')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, usuarioId, categoriaId, competencia, limite);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LimiteOrcamento &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.categoriaId == this.categoriaId &&
          other.competencia == this.competencia &&
          other.limite == this.limite);
}

class LimitesOrcamentoCompanion extends UpdateCompanion<LimiteOrcamento> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<int> categoriaId;
  final Value<DateTime> competencia;
  final Value<Decimal> limite;
  const LimitesOrcamentoCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.competencia = const Value.absent(),
    this.limite = const Value.absent(),
  });
  LimitesOrcamentoCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    required int categoriaId,
    required DateTime competencia,
    required Decimal limite,
  }) : usuarioId = Value(usuarioId),
       categoriaId = Value(categoriaId),
       competencia = Value(competencia),
       limite = Value(limite);
  static Insertable<LimiteOrcamento> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<int>? categoriaId,
    Expression<DateTime>? competencia,
    Expression<String>? limite,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (competencia != null) 'competencia': competencia,
      if (limite != null) 'limite': limite,
    });
  }

  LimitesOrcamentoCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<int>? categoriaId,
    Value<DateTime>? competencia,
    Value<Decimal>? limite,
  }) {
    return LimitesOrcamentoCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      categoriaId: categoriaId ?? this.categoriaId,
      competencia: competencia ?? this.competencia,
      limite: limite ?? this.limite,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (competencia.present) {
      map['competencia'] = Variable<DateTime>(competencia.value);
    }
    if (limite.present) {
      map['limite'] = Variable<String>(
        $LimitesOrcamentoTable.$converterlimite.toSql(limite.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LimitesOrcamentoCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('competencia: $competencia, ')
          ..write('limite: $limite')
          ..write(')'))
        .toString();
  }
}

class $AlertasTable extends Alertas with TableInfo<$AlertasTable, Alerta> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuario (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _categoriaIdMeta = const VerificationMeta(
    'categoriaId',
  );
  @override
  late final GeneratedColumn<int> categoriaId = GeneratedColumn<int>(
    'categoria_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categoria (id)',
    ),
  );
  static const VerificationMeta _competenciaMeta = const VerificationMeta(
    'competencia',
  );
  @override
  late final GeneratedColumn<DateTime> competencia = GeneratedColumn<DateTime>(
    'competencia',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<FaixaAlerta, int> faixa =
      GeneratedColumn<int>(
        'faixa',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<FaixaAlerta>($AlertasTable.$converterfaixa);
  static const VerificationMeta _geradoEmMeta = const VerificationMeta(
    'geradoEm',
  );
  @override
  late final GeneratedColumn<DateTime> geradoEm = GeneratedColumn<DateTime>(
    'gerado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    categoriaId,
    competencia,
    faixa,
    geradoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alerta';
  @override
  VerificationContext validateIntegrity(
    Insertable<Alerta> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('categoria_id')) {
      context.handle(
        _categoriaIdMeta,
        categoriaId.isAcceptableOrUnknown(
          data['categoria_id']!,
          _categoriaIdMeta,
        ),
      );
    }
    if (data.containsKey('competencia')) {
      context.handle(
        _competenciaMeta,
        competencia.isAcceptableOrUnknown(
          data['competencia']!,
          _competenciaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_competenciaMeta);
    }
    if (data.containsKey('gerado_em')) {
      context.handle(
        _geradoEmMeta,
        geradoEm.isAcceptableOrUnknown(data['gerado_em']!, _geradoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_geradoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {usuarioId, competencia, categoriaId, faixa},
  ];
  @override
  Alerta map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Alerta(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      categoriaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}categoria_id'],
      ),
      competencia: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}competencia'],
      )!,
      faixa: $AlertasTable.$converterfaixa.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}faixa'],
        )!,
      ),
      geradoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}gerado_em'],
      )!,
    );
  }

  @override
  $AlertasTable createAlias(String alias) {
    return $AlertasTable(attachedDatabase, alias);
  }

  static TypeConverter<FaixaAlerta, int> $converterfaixa =
      const FaixaAlertaConverter();
}

class Alerta extends DataClass implements Insertable<Alerta> {
  final int id;
  final int usuarioId;
  final int? categoriaId;
  final DateTime competencia;
  final FaixaAlerta faixa;
  final DateTime geradoEm;
  const Alerta({
    required this.id,
    required this.usuarioId,
    this.categoriaId,
    required this.competencia,
    required this.faixa,
    required this.geradoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    if (!nullToAbsent || categoriaId != null) {
      map['categoria_id'] = Variable<int>(categoriaId);
    }
    map['competencia'] = Variable<DateTime>(competencia);
    {
      map['faixa'] = Variable<int>($AlertasTable.$converterfaixa.toSql(faixa));
    }
    map['gerado_em'] = Variable<DateTime>(geradoEm);
    return map;
  }

  AlertasCompanion toCompanion(bool nullToAbsent) {
    return AlertasCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      categoriaId: categoriaId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoriaId),
      competencia: Value(competencia),
      faixa: Value(faixa),
      geradoEm: Value(geradoEm),
    );
  }

  factory Alerta.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Alerta(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      categoriaId: serializer.fromJson<int?>(json['categoriaId']),
      competencia: serializer.fromJson<DateTime>(json['competencia']),
      faixa: serializer.fromJson<FaixaAlerta>(json['faixa']),
      geradoEm: serializer.fromJson<DateTime>(json['geradoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'categoriaId': serializer.toJson<int?>(categoriaId),
      'competencia': serializer.toJson<DateTime>(competencia),
      'faixa': serializer.toJson<FaixaAlerta>(faixa),
      'geradoEm': serializer.toJson<DateTime>(geradoEm),
    };
  }

  Alerta copyWith({
    int? id,
    int? usuarioId,
    Value<int?> categoriaId = const Value.absent(),
    DateTime? competencia,
    FaixaAlerta? faixa,
    DateTime? geradoEm,
  }) => Alerta(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    categoriaId: categoriaId.present ? categoriaId.value : this.categoriaId,
    competencia: competencia ?? this.competencia,
    faixa: faixa ?? this.faixa,
    geradoEm: geradoEm ?? this.geradoEm,
  );
  Alerta copyWithCompanion(AlertasCompanion data) {
    return Alerta(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      categoriaId: data.categoriaId.present
          ? data.categoriaId.value
          : this.categoriaId,
      competencia: data.competencia.present
          ? data.competencia.value
          : this.competencia,
      faixa: data.faixa.present ? data.faixa.value : this.faixa,
      geradoEm: data.geradoEm.present ? data.geradoEm.value : this.geradoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Alerta(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('competencia: $competencia, ')
          ..write('faixa: $faixa, ')
          ..write('geradoEm: $geradoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, usuarioId, categoriaId, competencia, faixa, geradoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Alerta &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.categoriaId == this.categoriaId &&
          other.competencia == this.competencia &&
          other.faixa == this.faixa &&
          other.geradoEm == this.geradoEm);
}

class AlertasCompanion extends UpdateCompanion<Alerta> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<int?> categoriaId;
  final Value<DateTime> competencia;
  final Value<FaixaAlerta> faixa;
  final Value<DateTime> geradoEm;
  const AlertasCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.categoriaId = const Value.absent(),
    this.competencia = const Value.absent(),
    this.faixa = const Value.absent(),
    this.geradoEm = const Value.absent(),
  });
  AlertasCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    this.categoriaId = const Value.absent(),
    required DateTime competencia,
    required FaixaAlerta faixa,
    required DateTime geradoEm,
  }) : usuarioId = Value(usuarioId),
       competencia = Value(competencia),
       faixa = Value(faixa),
       geradoEm = Value(geradoEm);
  static Insertable<Alerta> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<int>? categoriaId,
    Expression<DateTime>? competencia,
    Expression<int>? faixa,
    Expression<DateTime>? geradoEm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (categoriaId != null) 'categoria_id': categoriaId,
      if (competencia != null) 'competencia': competencia,
      if (faixa != null) 'faixa': faixa,
      if (geradoEm != null) 'gerado_em': geradoEm,
    });
  }

  AlertasCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<int?>? categoriaId,
    Value<DateTime>? competencia,
    Value<FaixaAlerta>? faixa,
    Value<DateTime>? geradoEm,
  }) {
    return AlertasCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      categoriaId: categoriaId ?? this.categoriaId,
      competencia: competencia ?? this.competencia,
      faixa: faixa ?? this.faixa,
      geradoEm: geradoEm ?? this.geradoEm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (categoriaId.present) {
      map['categoria_id'] = Variable<int>(categoriaId.value);
    }
    if (competencia.present) {
      map['competencia'] = Variable<DateTime>(competencia.value);
    }
    if (faixa.present) {
      map['faixa'] = Variable<int>(
        $AlertasTable.$converterfaixa.toSql(faixa.value),
      );
    }
    if (geradoEm.present) {
      map['gerado_em'] = Variable<DateTime>(geradoEm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertasCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('categoriaId: $categoriaId, ')
          ..write('competencia: $competencia, ')
          ..write('faixa: $faixa, ')
          ..write('geradoEm: $geradoEm')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $CategoriasTable categorias = $CategoriasTable(this);
  late final $LancamentosTable lancamentos = $LancamentosTable(this);
  late final $LimitesOrcamentoTable limitesOrcamento = $LimitesOrcamentoTable(
    this,
  );
  late final $AlertasTable alertas = $AlertasTable(this);
  late final UsuarioDao usuarioDao = UsuarioDao(this as AppDatabase);
  late final CategoriaDao categoriaDao = CategoriaDao(this as AppDatabase);
  late final LancamentoDao lancamentoDao = LancamentoDao(this as AppDatabase);
  late final LimiteDao limiteDao = LimiteDao(this as AppDatabase);
  late final AlertaDao alertaDao = AlertaDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    usuarios,
    categorias,
    lancamentos,
    limitesOrcamento,
    alertas,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuario',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('categoria', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuario',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('lancamento', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuario',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('limite_orcamento', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'usuario',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('alerta', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UsuariosTableCreateCompanionBuilder =
    UsuariosCompanion Function({
      Value<int> id,
      required String nome,
      required String email,
      required String senhaHash,
      required DateTime consentimentoEm,
    });
typedef $$UsuariosTableUpdateCompanionBuilder =
    UsuariosCompanion Function({
      Value<int> id,
      Value<String> nome,
      Value<String> email,
      Value<String> senhaHash,
      Value<DateTime> consentimentoEm,
    });

final class $$UsuariosTableReferences
    extends BaseReferences<_$AppDatabase, $UsuariosTable, Usuario> {
  $$UsuariosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CategoriasTable, List<Categoria>>
  _categoriasRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.categorias,
    aliasName: 'usuario__id__categoria__usuario_id',
  );

  $$CategoriasTableProcessedTableManager get categoriasRefs {
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_categoriasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LancamentosTable, List<Lancamento>>
  _lancamentosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lancamentos,
    aliasName: 'usuario__id__lancamento__usuario_id',
  );

  $$LancamentosTableProcessedTableManager get lancamentosRefs {
    final manager = $$LancamentosTableTableManager(
      $_db,
      $_db.lancamentos,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lancamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LimitesOrcamentoTable, List<LimiteOrcamento>>
  _limitesOrcamentoRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.limitesOrcamento,
    aliasName: 'usuario__id__limite_orcamento__usuario_id',
  );

  $$LimitesOrcamentoTableProcessedTableManager get limitesOrcamentoRefs {
    final manager = $$LimitesOrcamentoTableTableManager(
      $_db,
      $_db.limitesOrcamento,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _limitesOrcamentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlertasTable, List<Alerta>> _alertasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alertas,
    aliasName: 'usuario__id__alerta__usuario_id',
  );

  $$AlertasTableProcessedTableManager get alertasRefs {
    final manager = $$AlertasTableTableManager(
      $_db,
      $_db.alertas,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsuariosTableFilterComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senhaHash => $composableBuilder(
    column: $table.senhaHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get consentimentoEm => $composableBuilder(
    column: $table.consentimentoEm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> categoriasRefs(
    Expression<bool> Function($$CategoriasTableFilterComposer f) f,
  ) {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> lancamentosRefs(
    Expression<bool> Function($$LancamentosTableFilterComposer f) f,
  ) {
    final $$LancamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lancamentos,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancamentosTableFilterComposer(
            $db: $db,
            $table: $db.lancamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> limitesOrcamentoRefs(
    Expression<bool> Function($$LimitesOrcamentoTableFilterComposer f) f,
  ) {
    final $$LimitesOrcamentoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.limitesOrcamento,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LimitesOrcamentoTableFilterComposer(
            $db: $db,
            $table: $db.limitesOrcamento,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertasRefs(
    Expression<bool> Function($$AlertasTableFilterComposer f) f,
  ) {
    final $$AlertasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertas,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertasTableFilterComposer(
            $db: $db,
            $table: $db.alertas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableOrderingComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senhaHash => $composableBuilder(
    column: $table.senhaHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get consentimentoEm => $composableBuilder(
    column: $table.consentimentoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsuariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get senhaHash =>
      $composableBuilder(column: $table.senhaHash, builder: (column) => column);

  GeneratedColumn<DateTime> get consentimentoEm => $composableBuilder(
    column: $table.consentimentoEm,
    builder: (column) => column,
  );

  Expression<T> categoriasRefs<T extends Object>(
    Expression<T> Function($$CategoriasTableAnnotationComposer a) f,
  ) {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> lancamentosRefs<T extends Object>(
    Expression<T> Function($$LancamentosTableAnnotationComposer a) f,
  ) {
    final $$LancamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lancamentos,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.lancamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> limitesOrcamentoRefs<T extends Object>(
    Expression<T> Function($$LimitesOrcamentoTableAnnotationComposer a) f,
  ) {
    final $$LimitesOrcamentoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.limitesOrcamento,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LimitesOrcamentoTableAnnotationComposer(
            $db: $db,
            $table: $db.limitesOrcamento,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alertasRefs<T extends Object>(
    Expression<T> Function($$AlertasTableAnnotationComposer a) f,
  ) {
    final $$AlertasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertas,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertasTableAnnotationComposer(
            $db: $db,
            $table: $db.alertas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsuariosTable,
          Usuario,
          $$UsuariosTableFilterComposer,
          $$UsuariosTableOrderingComposer,
          $$UsuariosTableAnnotationComposer,
          $$UsuariosTableCreateCompanionBuilder,
          $$UsuariosTableUpdateCompanionBuilder,
          (Usuario, $$UsuariosTableReferences),
          Usuario,
          PrefetchHooks Function({
            bool categoriasRefs,
            bool lancamentosRefs,
            bool limitesOrcamentoRefs,
            bool alertasRefs,
          })
        > {
  $$UsuariosTableTableManager(_$AppDatabase db, $UsuariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> senhaHash = const Value.absent(),
                Value<DateTime> consentimentoEm = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                nome: nome,
                email: email,
                senhaHash: senhaHash,
                consentimentoEm: consentimentoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nome,
                required String email,
                required String senhaHash,
                required DateTime consentimentoEm,
              }) => UsuariosCompanion.insert(
                id: id,
                nome: nome,
                email: email,
                senhaHash: senhaHash,
                consentimentoEm: consentimentoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosTable, Usuario>(table),
                  $$UsuariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoriasRefs = false,
                lancamentosRefs = false,
                limitesOrcamentoRefs = false,
                alertasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (categoriasRefs) db.categorias,
                    if (lancamentosRefs) db.lancamentos,
                    if (limitesOrcamentoRefs) db.limitesOrcamento,
                    if (alertasRefs) db.alertas,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (categoriasRefs)
                        await $_getPrefetchedDataByColumns<
                          Usuario,
                          $UsuariosTable,
                          Categoria,
                          $CategoriasTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._categoriasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).categoriasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (lancamentosRefs)
                        await $_getPrefetchedDataByColumns<
                          Usuario,
                          $UsuariosTable,
                          Lancamento,
                          $LancamentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._lancamentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).lancamentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (limitesOrcamentoRefs)
                        await $_getPrefetchedDataByColumns<
                          Usuario,
                          $UsuariosTable,
                          LimiteOrcamento,
                          $LimitesOrcamentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._limitesOrcamentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).limitesOrcamentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (alertasRefs)
                        await $_getPrefetchedDataByColumns<
                          Usuario,
                          $UsuariosTable,
                          Alerta,
                          $AlertasTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._alertasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).alertasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsuariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsuariosTable,
      Usuario,
      $$UsuariosTableFilterComposer,
      $$UsuariosTableOrderingComposer,
      $$UsuariosTableAnnotationComposer,
      $$UsuariosTableCreateCompanionBuilder,
      $$UsuariosTableUpdateCompanionBuilder,
      (Usuario, $$UsuariosTableReferences),
      Usuario,
      PrefetchHooks Function({
        bool categoriasRefs,
        bool lancamentosRefs,
        bool limitesOrcamentoRefs,
        bool alertasRefs,
      })
    >;
typedef $$CategoriasTableCreateCompanionBuilder =
    CategoriasCompanion Function({
      Value<int> id,
      required int usuarioId,
      required String nome,
      required TipoLancamento tipo,
      Value<bool> ativa,
    });
typedef $$CategoriasTableUpdateCompanionBuilder =
    CategoriasCompanion Function({
      Value<int> id,
      Value<int> usuarioId,
      Value<String> nome,
      Value<TipoLancamento> tipo,
      Value<bool> ativa,
    });

final class $$CategoriasTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriasTable, Categoria> {
  $$CategoriasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AppDatabase db) =>
      db.usuarios.createAlias('categoria__usuario_id__usuario__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$LancamentosTable, List<Lancamento>>
  _lancamentosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lancamentos,
    aliasName: 'categoria__id__lancamento__categoria_id',
  );

  $$LancamentosTableProcessedTableManager get lancamentosRefs {
    final manager = $$LancamentosTableTableManager(
      $_db,
      $_db.lancamentos,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lancamentosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LimitesOrcamentoTable, List<LimiteOrcamento>>
  _limitesOrcamentoRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.limitesOrcamento,
    aliasName: 'categoria__id__limite_orcamento__categoria_id',
  );

  $$LimitesOrcamentoTableProcessedTableManager get limitesOrcamentoRefs {
    final manager = $$LimitesOrcamentoTableTableManager(
      $_db,
      $_db.limitesOrcamento,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _limitesOrcamentoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlertasTable, List<Alerta>> _alertasRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.alertas,
    aliasName: 'categoria__id__alerta__categoria_id',
  );

  $$AlertasTableProcessedTableManager get alertasRefs {
    final manager = $$AlertasTableTableManager(
      $_db,
      $_db.alertas,
    ).filter((f) => f.categoriaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertasRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriasTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoLancamento, TipoLancamento, String>
  get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get ativa => $composableBuilder(
    column: $table.ativa,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> lancamentosRefs(
    Expression<bool> Function($$LancamentosTableFilterComposer f) f,
  ) {
    final $$LancamentosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lancamentos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancamentosTableFilterComposer(
            $db: $db,
            $table: $db.lancamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> limitesOrcamentoRefs(
    Expression<bool> Function($$LimitesOrcamentoTableFilterComposer f) f,
  ) {
    final $$LimitesOrcamentoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.limitesOrcamento,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LimitesOrcamentoTableFilterComposer(
            $db: $db,
            $table: $db.limitesOrcamento,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertasRefs(
    Expression<bool> Function($$AlertasTableFilterComposer f) f,
  ) {
    final $$AlertasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertas,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertasTableFilterComposer(
            $db: $db,
            $table: $db.alertas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativa => $composableBuilder(
    column: $table.ativa,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoriasTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriasTable> {
  $$CategoriasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TipoLancamento, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<bool> get ativa =>
      $composableBuilder(column: $table.ativa, builder: (column) => column);

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> lancamentosRefs<T extends Object>(
    Expression<T> Function($$LancamentosTableAnnotationComposer a) f,
  ) {
    final $$LancamentosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lancamentos,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancamentosTableAnnotationComposer(
            $db: $db,
            $table: $db.lancamentos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> limitesOrcamentoRefs<T extends Object>(
    Expression<T> Function($$LimitesOrcamentoTableAnnotationComposer a) f,
  ) {
    final $$LimitesOrcamentoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.limitesOrcamento,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LimitesOrcamentoTableAnnotationComposer(
            $db: $db,
            $table: $db.limitesOrcamento,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alertasRefs<T extends Object>(
    Expression<T> Function($$AlertasTableAnnotationComposer a) f,
  ) {
    final $$AlertasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertas,
      getReferencedColumn: (t) => t.categoriaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertasTableAnnotationComposer(
            $db: $db,
            $table: $db.alertas,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriasTable,
          Categoria,
          $$CategoriasTableFilterComposer,
          $$CategoriasTableOrderingComposer,
          $$CategoriasTableAnnotationComposer,
          $$CategoriasTableCreateCompanionBuilder,
          $$CategoriasTableUpdateCompanionBuilder,
          (Categoria, $$CategoriasTableReferences),
          Categoria,
          PrefetchHooks Function({
            bool usuarioId,
            bool lancamentosRefs,
            bool limitesOrcamentoRefs,
            bool alertasRefs,
          })
        > {
  $$CategoriasTableTableManager(_$AppDatabase db, $CategoriasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<TipoLancamento> tipo = const Value.absent(),
                Value<bool> ativa = const Value.absent(),
              }) => CategoriasCompanion(
                id: id,
                usuarioId: usuarioId,
                nome: nome,
                tipo: tipo,
                ativa: ativa,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                required String nome,
                required TipoLancamento tipo,
                Value<bool> ativa = const Value.absent(),
              }) => CategoriasCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                nome: nome,
                tipo: tipo,
                ativa: ativa,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriasTable, Categoria>(table),
                  $$CategoriasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                usuarioId = false,
                lancamentosRefs = false,
                limitesOrcamentoRefs = false,
                alertasRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (lancamentosRefs) db.lancamentos,
                    if (limitesOrcamentoRefs) db.limitesOrcamento,
                    if (alertasRefs) db.alertas,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (usuarioId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.usuarioId,
                                    referencedTable: $$CategoriasTableReferences
                                        ._usuarioIdTable(db),
                                    referencedColumn:
                                        $$CategoriasTableReferences
                                            ._usuarioIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (lancamentosRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          Lancamento,
                          $LancamentosTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._lancamentosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).lancamentosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                      if (limitesOrcamentoRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          LimiteOrcamento,
                          $LimitesOrcamentoTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._limitesOrcamentoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).limitesOrcamentoRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                      if (alertasRefs)
                        await $_getPrefetchedDataByColumns<
                          Categoria,
                          $CategoriasTable,
                          Alerta,
                          $AlertasTable
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriasTableReferences
                              ._alertasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriasTableReferences(
                                db,
                                table,
                                p0,
                              ).alertasRefs,
                          currentColumn: 'id',
                          referencedColumn: 'categoria_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriasTable,
      Categoria,
      $$CategoriasTableFilterComposer,
      $$CategoriasTableOrderingComposer,
      $$CategoriasTableAnnotationComposer,
      $$CategoriasTableCreateCompanionBuilder,
      $$CategoriasTableUpdateCompanionBuilder,
      (Categoria, $$CategoriasTableReferences),
      Categoria,
      PrefetchHooks Function({
        bool usuarioId,
        bool lancamentosRefs,
        bool limitesOrcamentoRefs,
        bool alertasRefs,
      })
    >;
typedef $$LancamentosTableCreateCompanionBuilder =
    LancamentosCompanion Function({
      Value<int> id,
      required int usuarioId,
      required int categoriaId,
      required Decimal valor,
      required DateTime dataLancamento,
      Value<String?> descricao,
    });
typedef $$LancamentosTableUpdateCompanionBuilder =
    LancamentosCompanion Function({
      Value<int> id,
      Value<int> usuarioId,
      Value<int> categoriaId,
      Value<Decimal> valor,
      Value<DateTime> dataLancamento,
      Value<String?> descricao,
    });

final class $$LancamentosTableReferences
    extends BaseReferences<_$AppDatabase, $LancamentosTable, Lancamento> {
  $$LancamentosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AppDatabase db) =>
      db.usuarios.createAlias('lancamento__usuario_id__usuario__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('lancamento__categoria_id__categoria__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LancamentosTableFilterComposer
    extends Composer<_$AppDatabase, $LancamentosTable> {
  $$LancamentosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get valor =>
      $composableBuilder(
        column: $table.valor,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get dataLancamento => $composableBuilder(
    column: $table.dataLancamento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancamentosTableOrderingComposer
    extends Composer<_$AppDatabase, $LancamentosTable> {
  $$LancamentosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dataLancamento => $composableBuilder(
    column: $table.dataLancamento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancamentosTableAnnotationComposer
    extends Composer<_$AppDatabase, $LancamentosTable> {
  $$LancamentosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Decimal, String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<DateTime> get dataLancamento => $composableBuilder(
    column: $table.dataLancamento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancamentosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LancamentosTable,
          Lancamento,
          $$LancamentosTableFilterComposer,
          $$LancamentosTableOrderingComposer,
          $$LancamentosTableAnnotationComposer,
          $$LancamentosTableCreateCompanionBuilder,
          $$LancamentosTableUpdateCompanionBuilder,
          (Lancamento, $$LancamentosTableReferences),
          Lancamento,
          PrefetchHooks Function({bool usuarioId, bool categoriaId})
        > {
  $$LancamentosTableTableManager(_$AppDatabase db, $LancamentosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LancamentosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LancamentosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LancamentosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<int> categoriaId = const Value.absent(),
                Value<Decimal> valor = const Value.absent(),
                Value<DateTime> dataLancamento = const Value.absent(),
                Value<String?> descricao = const Value.absent(),
              }) => LancamentosCompanion(
                id: id,
                usuarioId: usuarioId,
                categoriaId: categoriaId,
                valor: valor,
                dataLancamento: dataLancamento,
                descricao: descricao,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                required int categoriaId,
                required Decimal valor,
                required DateTime dataLancamento,
                Value<String?> descricao = const Value.absent(),
              }) => LancamentosCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                categoriaId: categoriaId,
                valor: valor,
                dataLancamento: dataLancamento,
                descricao: descricao,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LancamentosTable, Lancamento>(table),
                  $$LancamentosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false, categoriaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.usuarioId,
                                referencedTable: $$LancamentosTableReferences
                                    ._usuarioIdTable(db),
                                referencedColumn: $$LancamentosTableReferences
                                    ._usuarioIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (categoriaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoriaId,
                                referencedTable: $$LancamentosTableReferences
                                    ._categoriaIdTable(db),
                                referencedColumn: $$LancamentosTableReferences
                                    ._categoriaIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LancamentosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LancamentosTable,
      Lancamento,
      $$LancamentosTableFilterComposer,
      $$LancamentosTableOrderingComposer,
      $$LancamentosTableAnnotationComposer,
      $$LancamentosTableCreateCompanionBuilder,
      $$LancamentosTableUpdateCompanionBuilder,
      (Lancamento, $$LancamentosTableReferences),
      Lancamento,
      PrefetchHooks Function({bool usuarioId, bool categoriaId})
    >;
typedef $$LimitesOrcamentoTableCreateCompanionBuilder =
    LimitesOrcamentoCompanion Function({
      Value<int> id,
      required int usuarioId,
      required int categoriaId,
      required DateTime competencia,
      required Decimal limite,
    });
typedef $$LimitesOrcamentoTableUpdateCompanionBuilder =
    LimitesOrcamentoCompanion Function({
      Value<int> id,
      Value<int> usuarioId,
      Value<int> categoriaId,
      Value<DateTime> competencia,
      Value<Decimal> limite,
    });

final class $$LimitesOrcamentoTableReferences
    extends
        BaseReferences<_$AppDatabase, $LimitesOrcamentoTable, LimiteOrcamento> {
  $$LimitesOrcamentoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsuariosTable _usuarioIdTable(_$AppDatabase db) =>
      db.usuarios.createAlias('limite_orcamento__usuario_id__usuario__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) => db.categorias
      .createAlias('limite_orcamento__categoria_id__categoria__id');

  $$CategoriasTableProcessedTableManager get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id')!;

    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LimitesOrcamentoTableFilterComposer
    extends Composer<_$AppDatabase, $LimitesOrcamentoTable> {
  $$LimitesOrcamentoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Decimal, Decimal, String> get limite =>
      $composableBuilder(
        column: $table.limite,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LimitesOrcamentoTableOrderingComposer
    extends Composer<_$AppDatabase, $LimitesOrcamentoTable> {
  $$LimitesOrcamentoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get limite => $composableBuilder(
    column: $table.limite,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LimitesOrcamentoTableAnnotationComposer
    extends Composer<_$AppDatabase, $LimitesOrcamentoTable> {
  $$LimitesOrcamentoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Decimal, String> get limite =>
      $composableBuilder(column: $table.limite, builder: (column) => column);

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LimitesOrcamentoTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LimitesOrcamentoTable,
          LimiteOrcamento,
          $$LimitesOrcamentoTableFilterComposer,
          $$LimitesOrcamentoTableOrderingComposer,
          $$LimitesOrcamentoTableAnnotationComposer,
          $$LimitesOrcamentoTableCreateCompanionBuilder,
          $$LimitesOrcamentoTableUpdateCompanionBuilder,
          (LimiteOrcamento, $$LimitesOrcamentoTableReferences),
          LimiteOrcamento,
          PrefetchHooks Function({bool usuarioId, bool categoriaId})
        > {
  $$LimitesOrcamentoTableTableManager(
    _$AppDatabase db,
    $LimitesOrcamentoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LimitesOrcamentoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LimitesOrcamentoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LimitesOrcamentoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<int> categoriaId = const Value.absent(),
                Value<DateTime> competencia = const Value.absent(),
                Value<Decimal> limite = const Value.absent(),
              }) => LimitesOrcamentoCompanion(
                id: id,
                usuarioId: usuarioId,
                categoriaId: categoriaId,
                competencia: competencia,
                limite: limite,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                required int categoriaId,
                required DateTime competencia,
                required Decimal limite,
              }) => LimitesOrcamentoCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                categoriaId: categoriaId,
                competencia: competencia,
                limite: limite,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LimitesOrcamentoTable, LimiteOrcamento>(table),
                  $$LimitesOrcamentoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false, categoriaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.usuarioId,
                                referencedTable:
                                    $$LimitesOrcamentoTableReferences
                                        ._usuarioIdTable(db),
                                referencedColumn:
                                    $$LimitesOrcamentoTableReferences
                                        ._usuarioIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (categoriaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoriaId,
                                referencedTable:
                                    $$LimitesOrcamentoTableReferences
                                        ._categoriaIdTable(db),
                                referencedColumn:
                                    $$LimitesOrcamentoTableReferences
                                        ._categoriaIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LimitesOrcamentoTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LimitesOrcamentoTable,
      LimiteOrcamento,
      $$LimitesOrcamentoTableFilterComposer,
      $$LimitesOrcamentoTableOrderingComposer,
      $$LimitesOrcamentoTableAnnotationComposer,
      $$LimitesOrcamentoTableCreateCompanionBuilder,
      $$LimitesOrcamentoTableUpdateCompanionBuilder,
      (LimiteOrcamento, $$LimitesOrcamentoTableReferences),
      LimiteOrcamento,
      PrefetchHooks Function({bool usuarioId, bool categoriaId})
    >;
typedef $$AlertasTableCreateCompanionBuilder =
    AlertasCompanion Function({
      Value<int> id,
      required int usuarioId,
      Value<int?> categoriaId,
      required DateTime competencia,
      required FaixaAlerta faixa,
      required DateTime geradoEm,
    });
typedef $$AlertasTableUpdateCompanionBuilder =
    AlertasCompanion Function({
      Value<int> id,
      Value<int> usuarioId,
      Value<int?> categoriaId,
      Value<DateTime> competencia,
      Value<FaixaAlerta> faixa,
      Value<DateTime> geradoEm,
    });

final class $$AlertasTableReferences
    extends BaseReferences<_$AppDatabase, $AlertasTable, Alerta> {
  $$AlertasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AppDatabase db) =>
      db.usuarios.createAlias('alerta__usuario_id__usuario__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriasTable _categoriaIdTable(_$AppDatabase db) =>
      db.categorias.createAlias('alerta__categoria_id__categoria__id');

  $$CategoriasTableProcessedTableManager? get categoriaId {
    final $_column = $_itemColumn<int>('categoria_id');
    if ($_column == null) return null;
    final manager = $$CategoriasTableTableManager(
      $_db,
      $_db.categorias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoriaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlertasTableFilterComposer
    extends Composer<_$AppDatabase, $AlertasTable> {
  $$AlertasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<FaixaAlerta, FaixaAlerta, int> get faixa =>
      $composableBuilder(
        column: $table.faixa,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get geradoEm => $composableBuilder(
    column: $table.geradoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableFilterComposer get categoriaId {
    final $$CategoriasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableFilterComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertasTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertasTable> {
  $$AlertasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get faixa => $composableBuilder(
    column: $table.faixa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get geradoEm => $composableBuilder(
    column: $table.geradoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableOrderingComposer get categoriaId {
    final $$CategoriasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableOrderingComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertasTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertasTable> {
  $$AlertasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get competencia => $composableBuilder(
    column: $table.competencia,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<FaixaAlerta, int> get faixa =>
      $composableBuilder(column: $table.faixa, builder: (column) => column);

  GeneratedColumn<DateTime> get geradoEm =>
      $composableBuilder(column: $table.geradoEm, builder: (column) => column);

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriasTableAnnotationComposer get categoriaId {
    final $$CategoriasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoriaId,
      referencedTable: $db.categorias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriasTableAnnotationComposer(
            $db: $db,
            $table: $db.categorias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertasTable,
          Alerta,
          $$AlertasTableFilterComposer,
          $$AlertasTableOrderingComposer,
          $$AlertasTableAnnotationComposer,
          $$AlertasTableCreateCompanionBuilder,
          $$AlertasTableUpdateCompanionBuilder,
          (Alerta, $$AlertasTableReferences),
          Alerta,
          PrefetchHooks Function({bool usuarioId, bool categoriaId})
        > {
  $$AlertasTableTableManager(_$AppDatabase db, $AlertasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<int?> categoriaId = const Value.absent(),
                Value<DateTime> competencia = const Value.absent(),
                Value<FaixaAlerta> faixa = const Value.absent(),
                Value<DateTime> geradoEm = const Value.absent(),
              }) => AlertasCompanion(
                id: id,
                usuarioId: usuarioId,
                categoriaId: categoriaId,
                competencia: competencia,
                faixa: faixa,
                geradoEm: geradoEm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                Value<int?> categoriaId = const Value.absent(),
                required DateTime competencia,
                required FaixaAlerta faixa,
                required DateTime geradoEm,
              }) => AlertasCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                categoriaId: categoriaId,
                competencia: competencia,
                faixa: faixa,
                geradoEm: geradoEm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AlertasTable, Alerta>(table),
                  $$AlertasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false, categoriaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.usuarioId,
                                referencedTable: $$AlertasTableReferences
                                    ._usuarioIdTable(db),
                                referencedColumn: $$AlertasTableReferences
                                    ._usuarioIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (categoriaId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.categoriaId,
                                referencedTable: $$AlertasTableReferences
                                    ._categoriaIdTable(db),
                                referencedColumn: $$AlertasTableReferences
                                    ._categoriaIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AlertasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertasTable,
      Alerta,
      $$AlertasTableFilterComposer,
      $$AlertasTableOrderingComposer,
      $$AlertasTableAnnotationComposer,
      $$AlertasTableCreateCompanionBuilder,
      $$AlertasTableUpdateCompanionBuilder,
      (Alerta, $$AlertasTableReferences),
      Alerta,
      PrefetchHooks Function({bool usuarioId, bool categoriaId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$CategoriasTableTableManager get categorias =>
      $$CategoriasTableTableManager(_db, _db.categorias);
  $$LancamentosTableTableManager get lancamentos =>
      $$LancamentosTableTableManager(_db, _db.lancamentos);
  $$LimitesOrcamentoTableTableManager get limitesOrcamento =>
      $$LimitesOrcamentoTableTableManager(_db, _db.limitesOrcamento);
  $$AlertasTableTableManager get alertas =>
      $$AlertasTableTableManager(_db, _db.alertas);
}
