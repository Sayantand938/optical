// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, UserRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<UserRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<UserRole>($UsersTable.$converterrole);
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    username,
    displayName,
    passwordHash,
    role,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      role: $UsersTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UserRole, String, String> $converterrole =
      const EnumNameConverter<UserRole>(UserRole.values);
}

class UserRow extends DataClass implements Insertable<UserRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String username;
  final String displayName;
  final String passwordHash;
  final UserRole role;
  final bool isActive;
  const UserRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.username,
    required this.displayName,
    required this.passwordHash,
    required this.role,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['username'] = Variable<String>(username);
    map['display_name'] = Variable<String>(displayName);
    map['password_hash'] = Variable<String>(passwordHash);
    {
      map['role'] = Variable<String>($UsersTable.$converterrole.toSql(role));
    }
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      username: Value(username),
      displayName: Value(displayName),
      passwordHash: Value(passwordHash),
      role: Value(role),
      isActive: Value(isActive),
    );
  }

  factory UserRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      username: serializer.fromJson<String>(json['username']),
      displayName: serializer.fromJson<String>(json['displayName']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      role: $UsersTable.$converterrole.fromJson(
        serializer.fromJson<String>(json['role']),
      ),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'username': serializer.toJson<String>(username),
      'displayName': serializer.toJson<String>(displayName),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'role': serializer.toJson<String>(
        $UsersTable.$converterrole.toJson(role),
      ),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  UserRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? username,
    String? displayName,
    String? passwordHash,
    UserRole? role,
    bool? isActive,
  }) => UserRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    username: username ?? this.username,
    displayName: displayName ?? this.displayName,
    passwordHash: passwordHash ?? this.passwordHash,
    role: role ?? this.role,
    isActive: isActive ?? this.isActive,
  );
  UserRow copyWithCompanion(UsersCompanion data) {
    return UserRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      username: data.username.present ? data.username.value : this.username,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      role: data.role.present ? data.role.value : this.role,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    username,
    displayName,
    passwordHash,
    role,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.username == this.username &&
          other.displayName == this.displayName &&
          other.passwordHash == this.passwordHash &&
          other.role == this.role &&
          other.isActive == this.isActive);
}

class UsersCompanion extends UpdateCompanion<UserRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> username;
  final Value<String> displayName;
  final Value<String> passwordHash;
  final Value<UserRole> role;
  final Value<bool> isActive;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.username = const Value.absent(),
    this.displayName = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.role = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String username,
    required String displayName,
    required String passwordHash,
    required UserRole role,
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : username = Value(username),
       displayName = Value(displayName),
       passwordHash = Value(passwordHash),
       role = Value(role);
  static Insertable<UserRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? username,
    Expression<String>? displayName,
    Expression<String>? passwordHash,
    Expression<String>? role,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (username != null) 'username': username,
      if (displayName != null) 'display_name': displayName,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (role != null) 'role': role,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? username,
    Value<String>? displayName,
    Value<String>? passwordHash,
    Value<UserRole>? role,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $UsersTable.$converterrole.toSql(role.value),
      );
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('username: $username, ')
          ..write('displayName: $displayName, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('role: $role, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, CustomerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Salutation, String> salutation =
      GeneratedColumn<String>(
        'salutation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Salutation>($CustomersTable.$convertersalutation);
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phone1Meta = const VerificationMeta('phone1');
  @override
  late final GeneratedColumn<String> phone1 = GeneratedColumn<String>(
    'phone1',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phone2Meta = const VerificationMeta('phone2');
  @override
  late final GeneratedColumn<String> phone2 = GeneratedColumn<String>(
    'phone2',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Gender?, String> gender =
      GeneratedColumn<String>(
        'gender',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Gender?>($CustomersTable.$convertergendern);
  @override
  late final GeneratedColumnWithTypeConverter<AgeGroup, String> ageGroup =
      GeneratedColumn<String>(
        'age_group',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AgeGroup>($CustomersTable.$converterageGroup);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    salutation,
    fullName,
    phone1,
    phone2,
    address,
    gender,
    ageGroup,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<CustomerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone1')) {
      context.handle(
        _phone1Meta,
        phone1.isAcceptableOrUnknown(data['phone1']!, _phone1Meta),
      );
    } else if (isInserting) {
      context.missing(_phone1Meta);
    }
    if (data.containsKey('phone2')) {
      context.handle(
        _phone2Meta,
        phone2.isAcceptableOrUnknown(data['phone2']!, _phone2Meta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      salutation: $CustomersTable.$convertersalutation.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}salutation'],
        )!,
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone1'],
      )!,
      phone2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone2'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      gender: $CustomersTable.$convertergendern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}gender'],
        ),
      ),
      ageGroup: $CustomersTable.$converterageGroup.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}age_group'],
        )!,
      ),
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Salutation, String, String> $convertersalutation =
      const EnumNameConverter<Salutation>(Salutation.values);
  static JsonTypeConverter2<Gender, String, String> $convertergender =
      const EnumNameConverter<Gender>(Gender.values);
  static JsonTypeConverter2<Gender?, String?, String?> $convertergendern =
      JsonTypeConverter2.asNullable($convertergender);
  static JsonTypeConverter2<AgeGroup, String, String> $converterageGroup =
      const EnumNameConverter<AgeGroup>(AgeGroup.values);
}

class CustomerRow extends DataClass implements Insertable<CustomerRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final Salutation salutation;
  final String fullName;
  final String phone1;
  final String? phone2;
  final String? address;
  final Gender? gender;
  final AgeGroup ageGroup;
  const CustomerRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.salutation,
    required this.fullName,
    required this.phone1,
    this.phone2,
    this.address,
    this.gender,
    required this.ageGroup,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['salutation'] = Variable<String>(
        $CustomersTable.$convertersalutation.toSql(salutation),
      );
    }
    map['full_name'] = Variable<String>(fullName);
    map['phone1'] = Variable<String>(phone1);
    if (!nullToAbsent || phone2 != null) {
      map['phone2'] = Variable<String>(phone2);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(
        $CustomersTable.$convertergendern.toSql(gender),
      );
    }
    {
      map['age_group'] = Variable<String>(
        $CustomersTable.$converterageGroup.toSql(ageGroup),
      );
    }
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      salutation: Value(salutation),
      fullName: Value(fullName),
      phone1: Value(phone1),
      phone2: phone2 == null && nullToAbsent
          ? const Value.absent()
          : Value(phone2),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      ageGroup: Value(ageGroup),
    );
  }

  factory CustomerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomerRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      salutation: $CustomersTable.$convertersalutation.fromJson(
        serializer.fromJson<String>(json['salutation']),
      ),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone1: serializer.fromJson<String>(json['phone1']),
      phone2: serializer.fromJson<String?>(json['phone2']),
      address: serializer.fromJson<String?>(json['address']),
      gender: $CustomersTable.$convertergendern.fromJson(
        serializer.fromJson<String?>(json['gender']),
      ),
      ageGroup: $CustomersTable.$converterageGroup.fromJson(
        serializer.fromJson<String>(json['ageGroup']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'salutation': serializer.toJson<String>(
        $CustomersTable.$convertersalutation.toJson(salutation),
      ),
      'fullName': serializer.toJson<String>(fullName),
      'phone1': serializer.toJson<String>(phone1),
      'phone2': serializer.toJson<String?>(phone2),
      'address': serializer.toJson<String?>(address),
      'gender': serializer.toJson<String?>(
        $CustomersTable.$convertergendern.toJson(gender),
      ),
      'ageGroup': serializer.toJson<String>(
        $CustomersTable.$converterageGroup.toJson(ageGroup),
      ),
    };
  }

  CustomerRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Salutation? salutation,
    String? fullName,
    String? phone1,
    Value<String?> phone2 = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<Gender?> gender = const Value.absent(),
    AgeGroup? ageGroup,
  }) => CustomerRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    salutation: salutation ?? this.salutation,
    fullName: fullName ?? this.fullName,
    phone1: phone1 ?? this.phone1,
    phone2: phone2.present ? phone2.value : this.phone2,
    address: address.present ? address.value : this.address,
    gender: gender.present ? gender.value : this.gender,
    ageGroup: ageGroup ?? this.ageGroup,
  );
  CustomerRow copyWithCompanion(CustomersCompanion data) {
    return CustomerRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      salutation: data.salutation.present
          ? data.salutation.value
          : this.salutation,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone1: data.phone1.present ? data.phone1.value : this.phone1,
      phone2: data.phone2.present ? data.phone2.value : this.phone2,
      address: data.address.present ? data.address.value : this.address,
      gender: data.gender.present ? data.gender.value : this.gender,
      ageGroup: data.ageGroup.present ? data.ageGroup.value : this.ageGroup,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomerRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('salutation: $salutation, ')
          ..write('fullName: $fullName, ')
          ..write('phone1: $phone1, ')
          ..write('phone2: $phone2, ')
          ..write('address: $address, ')
          ..write('gender: $gender, ')
          ..write('ageGroup: $ageGroup')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    salutation,
    fullName,
    phone1,
    phone2,
    address,
    gender,
    ageGroup,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomerRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.salutation == this.salutation &&
          other.fullName == this.fullName &&
          other.phone1 == this.phone1 &&
          other.phone2 == this.phone2 &&
          other.address == this.address &&
          other.gender == this.gender &&
          other.ageGroup == this.ageGroup);
}

class CustomersCompanion extends UpdateCompanion<CustomerRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<Salutation> salutation;
  final Value<String> fullName;
  final Value<String> phone1;
  final Value<String?> phone2;
  final Value<String?> address;
  final Value<Gender?> gender;
  final Value<AgeGroup> ageGroup;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.salutation = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone1 = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.address = const Value.absent(),
    this.gender = const Value.absent(),
    this.ageGroup = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required Salutation salutation,
    required String fullName,
    required String phone1,
    this.phone2 = const Value.absent(),
    this.address = const Value.absent(),
    this.gender = const Value.absent(),
    required AgeGroup ageGroup,
    this.rowid = const Value.absent(),
  }) : salutation = Value(salutation),
       fullName = Value(fullName),
       phone1 = Value(phone1),
       ageGroup = Value(ageGroup);
  static Insertable<CustomerRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? salutation,
    Expression<String>? fullName,
    Expression<String>? phone1,
    Expression<String>? phone2,
    Expression<String>? address,
    Expression<String>? gender,
    Expression<String>? ageGroup,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (salutation != null) 'salutation': salutation,
      if (fullName != null) 'full_name': fullName,
      if (phone1 != null) 'phone1': phone1,
      if (phone2 != null) 'phone2': phone2,
      if (address != null) 'address': address,
      if (gender != null) 'gender': gender,
      if (ageGroup != null) 'age_group': ageGroup,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<Salutation>? salutation,
    Value<String>? fullName,
    Value<String>? phone1,
    Value<String?>? phone2,
    Value<String?>? address,
    Value<Gender?>? gender,
    Value<AgeGroup>? ageGroup,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      salutation: salutation ?? this.salutation,
      fullName: fullName ?? this.fullName,
      phone1: phone1 ?? this.phone1,
      phone2: phone2 ?? this.phone2,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      ageGroup: ageGroup ?? this.ageGroup,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (salutation.present) {
      map['salutation'] = Variable<String>(
        $CustomersTable.$convertersalutation.toSql(salutation.value),
      );
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone1.present) {
      map['phone1'] = Variable<String>(phone1.value);
    }
    if (phone2.present) {
      map['phone2'] = Variable<String>(phone2.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(
        $CustomersTable.$convertergendern.toSql(gender.value),
      );
    }
    if (ageGroup.present) {
      map['age_group'] = Variable<String>(
        $CustomersTable.$converterageGroup.toSql(ageGroup.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('salutation: $salutation, ')
          ..write('fullName: $fullName, ')
          ..write('phone1: $phone1, ')
          ..write('phone2: $phone2, ')
          ..write('address: $address, ')
          ..write('gender: $gender, ')
          ..write('ageGroup: $ageGroup, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsultantsTable extends Consultants
    with TableInfo<$ConsultantsTable, ConsultantRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsultantsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Salutation, String> salutation =
      GeneratedColumn<String>(
        'salutation',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Salutation>($ConsultantsTable.$convertersalutation);
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phone1Meta = const VerificationMeta('phone1');
  @override
  late final GeneratedColumn<String> phone1 = GeneratedColumn<String>(
    'phone1',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phone2Meta = const VerificationMeta('phone2');
  @override
  late final GeneratedColumn<String> phone2 = GeneratedColumn<String>(
    'phone2',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Gender?, String> gender =
      GeneratedColumn<String>(
        'gender',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Gender?>($ConsultantsTable.$convertergendern);
  @override
  late final GeneratedColumnWithTypeConverter<ConsultantRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ConsultantRole>($ConsultantsTable.$converterrole);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    salutation,
    fullName,
    phone1,
    phone2,
    address,
    gender,
    role,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consultants';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConsultantRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('phone1')) {
      context.handle(
        _phone1Meta,
        phone1.isAcceptableOrUnknown(data['phone1']!, _phone1Meta),
      );
    } else if (isInserting) {
      context.missing(_phone1Meta);
    }
    if (data.containsKey('phone2')) {
      context.handle(
        _phone2Meta,
        phone2.isAcceptableOrUnknown(data['phone2']!, _phone2Meta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConsultantRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConsultantRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      salutation: $ConsultantsTable.$convertersalutation.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}salutation'],
        )!,
      ),
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      phone1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone1'],
      )!,
      phone2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone2'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      gender: $ConsultantsTable.$convertergendern.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}gender'],
        ),
      ),
      role: $ConsultantsTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
    );
  }

  @override
  $ConsultantsTable createAlias(String alias) {
    return $ConsultantsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Salutation, String, String> $convertersalutation =
      const EnumNameConverter<Salutation>(Salutation.values);
  static JsonTypeConverter2<Gender, String, String> $convertergender =
      const EnumNameConverter<Gender>(Gender.values);
  static JsonTypeConverter2<Gender?, String?, String?> $convertergendern =
      JsonTypeConverter2.asNullable($convertergender);
  static JsonTypeConverter2<ConsultantRole, String, String> $converterrole =
      const EnumNameConverter<ConsultantRole>(ConsultantRole.values);
}

class ConsultantRow extends DataClass implements Insertable<ConsultantRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final Salutation salutation;
  final String fullName;
  final String phone1;
  final String? phone2;
  final String? address;
  final Gender? gender;
  final ConsultantRole role;
  const ConsultantRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.salutation,
    required this.fullName,
    required this.phone1,
    this.phone2,
    this.address,
    this.gender,
    required this.role,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['salutation'] = Variable<String>(
        $ConsultantsTable.$convertersalutation.toSql(salutation),
      );
    }
    map['full_name'] = Variable<String>(fullName);
    map['phone1'] = Variable<String>(phone1);
    if (!nullToAbsent || phone2 != null) {
      map['phone2'] = Variable<String>(phone2);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || gender != null) {
      map['gender'] = Variable<String>(
        $ConsultantsTable.$convertergendern.toSql(gender),
      );
    }
    {
      map['role'] = Variable<String>(
        $ConsultantsTable.$converterrole.toSql(role),
      );
    }
    return map;
  }

  ConsultantsCompanion toCompanion(bool nullToAbsent) {
    return ConsultantsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      salutation: Value(salutation),
      fullName: Value(fullName),
      phone1: Value(phone1),
      phone2: phone2 == null && nullToAbsent
          ? const Value.absent()
          : Value(phone2),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      gender: gender == null && nullToAbsent
          ? const Value.absent()
          : Value(gender),
      role: Value(role),
    );
  }

  factory ConsultantRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConsultantRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      salutation: $ConsultantsTable.$convertersalutation.fromJson(
        serializer.fromJson<String>(json['salutation']),
      ),
      fullName: serializer.fromJson<String>(json['fullName']),
      phone1: serializer.fromJson<String>(json['phone1']),
      phone2: serializer.fromJson<String?>(json['phone2']),
      address: serializer.fromJson<String?>(json['address']),
      gender: $ConsultantsTable.$convertergendern.fromJson(
        serializer.fromJson<String?>(json['gender']),
      ),
      role: $ConsultantsTable.$converterrole.fromJson(
        serializer.fromJson<String>(json['role']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'salutation': serializer.toJson<String>(
        $ConsultantsTable.$convertersalutation.toJson(salutation),
      ),
      'fullName': serializer.toJson<String>(fullName),
      'phone1': serializer.toJson<String>(phone1),
      'phone2': serializer.toJson<String?>(phone2),
      'address': serializer.toJson<String?>(address),
      'gender': serializer.toJson<String?>(
        $ConsultantsTable.$convertergendern.toJson(gender),
      ),
      'role': serializer.toJson<String>(
        $ConsultantsTable.$converterrole.toJson(role),
      ),
    };
  }

  ConsultantRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Salutation? salutation,
    String? fullName,
    String? phone1,
    Value<String?> phone2 = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<Gender?> gender = const Value.absent(),
    ConsultantRole? role,
  }) => ConsultantRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    salutation: salutation ?? this.salutation,
    fullName: fullName ?? this.fullName,
    phone1: phone1 ?? this.phone1,
    phone2: phone2.present ? phone2.value : this.phone2,
    address: address.present ? address.value : this.address,
    gender: gender.present ? gender.value : this.gender,
    role: role ?? this.role,
  );
  ConsultantRow copyWithCompanion(ConsultantsCompanion data) {
    return ConsultantRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      salutation: data.salutation.present
          ? data.salutation.value
          : this.salutation,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      phone1: data.phone1.present ? data.phone1.value : this.phone1,
      phone2: data.phone2.present ? data.phone2.value : this.phone2,
      address: data.address.present ? data.address.value : this.address,
      gender: data.gender.present ? data.gender.value : this.gender,
      role: data.role.present ? data.role.value : this.role,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConsultantRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('salutation: $salutation, ')
          ..write('fullName: $fullName, ')
          ..write('phone1: $phone1, ')
          ..write('phone2: $phone2, ')
          ..write('address: $address, ')
          ..write('gender: $gender, ')
          ..write('role: $role')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    salutation,
    fullName,
    phone1,
    phone2,
    address,
    gender,
    role,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConsultantRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.salutation == this.salutation &&
          other.fullName == this.fullName &&
          other.phone1 == this.phone1 &&
          other.phone2 == this.phone2 &&
          other.address == this.address &&
          other.gender == this.gender &&
          other.role == this.role);
}

class ConsultantsCompanion extends UpdateCompanion<ConsultantRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<Salutation> salutation;
  final Value<String> fullName;
  final Value<String> phone1;
  final Value<String?> phone2;
  final Value<String?> address;
  final Value<Gender?> gender;
  final Value<ConsultantRole> role;
  final Value<int> rowid;
  const ConsultantsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.salutation = const Value.absent(),
    this.fullName = const Value.absent(),
    this.phone1 = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.address = const Value.absent(),
    this.gender = const Value.absent(),
    this.role = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsultantsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required Salutation salutation,
    required String fullName,
    required String phone1,
    this.phone2 = const Value.absent(),
    this.address = const Value.absent(),
    this.gender = const Value.absent(),
    required ConsultantRole role,
    this.rowid = const Value.absent(),
  }) : salutation = Value(salutation),
       fullName = Value(fullName),
       phone1 = Value(phone1),
       role = Value(role);
  static Insertable<ConsultantRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? salutation,
    Expression<String>? fullName,
    Expression<String>? phone1,
    Expression<String>? phone2,
    Expression<String>? address,
    Expression<String>? gender,
    Expression<String>? role,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (salutation != null) 'salutation': salutation,
      if (fullName != null) 'full_name': fullName,
      if (phone1 != null) 'phone1': phone1,
      if (phone2 != null) 'phone2': phone2,
      if (address != null) 'address': address,
      if (gender != null) 'gender': gender,
      if (role != null) 'role': role,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsultantsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<Salutation>? salutation,
    Value<String>? fullName,
    Value<String>? phone1,
    Value<String?>? phone2,
    Value<String?>? address,
    Value<Gender?>? gender,
    Value<ConsultantRole>? role,
    Value<int>? rowid,
  }) {
    return ConsultantsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      salutation: salutation ?? this.salutation,
      fullName: fullName ?? this.fullName,
      phone1: phone1 ?? this.phone1,
      phone2: phone2 ?? this.phone2,
      address: address ?? this.address,
      gender: gender ?? this.gender,
      role: role ?? this.role,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (salutation.present) {
      map['salutation'] = Variable<String>(
        $ConsultantsTable.$convertersalutation.toSql(salutation.value),
      );
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (phone1.present) {
      map['phone1'] = Variable<String>(phone1.value);
    }
    if (phone2.present) {
      map['phone2'] = Variable<String>(phone2.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (gender.present) {
      map['gender'] = Variable<String>(
        $ConsultantsTable.$convertergendern.toSql(gender.value),
      );
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $ConsultantsTable.$converterrole.toSql(role.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsultantsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('salutation: $salutation, ')
          ..write('fullName: $fullName, ')
          ..write('phone1: $phone1, ')
          ..write('phone2: $phone2, ')
          ..write('address: $address, ')
          ..write('gender: $gender, ')
          ..write('role: $role, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OrdersTable extends Orders with TableInfo<$OrdersTable, OrderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OrdersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id)',
    ),
  );
  static const VerificationMeta _consultantIdMeta = const VerificationMeta(
    'consultantId',
  );
  @override
  late final GeneratedColumn<String> consultantId = GeneratedColumn<String>(
    'consultant_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES consultants (id)',
    ),
  );
  static const VerificationMeta _orderDateMeta = const VerificationMeta(
    'orderDate',
  );
  @override
  late final GeneratedColumn<DateTime> orderDate = GeneratedColumn<DateTime>(
    'order_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _promisedDateMeta = const VerificationMeta(
    'promisedDate',
  );
  @override
  late final GeneratedColumn<DateTime> promisedDate = GeneratedColumn<DateTime>(
    'promised_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OrderStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OrderStatus>($OrdersTable.$converterstatus);
  static const VerificationMeta _deliveredAtMeta = const VerificationMeta(
    'deliveredAt',
  );
  @override
  late final GeneratedColumn<DateTime> deliveredAt = GeneratedColumn<DateTime>(
    'delivered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalAmountMeta = const VerificationMeta(
    'totalAmount',
  );
  @override
  late final GeneratedColumn<int> totalAmount = GeneratedColumn<int>(
    'total_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    number,
    customerId,
    consultantId,
    orderDate,
    promisedDate,
    status,
    deliveredAt,
    totalAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'orders';
  @override
  VerificationContext validateIntegrity(
    Insertable<OrderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_customerIdMeta);
    }
    if (data.containsKey('consultant_id')) {
      context.handle(
        _consultantIdMeta,
        consultantId.isAcceptableOrUnknown(
          data['consultant_id']!,
          _consultantIdMeta,
        ),
      );
    }
    if (data.containsKey('order_date')) {
      context.handle(
        _orderDateMeta,
        orderDate.isAcceptableOrUnknown(data['order_date']!, _orderDateMeta),
      );
    } else if (isInserting) {
      context.missing(_orderDateMeta);
    }
    if (data.containsKey('promised_date')) {
      context.handle(
        _promisedDateMeta,
        promisedDate.isAcceptableOrUnknown(
          data['promised_date']!,
          _promisedDateMeta,
        ),
      );
    }
    if (data.containsKey('delivered_at')) {
      context.handle(
        _deliveredAtMeta,
        deliveredAt.isAcceptableOrUnknown(
          data['delivered_at']!,
          _deliveredAtMeta,
        ),
      );
    }
    if (data.containsKey('total_amount')) {
      context.handle(
        _totalAmountMeta,
        totalAmount.isAcceptableOrUnknown(
          data['total_amount']!,
          _totalAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalAmountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OrderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OrderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      )!,
      consultantId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}consultant_id'],
      ),
      orderDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}order_date'],
      )!,
      promisedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}promised_date'],
      ),
      status: $OrdersTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      deliveredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}delivered_at'],
      ),
      totalAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_amount'],
      )!,
    );
  }

  @override
  $OrdersTable createAlias(String alias) {
    return $OrdersTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OrderStatus, String, String> $converterstatus =
      const EnumNameConverter<OrderStatus>(OrderStatus.values);
}

class OrderRow extends DataClass implements Insertable<OrderRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int number;
  final String customerId;
  final String? consultantId;
  final DateTime orderDate;
  final DateTime? promisedDate;
  final OrderStatus status;
  final DateTime? deliveredAt;
  final int totalAmount;
  const OrderRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.number,
    required this.customerId,
    this.consultantId,
    required this.orderDate,
    this.promisedDate,
    required this.status,
    this.deliveredAt,
    required this.totalAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['number'] = Variable<int>(number);
    map['customer_id'] = Variable<String>(customerId);
    if (!nullToAbsent || consultantId != null) {
      map['consultant_id'] = Variable<String>(consultantId);
    }
    map['order_date'] = Variable<DateTime>(orderDate);
    if (!nullToAbsent || promisedDate != null) {
      map['promised_date'] = Variable<DateTime>(promisedDate);
    }
    {
      map['status'] = Variable<String>(
        $OrdersTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || deliveredAt != null) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt);
    }
    map['total_amount'] = Variable<int>(totalAmount);
    return map;
  }

  OrdersCompanion toCompanion(bool nullToAbsent) {
    return OrdersCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      number: Value(number),
      customerId: Value(customerId),
      consultantId: consultantId == null && nullToAbsent
          ? const Value.absent()
          : Value(consultantId),
      orderDate: Value(orderDate),
      promisedDate: promisedDate == null && nullToAbsent
          ? const Value.absent()
          : Value(promisedDate),
      status: Value(status),
      deliveredAt: deliveredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deliveredAt),
      totalAmount: Value(totalAmount),
    );
  }

  factory OrderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OrderRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      number: serializer.fromJson<int>(json['number']),
      customerId: serializer.fromJson<String>(json['customerId']),
      consultantId: serializer.fromJson<String?>(json['consultantId']),
      orderDate: serializer.fromJson<DateTime>(json['orderDate']),
      promisedDate: serializer.fromJson<DateTime?>(json['promisedDate']),
      status: $OrdersTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      deliveredAt: serializer.fromJson<DateTime?>(json['deliveredAt']),
      totalAmount: serializer.fromJson<int>(json['totalAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'number': serializer.toJson<int>(number),
      'customerId': serializer.toJson<String>(customerId),
      'consultantId': serializer.toJson<String?>(consultantId),
      'orderDate': serializer.toJson<DateTime>(orderDate),
      'promisedDate': serializer.toJson<DateTime?>(promisedDate),
      'status': serializer.toJson<String>(
        $OrdersTable.$converterstatus.toJson(status),
      ),
      'deliveredAt': serializer.toJson<DateTime?>(deliveredAt),
      'totalAmount': serializer.toJson<int>(totalAmount),
    };
  }

  OrderRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    int? number,
    String? customerId,
    Value<String?> consultantId = const Value.absent(),
    DateTime? orderDate,
    Value<DateTime?> promisedDate = const Value.absent(),
    OrderStatus? status,
    Value<DateTime?> deliveredAt = const Value.absent(),
    int? totalAmount,
  }) => OrderRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    number: number ?? this.number,
    customerId: customerId ?? this.customerId,
    consultantId: consultantId.present ? consultantId.value : this.consultantId,
    orderDate: orderDate ?? this.orderDate,
    promisedDate: promisedDate.present ? promisedDate.value : this.promisedDate,
    status: status ?? this.status,
    deliveredAt: deliveredAt.present ? deliveredAt.value : this.deliveredAt,
    totalAmount: totalAmount ?? this.totalAmount,
  );
  OrderRow copyWithCompanion(OrdersCompanion data) {
    return OrderRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      number: data.number.present ? data.number.value : this.number,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      consultantId: data.consultantId.present
          ? data.consultantId.value
          : this.consultantId,
      orderDate: data.orderDate.present ? data.orderDate.value : this.orderDate,
      promisedDate: data.promisedDate.present
          ? data.promisedDate.value
          : this.promisedDate,
      status: data.status.present ? data.status.value : this.status,
      deliveredAt: data.deliveredAt.present
          ? data.deliveredAt.value
          : this.deliveredAt,
      totalAmount: data.totalAmount.present
          ? data.totalAmount.value
          : this.totalAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OrderRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('number: $number, ')
          ..write('customerId: $customerId, ')
          ..write('consultantId: $consultantId, ')
          ..write('orderDate: $orderDate, ')
          ..write('promisedDate: $promisedDate, ')
          ..write('status: $status, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('totalAmount: $totalAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    number,
    customerId,
    consultantId,
    orderDate,
    promisedDate,
    status,
    deliveredAt,
    totalAmount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OrderRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.number == this.number &&
          other.customerId == this.customerId &&
          other.consultantId == this.consultantId &&
          other.orderDate == this.orderDate &&
          other.promisedDate == this.promisedDate &&
          other.status == this.status &&
          other.deliveredAt == this.deliveredAt &&
          other.totalAmount == this.totalAmount);
}

class OrdersCompanion extends UpdateCompanion<OrderRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> number;
  final Value<String> customerId;
  final Value<String?> consultantId;
  final Value<DateTime> orderDate;
  final Value<DateTime?> promisedDate;
  final Value<OrderStatus> status;
  final Value<DateTime?> deliveredAt;
  final Value<int> totalAmount;
  final Value<int> rowid;
  const OrdersCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.number = const Value.absent(),
    this.customerId = const Value.absent(),
    this.consultantId = const Value.absent(),
    this.orderDate = const Value.absent(),
    this.promisedDate = const Value.absent(),
    this.status = const Value.absent(),
    this.deliveredAt = const Value.absent(),
    this.totalAmount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OrdersCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int number,
    required String customerId,
    this.consultantId = const Value.absent(),
    required DateTime orderDate,
    this.promisedDate = const Value.absent(),
    required OrderStatus status,
    this.deliveredAt = const Value.absent(),
    required int totalAmount,
    this.rowid = const Value.absent(),
  }) : number = Value(number),
       customerId = Value(customerId),
       orderDate = Value(orderDate),
       status = Value(status),
       totalAmount = Value(totalAmount);
  static Insertable<OrderRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? number,
    Expression<String>? customerId,
    Expression<String>? consultantId,
    Expression<DateTime>? orderDate,
    Expression<DateTime>? promisedDate,
    Expression<String>? status,
    Expression<DateTime>? deliveredAt,
    Expression<int>? totalAmount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (number != null) 'number': number,
      if (customerId != null) 'customer_id': customerId,
      if (consultantId != null) 'consultant_id': consultantId,
      if (orderDate != null) 'order_date': orderDate,
      if (promisedDate != null) 'promised_date': promisedDate,
      if (status != null) 'status': status,
      if (deliveredAt != null) 'delivered_at': deliveredAt,
      if (totalAmount != null) 'total_amount': totalAmount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OrdersCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? number,
    Value<String>? customerId,
    Value<String?>? consultantId,
    Value<DateTime>? orderDate,
    Value<DateTime?>? promisedDate,
    Value<OrderStatus>? status,
    Value<DateTime?>? deliveredAt,
    Value<int>? totalAmount,
    Value<int>? rowid,
  }) {
    return OrdersCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      number: number ?? this.number,
      customerId: customerId ?? this.customerId,
      consultantId: consultantId ?? this.consultantId,
      orderDate: orderDate ?? this.orderDate,
      promisedDate: promisedDate ?? this.promisedDate,
      status: status ?? this.status,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      totalAmount: totalAmount ?? this.totalAmount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (consultantId.present) {
      map['consultant_id'] = Variable<String>(consultantId.value);
    }
    if (orderDate.present) {
      map['order_date'] = Variable<DateTime>(orderDate.value);
    }
    if (promisedDate.present) {
      map['promised_date'] = Variable<DateTime>(promisedDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $OrdersTable.$converterstatus.toSql(status.value),
      );
    }
    if (deliveredAt.present) {
      map['delivered_at'] = Variable<DateTime>(deliveredAt.value);
    }
    if (totalAmount.present) {
      map['total_amount'] = Variable<int>(totalAmount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OrdersCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('number: $number, ')
          ..write('customerId: $customerId, ')
          ..write('consultantId: $consultantId, ')
          ..write('orderDate: $orderDate, ')
          ..write('promisedDate: $promisedDate, ')
          ..write('status: $status, ')
          ..write('deliveredAt: $deliveredAt, ')
          ..write('totalAmount: $totalAmount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentsTable extends Payments
    with TableInfo<$PaymentsTable, PaymentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<DateTime> paidAt = GeneratedColumn<DateTime>(
    'paid_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PaymentMethod, String> method =
      GeneratedColumn<String>(
        'method',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PaymentMethod>($PaymentsTable.$convertermethod);
  static const VerificationMeta _receivedByMeta = const VerificationMeta(
    'receivedBy',
  );
  @override
  late final GeneratedColumn<String> receivedBy = GeneratedColumn<String>(
    'received_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    orderId,
    amount,
    paidAt,
    method,
    receivedBy,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
    } else if (isInserting) {
      context.missing(_paidAtMeta);
    }
    if (data.containsKey('received_by')) {
      context.handle(
        _receivedByMeta,
        receivedBy.isAcceptableOrUnknown(data['received_by']!, _receivedByMeta),
      );
    } else if (isInserting) {
      context.missing(_receivedByMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}paid_at'],
      )!,
      method: $PaymentsTable.$convertermethod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}method'],
        )!,
      ),
      receivedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}received_by'],
      )!,
    );
  }

  @override
  $PaymentsTable createAlias(String alias) {
    return $PaymentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PaymentMethod, String, String> $convertermethod =
      const EnumNameConverter<PaymentMethod>(PaymentMethod.values);
}

class PaymentRow extends DataClass implements Insertable<PaymentRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String orderId;
  final int amount;
  final DateTime paidAt;
  final PaymentMethod method;
  final String receivedBy;
  const PaymentRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.orderId,
    required this.amount,
    required this.paidAt,
    required this.method,
    required this.receivedBy,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['order_id'] = Variable<String>(orderId);
    map['amount'] = Variable<int>(amount);
    map['paid_at'] = Variable<DateTime>(paidAt);
    {
      map['method'] = Variable<String>(
        $PaymentsTable.$convertermethod.toSql(method),
      );
    }
    map['received_by'] = Variable<String>(receivedBy);
    return map;
  }

  PaymentsCompanion toCompanion(bool nullToAbsent) {
    return PaymentsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      orderId: Value(orderId),
      amount: Value(amount),
      paidAt: Value(paidAt),
      method: Value(method),
      receivedBy: Value(receivedBy),
    );
  }

  factory PaymentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      orderId: serializer.fromJson<String>(json['orderId']),
      amount: serializer.fromJson<int>(json['amount']),
      paidAt: serializer.fromJson<DateTime>(json['paidAt']),
      method: $PaymentsTable.$convertermethod.fromJson(
        serializer.fromJson<String>(json['method']),
      ),
      receivedBy: serializer.fromJson<String>(json['receivedBy']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'orderId': serializer.toJson<String>(orderId),
      'amount': serializer.toJson<int>(amount),
      'paidAt': serializer.toJson<DateTime>(paidAt),
      'method': serializer.toJson<String>(
        $PaymentsTable.$convertermethod.toJson(method),
      ),
      'receivedBy': serializer.toJson<String>(receivedBy),
    };
  }

  PaymentRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? orderId,
    int? amount,
    DateTime? paidAt,
    PaymentMethod? method,
    String? receivedBy,
  }) => PaymentRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    orderId: orderId ?? this.orderId,
    amount: amount ?? this.amount,
    paidAt: paidAt ?? this.paidAt,
    method: method ?? this.method,
    receivedBy: receivedBy ?? this.receivedBy,
  );
  PaymentRow copyWithCompanion(PaymentsCompanion data) {
    return PaymentRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      amount: data.amount.present ? data.amount.value : this.amount,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      method: data.method.present ? data.method.value : this.method,
      receivedBy: data.receivedBy.present
          ? data.receivedBy.value
          : this.receivedBy,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('orderId: $orderId, ')
          ..write('amount: $amount, ')
          ..write('paidAt: $paidAt, ')
          ..write('method: $method, ')
          ..write('receivedBy: $receivedBy')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    deletedAt,
    orderId,
    amount,
    paidAt,
    method,
    receivedBy,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.orderId == this.orderId &&
          other.amount == this.amount &&
          other.paidAt == this.paidAt &&
          other.method == this.method &&
          other.receivedBy == this.receivedBy);
}

class PaymentsCompanion extends UpdateCompanion<PaymentRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> orderId;
  final Value<int> amount;
  final Value<DateTime> paidAt;
  final Value<PaymentMethod> method;
  final Value<String> receivedBy;
  final Value<int> rowid;
  const PaymentsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.orderId = const Value.absent(),
    this.amount = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.method = const Value.absent(),
    this.receivedBy = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String orderId,
    required int amount,
    required DateTime paidAt,
    required PaymentMethod method,
    required String receivedBy,
    this.rowid = const Value.absent(),
  }) : orderId = Value(orderId),
       amount = Value(amount),
       paidAt = Value(paidAt),
       method = Value(method),
       receivedBy = Value(receivedBy);
  static Insertable<PaymentRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? orderId,
    Expression<int>? amount,
    Expression<DateTime>? paidAt,
    Expression<String>? method,
    Expression<String>? receivedBy,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (orderId != null) 'order_id': orderId,
      if (amount != null) 'amount': amount,
      if (paidAt != null) 'paid_at': paidAt,
      if (method != null) 'method': method,
      if (receivedBy != null) 'received_by': receivedBy,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? orderId,
    Value<int>? amount,
    Value<DateTime>? paidAt,
    Value<PaymentMethod>? method,
    Value<String>? receivedBy,
    Value<int>? rowid,
  }) {
    return PaymentsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      paidAt: paidAt ?? this.paidAt,
      method: method ?? this.method,
      receivedBy: receivedBy ?? this.receivedBy,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<DateTime>(paidAt.value);
    }
    if (method.present) {
      map['method'] = Variable<String>(
        $PaymentsTable.$convertermethod.toSql(method.value),
      );
    }
    if (receivedBy.present) {
      map['received_by'] = Variable<String>(receivedBy.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('orderId: $orderId, ')
          ..write('amount: $amount, ')
          ..write('paidAt: $paidAt, ')
          ..write('method: $method, ')
          ..write('receivedBy: $receivedBy, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrescriptionsTable extends Prescriptions
    with TableInfo<$PrescriptionsTable, PrescriptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrescriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _orderIdMeta = const VerificationMeta(
    'orderId',
  );
  @override
  late final GeneratedColumn<String> orderId = GeneratedColumn<String>(
    'order_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES orders (id)',
    ),
  );
  static const VerificationMeta _prescribedOnMeta = const VerificationMeta(
    'prescribedOn',
  );
  @override
  late final GeneratedColumn<DateTime> prescribedOn = GeneratedColumn<DateTime>(
    'prescribed_on',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rightSphMeta = const VerificationMeta(
    'rightSph',
  );
  @override
  late final GeneratedColumn<int> rightSph = GeneratedColumn<int>(
    'right_sph',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightCylMeta = const VerificationMeta(
    'rightCyl',
  );
  @override
  late final GeneratedColumn<int> rightCyl = GeneratedColumn<int>(
    'right_cyl',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightAxisMeta = const VerificationMeta(
    'rightAxis',
  );
  @override
  late final GeneratedColumn<int> rightAxis = GeneratedColumn<int>(
    'right_axis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightVaMeta = const VerificationMeta(
    'rightVa',
  );
  @override
  late final GeneratedColumn<String> rightVa = GeneratedColumn<String>(
    'right_va',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightNearVaMeta = const VerificationMeta(
    'rightNearVa',
  );
  @override
  late final GeneratedColumn<String> rightNearVa = GeneratedColumn<String>(
    'right_near_va',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightAdditionMeta = const VerificationMeta(
    'rightAddition',
  );
  @override
  late final GeneratedColumn<int> rightAddition = GeneratedColumn<int>(
    'right_addition',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightClSphMeta = const VerificationMeta(
    'rightClSph',
  );
  @override
  late final GeneratedColumn<int> rightClSph = GeneratedColumn<int>(
    'right_cl_sph',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightClCylMeta = const VerificationMeta(
    'rightClCyl',
  );
  @override
  late final GeneratedColumn<int> rightClCyl = GeneratedColumn<int>(
    'right_cl_cyl',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightClAxisMeta = const VerificationMeta(
    'rightClAxis',
  );
  @override
  late final GeneratedColumn<int> rightClAxis = GeneratedColumn<int>(
    'right_cl_axis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rightClVaMeta = const VerificationMeta(
    'rightClVa',
  );
  @override
  late final GeneratedColumn<String> rightClVa = GeneratedColumn<String>(
    'right_cl_va',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftSphMeta = const VerificationMeta(
    'leftSph',
  );
  @override
  late final GeneratedColumn<int> leftSph = GeneratedColumn<int>(
    'left_sph',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftCylMeta = const VerificationMeta(
    'leftCyl',
  );
  @override
  late final GeneratedColumn<int> leftCyl = GeneratedColumn<int>(
    'left_cyl',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftAxisMeta = const VerificationMeta(
    'leftAxis',
  );
  @override
  late final GeneratedColumn<int> leftAxis = GeneratedColumn<int>(
    'left_axis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftVaMeta = const VerificationMeta('leftVa');
  @override
  late final GeneratedColumn<String> leftVa = GeneratedColumn<String>(
    'left_va',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftNearVaMeta = const VerificationMeta(
    'leftNearVa',
  );
  @override
  late final GeneratedColumn<String> leftNearVa = GeneratedColumn<String>(
    'left_near_va',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftAdditionMeta = const VerificationMeta(
    'leftAddition',
  );
  @override
  late final GeneratedColumn<int> leftAddition = GeneratedColumn<int>(
    'left_addition',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftClSphMeta = const VerificationMeta(
    'leftClSph',
  );
  @override
  late final GeneratedColumn<int> leftClSph = GeneratedColumn<int>(
    'left_cl_sph',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftClCylMeta = const VerificationMeta(
    'leftClCyl',
  );
  @override
  late final GeneratedColumn<int> leftClCyl = GeneratedColumn<int>(
    'left_cl_cyl',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftClAxisMeta = const VerificationMeta(
    'leftClAxis',
  );
  @override
  late final GeneratedColumn<int> leftClAxis = GeneratedColumn<int>(
    'left_cl_axis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leftClVaMeta = const VerificationMeta(
    'leftClVa',
  );
  @override
  late final GeneratedColumn<String> leftClVa = GeneratedColumn<String>(
    'left_cl_va',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pdRightMeta = const VerificationMeta(
    'pdRight',
  );
  @override
  late final GeneratedColumn<int> pdRight = GeneratedColumn<int>(
    'pd_right',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pdLeftMeta = const VerificationMeta('pdLeft');
  @override
  late final GeneratedColumn<int> pdLeft = GeneratedColumn<int>(
    'pd_left',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pdTotalMeta = const VerificationMeta(
    'pdTotal',
  );
  @override
  late final GeneratedColumn<int> pdTotal = GeneratedColumn<int>(
    'pd_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _medicineMeta = const VerificationMeta(
    'medicine',
  );
  @override
  late final GeneratedColumn<String> medicine = GeneratedColumn<String>(
    'medicine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    deletedAt,
    orderId,
    prescribedOn,
    rightSph,
    rightCyl,
    rightAxis,
    rightVa,
    rightNearVa,
    rightAddition,
    rightClSph,
    rightClCyl,
    rightClAxis,
    rightClVa,
    leftSph,
    leftCyl,
    leftAxis,
    leftVa,
    leftNearVa,
    leftAddition,
    leftClSph,
    leftClCyl,
    leftClAxis,
    leftClVa,
    pdRight,
    pdLeft,
    pdTotal,
    medicine,
    notes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prescriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrescriptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('order_id')) {
      context.handle(
        _orderIdMeta,
        orderId.isAcceptableOrUnknown(data['order_id']!, _orderIdMeta),
      );
    } else if (isInserting) {
      context.missing(_orderIdMeta);
    }
    if (data.containsKey('prescribed_on')) {
      context.handle(
        _prescribedOnMeta,
        prescribedOn.isAcceptableOrUnknown(
          data['prescribed_on']!,
          _prescribedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_prescribedOnMeta);
    }
    if (data.containsKey('right_sph')) {
      context.handle(
        _rightSphMeta,
        rightSph.isAcceptableOrUnknown(data['right_sph']!, _rightSphMeta),
      );
    }
    if (data.containsKey('right_cyl')) {
      context.handle(
        _rightCylMeta,
        rightCyl.isAcceptableOrUnknown(data['right_cyl']!, _rightCylMeta),
      );
    }
    if (data.containsKey('right_axis')) {
      context.handle(
        _rightAxisMeta,
        rightAxis.isAcceptableOrUnknown(data['right_axis']!, _rightAxisMeta),
      );
    }
    if (data.containsKey('right_va')) {
      context.handle(
        _rightVaMeta,
        rightVa.isAcceptableOrUnknown(data['right_va']!, _rightVaMeta),
      );
    }
    if (data.containsKey('right_near_va')) {
      context.handle(
        _rightNearVaMeta,
        rightNearVa.isAcceptableOrUnknown(
          data['right_near_va']!,
          _rightNearVaMeta,
        ),
      );
    }
    if (data.containsKey('right_addition')) {
      context.handle(
        _rightAdditionMeta,
        rightAddition.isAcceptableOrUnknown(
          data['right_addition']!,
          _rightAdditionMeta,
        ),
      );
    }
    if (data.containsKey('right_cl_sph')) {
      context.handle(
        _rightClSphMeta,
        rightClSph.isAcceptableOrUnknown(
          data['right_cl_sph']!,
          _rightClSphMeta,
        ),
      );
    }
    if (data.containsKey('right_cl_cyl')) {
      context.handle(
        _rightClCylMeta,
        rightClCyl.isAcceptableOrUnknown(
          data['right_cl_cyl']!,
          _rightClCylMeta,
        ),
      );
    }
    if (data.containsKey('right_cl_axis')) {
      context.handle(
        _rightClAxisMeta,
        rightClAxis.isAcceptableOrUnknown(
          data['right_cl_axis']!,
          _rightClAxisMeta,
        ),
      );
    }
    if (data.containsKey('right_cl_va')) {
      context.handle(
        _rightClVaMeta,
        rightClVa.isAcceptableOrUnknown(data['right_cl_va']!, _rightClVaMeta),
      );
    }
    if (data.containsKey('left_sph')) {
      context.handle(
        _leftSphMeta,
        leftSph.isAcceptableOrUnknown(data['left_sph']!, _leftSphMeta),
      );
    }
    if (data.containsKey('left_cyl')) {
      context.handle(
        _leftCylMeta,
        leftCyl.isAcceptableOrUnknown(data['left_cyl']!, _leftCylMeta),
      );
    }
    if (data.containsKey('left_axis')) {
      context.handle(
        _leftAxisMeta,
        leftAxis.isAcceptableOrUnknown(data['left_axis']!, _leftAxisMeta),
      );
    }
    if (data.containsKey('left_va')) {
      context.handle(
        _leftVaMeta,
        leftVa.isAcceptableOrUnknown(data['left_va']!, _leftVaMeta),
      );
    }
    if (data.containsKey('left_near_va')) {
      context.handle(
        _leftNearVaMeta,
        leftNearVa.isAcceptableOrUnknown(
          data['left_near_va']!,
          _leftNearVaMeta,
        ),
      );
    }
    if (data.containsKey('left_addition')) {
      context.handle(
        _leftAdditionMeta,
        leftAddition.isAcceptableOrUnknown(
          data['left_addition']!,
          _leftAdditionMeta,
        ),
      );
    }
    if (data.containsKey('left_cl_sph')) {
      context.handle(
        _leftClSphMeta,
        leftClSph.isAcceptableOrUnknown(data['left_cl_sph']!, _leftClSphMeta),
      );
    }
    if (data.containsKey('left_cl_cyl')) {
      context.handle(
        _leftClCylMeta,
        leftClCyl.isAcceptableOrUnknown(data['left_cl_cyl']!, _leftClCylMeta),
      );
    }
    if (data.containsKey('left_cl_axis')) {
      context.handle(
        _leftClAxisMeta,
        leftClAxis.isAcceptableOrUnknown(
          data['left_cl_axis']!,
          _leftClAxisMeta,
        ),
      );
    }
    if (data.containsKey('left_cl_va')) {
      context.handle(
        _leftClVaMeta,
        leftClVa.isAcceptableOrUnknown(data['left_cl_va']!, _leftClVaMeta),
      );
    }
    if (data.containsKey('pd_right')) {
      context.handle(
        _pdRightMeta,
        pdRight.isAcceptableOrUnknown(data['pd_right']!, _pdRightMeta),
      );
    }
    if (data.containsKey('pd_left')) {
      context.handle(
        _pdLeftMeta,
        pdLeft.isAcceptableOrUnknown(data['pd_left']!, _pdLeftMeta),
      );
    }
    if (data.containsKey('pd_total')) {
      context.handle(
        _pdTotalMeta,
        pdTotal.isAcceptableOrUnknown(data['pd_total']!, _pdTotalMeta),
      );
    }
    if (data.containsKey('medicine')) {
      context.handle(
        _medicineMeta,
        medicine.isAcceptableOrUnknown(data['medicine']!, _medicineMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrescriptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrescriptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      orderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_id'],
      )!,
      prescribedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}prescribed_on'],
      )!,
      rightSph: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_sph'],
      ),
      rightCyl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_cyl'],
      ),
      rightAxis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_axis'],
      ),
      rightVa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}right_va'],
      ),
      rightNearVa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}right_near_va'],
      ),
      rightAddition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_addition'],
      ),
      rightClSph: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_cl_sph'],
      ),
      rightClCyl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_cl_cyl'],
      ),
      rightClAxis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}right_cl_axis'],
      ),
      rightClVa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}right_cl_va'],
      ),
      leftSph: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_sph'],
      ),
      leftCyl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_cyl'],
      ),
      leftAxis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_axis'],
      ),
      leftVa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}left_va'],
      ),
      leftNearVa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}left_near_va'],
      ),
      leftAddition: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_addition'],
      ),
      leftClSph: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_cl_sph'],
      ),
      leftClCyl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_cl_cyl'],
      ),
      leftClAxis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}left_cl_axis'],
      ),
      leftClVa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}left_cl_va'],
      ),
      pdRight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pd_right'],
      ),
      pdLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pd_left'],
      ),
      pdTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pd_total'],
      ),
      medicine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
    );
  }

  @override
  $PrescriptionsTable createAlias(String alias) {
    return $PrescriptionsTable(attachedDatabase, alias);
  }
}

class PrescriptionRow extends DataClass implements Insertable<PrescriptionRow> {
  final String id;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String orderId;
  final DateTime prescribedOn;
  final int? rightSph;
  final int? rightCyl;
  final int? rightAxis;
  final String? rightVa;
  final String? rightNearVa;
  final int? rightAddition;
  final int? rightClSph;
  final int? rightClCyl;
  final int? rightClAxis;
  final String? rightClVa;
  final int? leftSph;
  final int? leftCyl;
  final int? leftAxis;
  final String? leftVa;
  final String? leftNearVa;
  final int? leftAddition;
  final int? leftClSph;
  final int? leftClCyl;
  final int? leftClAxis;
  final String? leftClVa;
  final int? pdRight;
  final int? pdLeft;
  final int? pdTotal;
  final String? medicine;
  final String? notes;
  const PrescriptionRow({
    required this.id,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.orderId,
    required this.prescribedOn,
    this.rightSph,
    this.rightCyl,
    this.rightAxis,
    this.rightVa,
    this.rightNearVa,
    this.rightAddition,
    this.rightClSph,
    this.rightClCyl,
    this.rightClAxis,
    this.rightClVa,
    this.leftSph,
    this.leftCyl,
    this.leftAxis,
    this.leftVa,
    this.leftNearVa,
    this.leftAddition,
    this.leftClSph,
    this.leftClCyl,
    this.leftClAxis,
    this.leftClVa,
    this.pdRight,
    this.pdLeft,
    this.pdTotal,
    this.medicine,
    this.notes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['order_id'] = Variable<String>(orderId);
    map['prescribed_on'] = Variable<DateTime>(prescribedOn);
    if (!nullToAbsent || rightSph != null) {
      map['right_sph'] = Variable<int>(rightSph);
    }
    if (!nullToAbsent || rightCyl != null) {
      map['right_cyl'] = Variable<int>(rightCyl);
    }
    if (!nullToAbsent || rightAxis != null) {
      map['right_axis'] = Variable<int>(rightAxis);
    }
    if (!nullToAbsent || rightVa != null) {
      map['right_va'] = Variable<String>(rightVa);
    }
    if (!nullToAbsent || rightNearVa != null) {
      map['right_near_va'] = Variable<String>(rightNearVa);
    }
    if (!nullToAbsent || rightAddition != null) {
      map['right_addition'] = Variable<int>(rightAddition);
    }
    if (!nullToAbsent || rightClSph != null) {
      map['right_cl_sph'] = Variable<int>(rightClSph);
    }
    if (!nullToAbsent || rightClCyl != null) {
      map['right_cl_cyl'] = Variable<int>(rightClCyl);
    }
    if (!nullToAbsent || rightClAxis != null) {
      map['right_cl_axis'] = Variable<int>(rightClAxis);
    }
    if (!nullToAbsent || rightClVa != null) {
      map['right_cl_va'] = Variable<String>(rightClVa);
    }
    if (!nullToAbsent || leftSph != null) {
      map['left_sph'] = Variable<int>(leftSph);
    }
    if (!nullToAbsent || leftCyl != null) {
      map['left_cyl'] = Variable<int>(leftCyl);
    }
    if (!nullToAbsent || leftAxis != null) {
      map['left_axis'] = Variable<int>(leftAxis);
    }
    if (!nullToAbsent || leftVa != null) {
      map['left_va'] = Variable<String>(leftVa);
    }
    if (!nullToAbsent || leftNearVa != null) {
      map['left_near_va'] = Variable<String>(leftNearVa);
    }
    if (!nullToAbsent || leftAddition != null) {
      map['left_addition'] = Variable<int>(leftAddition);
    }
    if (!nullToAbsent || leftClSph != null) {
      map['left_cl_sph'] = Variable<int>(leftClSph);
    }
    if (!nullToAbsent || leftClCyl != null) {
      map['left_cl_cyl'] = Variable<int>(leftClCyl);
    }
    if (!nullToAbsent || leftClAxis != null) {
      map['left_cl_axis'] = Variable<int>(leftClAxis);
    }
    if (!nullToAbsent || leftClVa != null) {
      map['left_cl_va'] = Variable<String>(leftClVa);
    }
    if (!nullToAbsent || pdRight != null) {
      map['pd_right'] = Variable<int>(pdRight);
    }
    if (!nullToAbsent || pdLeft != null) {
      map['pd_left'] = Variable<int>(pdLeft);
    }
    if (!nullToAbsent || pdTotal != null) {
      map['pd_total'] = Variable<int>(pdTotal);
    }
    if (!nullToAbsent || medicine != null) {
      map['medicine'] = Variable<String>(medicine);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  PrescriptionsCompanion toCompanion(bool nullToAbsent) {
    return PrescriptionsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      orderId: Value(orderId),
      prescribedOn: Value(prescribedOn),
      rightSph: rightSph == null && nullToAbsent
          ? const Value.absent()
          : Value(rightSph),
      rightCyl: rightCyl == null && nullToAbsent
          ? const Value.absent()
          : Value(rightCyl),
      rightAxis: rightAxis == null && nullToAbsent
          ? const Value.absent()
          : Value(rightAxis),
      rightVa: rightVa == null && nullToAbsent
          ? const Value.absent()
          : Value(rightVa),
      rightNearVa: rightNearVa == null && nullToAbsent
          ? const Value.absent()
          : Value(rightNearVa),
      rightAddition: rightAddition == null && nullToAbsent
          ? const Value.absent()
          : Value(rightAddition),
      rightClSph: rightClSph == null && nullToAbsent
          ? const Value.absent()
          : Value(rightClSph),
      rightClCyl: rightClCyl == null && nullToAbsent
          ? const Value.absent()
          : Value(rightClCyl),
      rightClAxis: rightClAxis == null && nullToAbsent
          ? const Value.absent()
          : Value(rightClAxis),
      rightClVa: rightClVa == null && nullToAbsent
          ? const Value.absent()
          : Value(rightClVa),
      leftSph: leftSph == null && nullToAbsent
          ? const Value.absent()
          : Value(leftSph),
      leftCyl: leftCyl == null && nullToAbsent
          ? const Value.absent()
          : Value(leftCyl),
      leftAxis: leftAxis == null && nullToAbsent
          ? const Value.absent()
          : Value(leftAxis),
      leftVa: leftVa == null && nullToAbsent
          ? const Value.absent()
          : Value(leftVa),
      leftNearVa: leftNearVa == null && nullToAbsent
          ? const Value.absent()
          : Value(leftNearVa),
      leftAddition: leftAddition == null && nullToAbsent
          ? const Value.absent()
          : Value(leftAddition),
      leftClSph: leftClSph == null && nullToAbsent
          ? const Value.absent()
          : Value(leftClSph),
      leftClCyl: leftClCyl == null && nullToAbsent
          ? const Value.absent()
          : Value(leftClCyl),
      leftClAxis: leftClAxis == null && nullToAbsent
          ? const Value.absent()
          : Value(leftClAxis),
      leftClVa: leftClVa == null && nullToAbsent
          ? const Value.absent()
          : Value(leftClVa),
      pdRight: pdRight == null && nullToAbsent
          ? const Value.absent()
          : Value(pdRight),
      pdLeft: pdLeft == null && nullToAbsent
          ? const Value.absent()
          : Value(pdLeft),
      pdTotal: pdTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(pdTotal),
      medicine: medicine == null && nullToAbsent
          ? const Value.absent()
          : Value(medicine),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
    );
  }

  factory PrescriptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrescriptionRow(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      orderId: serializer.fromJson<String>(json['orderId']),
      prescribedOn: serializer.fromJson<DateTime>(json['prescribedOn']),
      rightSph: serializer.fromJson<int?>(json['rightSph']),
      rightCyl: serializer.fromJson<int?>(json['rightCyl']),
      rightAxis: serializer.fromJson<int?>(json['rightAxis']),
      rightVa: serializer.fromJson<String?>(json['rightVa']),
      rightNearVa: serializer.fromJson<String?>(json['rightNearVa']),
      rightAddition: serializer.fromJson<int?>(json['rightAddition']),
      rightClSph: serializer.fromJson<int?>(json['rightClSph']),
      rightClCyl: serializer.fromJson<int?>(json['rightClCyl']),
      rightClAxis: serializer.fromJson<int?>(json['rightClAxis']),
      rightClVa: serializer.fromJson<String?>(json['rightClVa']),
      leftSph: serializer.fromJson<int?>(json['leftSph']),
      leftCyl: serializer.fromJson<int?>(json['leftCyl']),
      leftAxis: serializer.fromJson<int?>(json['leftAxis']),
      leftVa: serializer.fromJson<String?>(json['leftVa']),
      leftNearVa: serializer.fromJson<String?>(json['leftNearVa']),
      leftAddition: serializer.fromJson<int?>(json['leftAddition']),
      leftClSph: serializer.fromJson<int?>(json['leftClSph']),
      leftClCyl: serializer.fromJson<int?>(json['leftClCyl']),
      leftClAxis: serializer.fromJson<int?>(json['leftClAxis']),
      leftClVa: serializer.fromJson<String?>(json['leftClVa']),
      pdRight: serializer.fromJson<int?>(json['pdRight']),
      pdLeft: serializer.fromJson<int?>(json['pdLeft']),
      pdTotal: serializer.fromJson<int?>(json['pdTotal']),
      medicine: serializer.fromJson<String?>(json['medicine']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'orderId': serializer.toJson<String>(orderId),
      'prescribedOn': serializer.toJson<DateTime>(prescribedOn),
      'rightSph': serializer.toJson<int?>(rightSph),
      'rightCyl': serializer.toJson<int?>(rightCyl),
      'rightAxis': serializer.toJson<int?>(rightAxis),
      'rightVa': serializer.toJson<String?>(rightVa),
      'rightNearVa': serializer.toJson<String?>(rightNearVa),
      'rightAddition': serializer.toJson<int?>(rightAddition),
      'rightClSph': serializer.toJson<int?>(rightClSph),
      'rightClCyl': serializer.toJson<int?>(rightClCyl),
      'rightClAxis': serializer.toJson<int?>(rightClAxis),
      'rightClVa': serializer.toJson<String?>(rightClVa),
      'leftSph': serializer.toJson<int?>(leftSph),
      'leftCyl': serializer.toJson<int?>(leftCyl),
      'leftAxis': serializer.toJson<int?>(leftAxis),
      'leftVa': serializer.toJson<String?>(leftVa),
      'leftNearVa': serializer.toJson<String?>(leftNearVa),
      'leftAddition': serializer.toJson<int?>(leftAddition),
      'leftClSph': serializer.toJson<int?>(leftClSph),
      'leftClCyl': serializer.toJson<int?>(leftClCyl),
      'leftClAxis': serializer.toJson<int?>(leftClAxis),
      'leftClVa': serializer.toJson<String?>(leftClVa),
      'pdRight': serializer.toJson<int?>(pdRight),
      'pdLeft': serializer.toJson<int?>(pdLeft),
      'pdTotal': serializer.toJson<int?>(pdTotal),
      'medicine': serializer.toJson<String?>(medicine),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  PrescriptionRow copyWith({
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? orderId,
    DateTime? prescribedOn,
    Value<int?> rightSph = const Value.absent(),
    Value<int?> rightCyl = const Value.absent(),
    Value<int?> rightAxis = const Value.absent(),
    Value<String?> rightVa = const Value.absent(),
    Value<String?> rightNearVa = const Value.absent(),
    Value<int?> rightAddition = const Value.absent(),
    Value<int?> rightClSph = const Value.absent(),
    Value<int?> rightClCyl = const Value.absent(),
    Value<int?> rightClAxis = const Value.absent(),
    Value<String?> rightClVa = const Value.absent(),
    Value<int?> leftSph = const Value.absent(),
    Value<int?> leftCyl = const Value.absent(),
    Value<int?> leftAxis = const Value.absent(),
    Value<String?> leftVa = const Value.absent(),
    Value<String?> leftNearVa = const Value.absent(),
    Value<int?> leftAddition = const Value.absent(),
    Value<int?> leftClSph = const Value.absent(),
    Value<int?> leftClCyl = const Value.absent(),
    Value<int?> leftClAxis = const Value.absent(),
    Value<String?> leftClVa = const Value.absent(),
    Value<int?> pdRight = const Value.absent(),
    Value<int?> pdLeft = const Value.absent(),
    Value<int?> pdTotal = const Value.absent(),
    Value<String?> medicine = const Value.absent(),
    Value<String?> notes = const Value.absent(),
  }) => PrescriptionRow(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    orderId: orderId ?? this.orderId,
    prescribedOn: prescribedOn ?? this.prescribedOn,
    rightSph: rightSph.present ? rightSph.value : this.rightSph,
    rightCyl: rightCyl.present ? rightCyl.value : this.rightCyl,
    rightAxis: rightAxis.present ? rightAxis.value : this.rightAxis,
    rightVa: rightVa.present ? rightVa.value : this.rightVa,
    rightNearVa: rightNearVa.present ? rightNearVa.value : this.rightNearVa,
    rightAddition: rightAddition.present
        ? rightAddition.value
        : this.rightAddition,
    rightClSph: rightClSph.present ? rightClSph.value : this.rightClSph,
    rightClCyl: rightClCyl.present ? rightClCyl.value : this.rightClCyl,
    rightClAxis: rightClAxis.present ? rightClAxis.value : this.rightClAxis,
    rightClVa: rightClVa.present ? rightClVa.value : this.rightClVa,
    leftSph: leftSph.present ? leftSph.value : this.leftSph,
    leftCyl: leftCyl.present ? leftCyl.value : this.leftCyl,
    leftAxis: leftAxis.present ? leftAxis.value : this.leftAxis,
    leftVa: leftVa.present ? leftVa.value : this.leftVa,
    leftNearVa: leftNearVa.present ? leftNearVa.value : this.leftNearVa,
    leftAddition: leftAddition.present ? leftAddition.value : this.leftAddition,
    leftClSph: leftClSph.present ? leftClSph.value : this.leftClSph,
    leftClCyl: leftClCyl.present ? leftClCyl.value : this.leftClCyl,
    leftClAxis: leftClAxis.present ? leftClAxis.value : this.leftClAxis,
    leftClVa: leftClVa.present ? leftClVa.value : this.leftClVa,
    pdRight: pdRight.present ? pdRight.value : this.pdRight,
    pdLeft: pdLeft.present ? pdLeft.value : this.pdLeft,
    pdTotal: pdTotal.present ? pdTotal.value : this.pdTotal,
    medicine: medicine.present ? medicine.value : this.medicine,
    notes: notes.present ? notes.value : this.notes,
  );
  PrescriptionRow copyWithCompanion(PrescriptionsCompanion data) {
    return PrescriptionRow(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      orderId: data.orderId.present ? data.orderId.value : this.orderId,
      prescribedOn: data.prescribedOn.present
          ? data.prescribedOn.value
          : this.prescribedOn,
      rightSph: data.rightSph.present ? data.rightSph.value : this.rightSph,
      rightCyl: data.rightCyl.present ? data.rightCyl.value : this.rightCyl,
      rightAxis: data.rightAxis.present ? data.rightAxis.value : this.rightAxis,
      rightVa: data.rightVa.present ? data.rightVa.value : this.rightVa,
      rightNearVa: data.rightNearVa.present
          ? data.rightNearVa.value
          : this.rightNearVa,
      rightAddition: data.rightAddition.present
          ? data.rightAddition.value
          : this.rightAddition,
      rightClSph: data.rightClSph.present
          ? data.rightClSph.value
          : this.rightClSph,
      rightClCyl: data.rightClCyl.present
          ? data.rightClCyl.value
          : this.rightClCyl,
      rightClAxis: data.rightClAxis.present
          ? data.rightClAxis.value
          : this.rightClAxis,
      rightClVa: data.rightClVa.present ? data.rightClVa.value : this.rightClVa,
      leftSph: data.leftSph.present ? data.leftSph.value : this.leftSph,
      leftCyl: data.leftCyl.present ? data.leftCyl.value : this.leftCyl,
      leftAxis: data.leftAxis.present ? data.leftAxis.value : this.leftAxis,
      leftVa: data.leftVa.present ? data.leftVa.value : this.leftVa,
      leftNearVa: data.leftNearVa.present
          ? data.leftNearVa.value
          : this.leftNearVa,
      leftAddition: data.leftAddition.present
          ? data.leftAddition.value
          : this.leftAddition,
      leftClSph: data.leftClSph.present ? data.leftClSph.value : this.leftClSph,
      leftClCyl: data.leftClCyl.present ? data.leftClCyl.value : this.leftClCyl,
      leftClAxis: data.leftClAxis.present
          ? data.leftClAxis.value
          : this.leftClAxis,
      leftClVa: data.leftClVa.present ? data.leftClVa.value : this.leftClVa,
      pdRight: data.pdRight.present ? data.pdRight.value : this.pdRight,
      pdLeft: data.pdLeft.present ? data.pdLeft.value : this.pdLeft,
      pdTotal: data.pdTotal.present ? data.pdTotal.value : this.pdTotal,
      medicine: data.medicine.present ? data.medicine.value : this.medicine,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrescriptionRow(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('orderId: $orderId, ')
          ..write('prescribedOn: $prescribedOn, ')
          ..write('rightSph: $rightSph, ')
          ..write('rightCyl: $rightCyl, ')
          ..write('rightAxis: $rightAxis, ')
          ..write('rightVa: $rightVa, ')
          ..write('rightNearVa: $rightNearVa, ')
          ..write('rightAddition: $rightAddition, ')
          ..write('rightClSph: $rightClSph, ')
          ..write('rightClCyl: $rightClCyl, ')
          ..write('rightClAxis: $rightClAxis, ')
          ..write('rightClVa: $rightClVa, ')
          ..write('leftSph: $leftSph, ')
          ..write('leftCyl: $leftCyl, ')
          ..write('leftAxis: $leftAxis, ')
          ..write('leftVa: $leftVa, ')
          ..write('leftNearVa: $leftNearVa, ')
          ..write('leftAddition: $leftAddition, ')
          ..write('leftClSph: $leftClSph, ')
          ..write('leftClCyl: $leftClCyl, ')
          ..write('leftClAxis: $leftClAxis, ')
          ..write('leftClVa: $leftClVa, ')
          ..write('pdRight: $pdRight, ')
          ..write('pdLeft: $pdLeft, ')
          ..write('pdTotal: $pdTotal, ')
          ..write('medicine: $medicine, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    createdAt,
    updatedAt,
    deletedAt,
    orderId,
    prescribedOn,
    rightSph,
    rightCyl,
    rightAxis,
    rightVa,
    rightNearVa,
    rightAddition,
    rightClSph,
    rightClCyl,
    rightClAxis,
    rightClVa,
    leftSph,
    leftCyl,
    leftAxis,
    leftVa,
    leftNearVa,
    leftAddition,
    leftClSph,
    leftClCyl,
    leftClAxis,
    leftClVa,
    pdRight,
    pdLeft,
    pdTotal,
    medicine,
    notes,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrescriptionRow &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.orderId == this.orderId &&
          other.prescribedOn == this.prescribedOn &&
          other.rightSph == this.rightSph &&
          other.rightCyl == this.rightCyl &&
          other.rightAxis == this.rightAxis &&
          other.rightVa == this.rightVa &&
          other.rightNearVa == this.rightNearVa &&
          other.rightAddition == this.rightAddition &&
          other.rightClSph == this.rightClSph &&
          other.rightClCyl == this.rightClCyl &&
          other.rightClAxis == this.rightClAxis &&
          other.rightClVa == this.rightClVa &&
          other.leftSph == this.leftSph &&
          other.leftCyl == this.leftCyl &&
          other.leftAxis == this.leftAxis &&
          other.leftVa == this.leftVa &&
          other.leftNearVa == this.leftNearVa &&
          other.leftAddition == this.leftAddition &&
          other.leftClSph == this.leftClSph &&
          other.leftClCyl == this.leftClCyl &&
          other.leftClAxis == this.leftClAxis &&
          other.leftClVa == this.leftClVa &&
          other.pdRight == this.pdRight &&
          other.pdLeft == this.pdLeft &&
          other.pdTotal == this.pdTotal &&
          other.medicine == this.medicine &&
          other.notes == this.notes);
}

class PrescriptionsCompanion extends UpdateCompanion<PrescriptionRow> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> orderId;
  final Value<DateTime> prescribedOn;
  final Value<int?> rightSph;
  final Value<int?> rightCyl;
  final Value<int?> rightAxis;
  final Value<String?> rightVa;
  final Value<String?> rightNearVa;
  final Value<int?> rightAddition;
  final Value<int?> rightClSph;
  final Value<int?> rightClCyl;
  final Value<int?> rightClAxis;
  final Value<String?> rightClVa;
  final Value<int?> leftSph;
  final Value<int?> leftCyl;
  final Value<int?> leftAxis;
  final Value<String?> leftVa;
  final Value<String?> leftNearVa;
  final Value<int?> leftAddition;
  final Value<int?> leftClSph;
  final Value<int?> leftClCyl;
  final Value<int?> leftClAxis;
  final Value<String?> leftClVa;
  final Value<int?> pdRight;
  final Value<int?> pdLeft;
  final Value<int?> pdTotal;
  final Value<String?> medicine;
  final Value<String?> notes;
  final Value<int> rowid;
  const PrescriptionsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.orderId = const Value.absent(),
    this.prescribedOn = const Value.absent(),
    this.rightSph = const Value.absent(),
    this.rightCyl = const Value.absent(),
    this.rightAxis = const Value.absent(),
    this.rightVa = const Value.absent(),
    this.rightNearVa = const Value.absent(),
    this.rightAddition = const Value.absent(),
    this.rightClSph = const Value.absent(),
    this.rightClCyl = const Value.absent(),
    this.rightClAxis = const Value.absent(),
    this.rightClVa = const Value.absent(),
    this.leftSph = const Value.absent(),
    this.leftCyl = const Value.absent(),
    this.leftAxis = const Value.absent(),
    this.leftVa = const Value.absent(),
    this.leftNearVa = const Value.absent(),
    this.leftAddition = const Value.absent(),
    this.leftClSph = const Value.absent(),
    this.leftClCyl = const Value.absent(),
    this.leftClAxis = const Value.absent(),
    this.leftClVa = const Value.absent(),
    this.pdRight = const Value.absent(),
    this.pdLeft = const Value.absent(),
    this.pdTotal = const Value.absent(),
    this.medicine = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrescriptionsCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String orderId,
    required DateTime prescribedOn,
    this.rightSph = const Value.absent(),
    this.rightCyl = const Value.absent(),
    this.rightAxis = const Value.absent(),
    this.rightVa = const Value.absent(),
    this.rightNearVa = const Value.absent(),
    this.rightAddition = const Value.absent(),
    this.rightClSph = const Value.absent(),
    this.rightClCyl = const Value.absent(),
    this.rightClAxis = const Value.absent(),
    this.rightClVa = const Value.absent(),
    this.leftSph = const Value.absent(),
    this.leftCyl = const Value.absent(),
    this.leftAxis = const Value.absent(),
    this.leftVa = const Value.absent(),
    this.leftNearVa = const Value.absent(),
    this.leftAddition = const Value.absent(),
    this.leftClSph = const Value.absent(),
    this.leftClCyl = const Value.absent(),
    this.leftClAxis = const Value.absent(),
    this.leftClVa = const Value.absent(),
    this.pdRight = const Value.absent(),
    this.pdLeft = const Value.absent(),
    this.pdTotal = const Value.absent(),
    this.medicine = const Value.absent(),
    this.notes = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : orderId = Value(orderId),
       prescribedOn = Value(prescribedOn);
  static Insertable<PrescriptionRow> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? orderId,
    Expression<DateTime>? prescribedOn,
    Expression<int>? rightSph,
    Expression<int>? rightCyl,
    Expression<int>? rightAxis,
    Expression<String>? rightVa,
    Expression<String>? rightNearVa,
    Expression<int>? rightAddition,
    Expression<int>? rightClSph,
    Expression<int>? rightClCyl,
    Expression<int>? rightClAxis,
    Expression<String>? rightClVa,
    Expression<int>? leftSph,
    Expression<int>? leftCyl,
    Expression<int>? leftAxis,
    Expression<String>? leftVa,
    Expression<String>? leftNearVa,
    Expression<int>? leftAddition,
    Expression<int>? leftClSph,
    Expression<int>? leftClCyl,
    Expression<int>? leftClAxis,
    Expression<String>? leftClVa,
    Expression<int>? pdRight,
    Expression<int>? pdLeft,
    Expression<int>? pdTotal,
    Expression<String>? medicine,
    Expression<String>? notes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (orderId != null) 'order_id': orderId,
      if (prescribedOn != null) 'prescribed_on': prescribedOn,
      if (rightSph != null) 'right_sph': rightSph,
      if (rightCyl != null) 'right_cyl': rightCyl,
      if (rightAxis != null) 'right_axis': rightAxis,
      if (rightVa != null) 'right_va': rightVa,
      if (rightNearVa != null) 'right_near_va': rightNearVa,
      if (rightAddition != null) 'right_addition': rightAddition,
      if (rightClSph != null) 'right_cl_sph': rightClSph,
      if (rightClCyl != null) 'right_cl_cyl': rightClCyl,
      if (rightClAxis != null) 'right_cl_axis': rightClAxis,
      if (rightClVa != null) 'right_cl_va': rightClVa,
      if (leftSph != null) 'left_sph': leftSph,
      if (leftCyl != null) 'left_cyl': leftCyl,
      if (leftAxis != null) 'left_axis': leftAxis,
      if (leftVa != null) 'left_va': leftVa,
      if (leftNearVa != null) 'left_near_va': leftNearVa,
      if (leftAddition != null) 'left_addition': leftAddition,
      if (leftClSph != null) 'left_cl_sph': leftClSph,
      if (leftClCyl != null) 'left_cl_cyl': leftClCyl,
      if (leftClAxis != null) 'left_cl_axis': leftClAxis,
      if (leftClVa != null) 'left_cl_va': leftClVa,
      if (pdRight != null) 'pd_right': pdRight,
      if (pdLeft != null) 'pd_left': pdLeft,
      if (pdTotal != null) 'pd_total': pdTotal,
      if (medicine != null) 'medicine': medicine,
      if (notes != null) 'notes': notes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrescriptionsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? orderId,
    Value<DateTime>? prescribedOn,
    Value<int?>? rightSph,
    Value<int?>? rightCyl,
    Value<int?>? rightAxis,
    Value<String?>? rightVa,
    Value<String?>? rightNearVa,
    Value<int?>? rightAddition,
    Value<int?>? rightClSph,
    Value<int?>? rightClCyl,
    Value<int?>? rightClAxis,
    Value<String?>? rightClVa,
    Value<int?>? leftSph,
    Value<int?>? leftCyl,
    Value<int?>? leftAxis,
    Value<String?>? leftVa,
    Value<String?>? leftNearVa,
    Value<int?>? leftAddition,
    Value<int?>? leftClSph,
    Value<int?>? leftClCyl,
    Value<int?>? leftClAxis,
    Value<String?>? leftClVa,
    Value<int?>? pdRight,
    Value<int?>? pdLeft,
    Value<int?>? pdTotal,
    Value<String?>? medicine,
    Value<String?>? notes,
    Value<int>? rowid,
  }) {
    return PrescriptionsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      orderId: orderId ?? this.orderId,
      prescribedOn: prescribedOn ?? this.prescribedOn,
      rightSph: rightSph ?? this.rightSph,
      rightCyl: rightCyl ?? this.rightCyl,
      rightAxis: rightAxis ?? this.rightAxis,
      rightVa: rightVa ?? this.rightVa,
      rightNearVa: rightNearVa ?? this.rightNearVa,
      rightAddition: rightAddition ?? this.rightAddition,
      rightClSph: rightClSph ?? this.rightClSph,
      rightClCyl: rightClCyl ?? this.rightClCyl,
      rightClAxis: rightClAxis ?? this.rightClAxis,
      rightClVa: rightClVa ?? this.rightClVa,
      leftSph: leftSph ?? this.leftSph,
      leftCyl: leftCyl ?? this.leftCyl,
      leftAxis: leftAxis ?? this.leftAxis,
      leftVa: leftVa ?? this.leftVa,
      leftNearVa: leftNearVa ?? this.leftNearVa,
      leftAddition: leftAddition ?? this.leftAddition,
      leftClSph: leftClSph ?? this.leftClSph,
      leftClCyl: leftClCyl ?? this.leftClCyl,
      leftClAxis: leftClAxis ?? this.leftClAxis,
      leftClVa: leftClVa ?? this.leftClVa,
      pdRight: pdRight ?? this.pdRight,
      pdLeft: pdLeft ?? this.pdLeft,
      pdTotal: pdTotal ?? this.pdTotal,
      medicine: medicine ?? this.medicine,
      notes: notes ?? this.notes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (orderId.present) {
      map['order_id'] = Variable<String>(orderId.value);
    }
    if (prescribedOn.present) {
      map['prescribed_on'] = Variable<DateTime>(prescribedOn.value);
    }
    if (rightSph.present) {
      map['right_sph'] = Variable<int>(rightSph.value);
    }
    if (rightCyl.present) {
      map['right_cyl'] = Variable<int>(rightCyl.value);
    }
    if (rightAxis.present) {
      map['right_axis'] = Variable<int>(rightAxis.value);
    }
    if (rightVa.present) {
      map['right_va'] = Variable<String>(rightVa.value);
    }
    if (rightNearVa.present) {
      map['right_near_va'] = Variable<String>(rightNearVa.value);
    }
    if (rightAddition.present) {
      map['right_addition'] = Variable<int>(rightAddition.value);
    }
    if (rightClSph.present) {
      map['right_cl_sph'] = Variable<int>(rightClSph.value);
    }
    if (rightClCyl.present) {
      map['right_cl_cyl'] = Variable<int>(rightClCyl.value);
    }
    if (rightClAxis.present) {
      map['right_cl_axis'] = Variable<int>(rightClAxis.value);
    }
    if (rightClVa.present) {
      map['right_cl_va'] = Variable<String>(rightClVa.value);
    }
    if (leftSph.present) {
      map['left_sph'] = Variable<int>(leftSph.value);
    }
    if (leftCyl.present) {
      map['left_cyl'] = Variable<int>(leftCyl.value);
    }
    if (leftAxis.present) {
      map['left_axis'] = Variable<int>(leftAxis.value);
    }
    if (leftVa.present) {
      map['left_va'] = Variable<String>(leftVa.value);
    }
    if (leftNearVa.present) {
      map['left_near_va'] = Variable<String>(leftNearVa.value);
    }
    if (leftAddition.present) {
      map['left_addition'] = Variable<int>(leftAddition.value);
    }
    if (leftClSph.present) {
      map['left_cl_sph'] = Variable<int>(leftClSph.value);
    }
    if (leftClCyl.present) {
      map['left_cl_cyl'] = Variable<int>(leftClCyl.value);
    }
    if (leftClAxis.present) {
      map['left_cl_axis'] = Variable<int>(leftClAxis.value);
    }
    if (leftClVa.present) {
      map['left_cl_va'] = Variable<String>(leftClVa.value);
    }
    if (pdRight.present) {
      map['pd_right'] = Variable<int>(pdRight.value);
    }
    if (pdLeft.present) {
      map['pd_left'] = Variable<int>(pdLeft.value);
    }
    if (pdTotal.present) {
      map['pd_total'] = Variable<int>(pdTotal.value);
    }
    if (medicine.present) {
      map['medicine'] = Variable<String>(medicine.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrescriptionsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('orderId: $orderId, ')
          ..write('prescribedOn: $prescribedOn, ')
          ..write('rightSph: $rightSph, ')
          ..write('rightCyl: $rightCyl, ')
          ..write('rightAxis: $rightAxis, ')
          ..write('rightVa: $rightVa, ')
          ..write('rightNearVa: $rightNearVa, ')
          ..write('rightAddition: $rightAddition, ')
          ..write('rightClSph: $rightClSph, ')
          ..write('rightClCyl: $rightClCyl, ')
          ..write('rightClAxis: $rightClAxis, ')
          ..write('rightClVa: $rightClVa, ')
          ..write('leftSph: $leftSph, ')
          ..write('leftCyl: $leftCyl, ')
          ..write('leftAxis: $leftAxis, ')
          ..write('leftVa: $leftVa, ')
          ..write('leftNearVa: $leftNearVa, ')
          ..write('leftAddition: $leftAddition, ')
          ..write('leftClSph: $leftClSph, ')
          ..write('leftClCyl: $leftClCyl, ')
          ..write('leftClAxis: $leftClAxis, ')
          ..write('leftClVa: $leftClVa, ')
          ..write('pdRight: $pdRight, ')
          ..write('pdLeft: $pdLeft, ')
          ..write('pdTotal: $pdTotal, ')
          ..write('medicine: $medicine, ')
          ..write('notes: $notes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $ConsultantsTable consultants = $ConsultantsTable(this);
  late final $OrdersTable orders = $OrdersTable(this);
  late final $PaymentsTable payments = $PaymentsTable(this);
  late final $PrescriptionsTable prescriptions = $PrescriptionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    customers,
    consultants,
    orders,
    payments,
    prescriptions,
  ];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String username,
  required String displayName,
  required String passwordHash,
  required UserRole role,
  Value<bool> isActive,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> username,
  Value<String> displayName,
  Value<String> passwordHash,
  Value<UserRole> role,
  Value<bool> isActive,
  Value<int> rowid,
});

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, UserRow> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
  _paymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'users__id__payments__received_by',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.receivedBy.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UserRole, UserRole, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.receivedBy,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<UserRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.receivedBy,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          UserRow,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (UserRow, $$UsersTableReferences),
          UserRow,
          PrefetchHooks Function({bool paymentsRefs})
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<UserRole> role = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                username: username,
                displayName: displayName,
                passwordHash: passwordHash,
                role: role,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String username,
                required String displayName,
                required String passwordHash,
                required UserRole role,
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                username: username,
                displayName: displayName,
                passwordHash: passwordHash,
                role: role,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, UserRow>(table),
                  $$UsersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({paymentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (paymentsRefs) db.payments],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (paymentsRefs)
                    await $_getPrefetchedDataByColumns<
                      UserRow,
                      $UsersTable,
                      PaymentRow,
                      $PaymentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsersTableReferences
                          ._paymentsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UsersTableReferences(db, table, p0).paymentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'received_by',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      UserRow,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (UserRow, $$UsersTableReferences),
      UserRow,
      PrefetchHooks Function({bool paymentsRefs})
    >;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required Salutation salutation,
  required String fullName,
  required String phone1,
  Value<String?> phone2,
  Value<String?> address,
  Value<Gender?> gender,
  required AgeGroup ageGroup,
  Value<int> rowid,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<Salutation> salutation,
  Value<String> fullName,
  Value<String> phone1,
  Value<String?> phone2,
  Value<String?> address,
  Value<Gender?> gender,
  Value<AgeGroup> ageGroup,
  Value<int> rowid,
});

final class $$CustomersTableReferences
    extends BaseReferences<_$AppDatabase, $CustomersTable, CustomerRow> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OrdersTable, List<OrderRow>> _ordersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.orders,
    aliasName: 'customers__id__orders__customer_id',
  );

  $$OrdersTableProcessedTableManager get ordersRefs {
    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ordersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Salutation, Salutation, String>
  get salutation => $composableBuilder(
    column: $table.salutation,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone1 => $composableBuilder(
    column: $table.phone1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone2 => $composableBuilder(
    column: $table.phone2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Gender?, Gender, String> get gender =>
      $composableBuilder(
        column: $table.gender,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<AgeGroup, AgeGroup, String> get ageGroup =>
      $composableBuilder(
        column: $table.ageGroup,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> ordersRefs(
    Expression<bool> Function($$OrdersTableFilterComposer f) f,
  ) {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salutation => $composableBuilder(
    column: $table.salutation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone1 => $composableBuilder(
    column: $table.phone1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone2 => $composableBuilder(
    column: $table.phone2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ageGroup => $composableBuilder(
    column: $table.ageGroup,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Salutation, String> get salutation =>
      $composableBuilder(
        column: $table.salutation,
        builder: (column) => column,
      );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone1 =>
      $composableBuilder(column: $table.phone1, builder: (column) => column);

  GeneratedColumn<String> get phone2 =>
      $composableBuilder(column: $table.phone2, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gender?, String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AgeGroup, String> get ageGroup =>
      $composableBuilder(column: $table.ageGroup, builder: (column) => column);

  Expression<T> ordersRefs<T extends Object>(
    Expression<T> Function($$OrdersTableAnnotationComposer a) f,
  ) {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CustomersTable,
          CustomerRow,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (CustomerRow, $$CustomersTableReferences),
          CustomerRow,
          PrefetchHooks Function({bool ordersRefs})
        > {
  $$CustomersTableTableManager(_$AppDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<Salutation> salutation = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> phone1 = const Value.absent(),
                Value<String?> phone2 = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<Gender?> gender = const Value.absent(),
                Value<AgeGroup> ageGroup = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                salutation: salutation,
                fullName: fullName,
                phone1: phone1,
                phone2: phone2,
                address: address,
                gender: gender,
                ageGroup: ageGroup,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required Salutation salutation,
                required String fullName,
                required String phone1,
                Value<String?> phone2 = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<Gender?> gender = const Value.absent(),
                required AgeGroup ageGroup,
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                salutation: salutation,
                fullName: fullName,
                phone1: phone1,
                phone2: phone2,
                address: address,
                gender: gender,
                ageGroup: ageGroup,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomersTable, CustomerRow>(table),
                  $$CustomersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ordersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ordersRefs) db.orders],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ordersRefs)
                    await $_getPrefetchedDataByColumns<
                      CustomerRow,
                      $CustomersTable,
                      OrderRow,
                      $OrdersTable
                    >(
                      currentTable: table,
                      referencedTable: $$CustomersTableReferences
                          ._ordersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomersTableReferences(db, table, p0).ordersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'customer_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CustomersTable,
      CustomerRow,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (CustomerRow, $$CustomersTableReferences),
      CustomerRow,
      PrefetchHooks Function({bool ordersRefs})
    >;
typedef $$ConsultantsTableCreateCompanionBuilder =
    ConsultantsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required Salutation salutation,
      required String fullName,
      required String phone1,
      Value<String?> phone2,
      Value<String?> address,
      Value<Gender?> gender,
      required ConsultantRole role,
      Value<int> rowid,
    });
typedef $$ConsultantsTableUpdateCompanionBuilder =
    ConsultantsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<Salutation> salutation,
      Value<String> fullName,
      Value<String> phone1,
      Value<String?> phone2,
      Value<String?> address,
      Value<Gender?> gender,
      Value<ConsultantRole> role,
      Value<int> rowid,
    });

final class $$ConsultantsTableReferences
    extends BaseReferences<_$AppDatabase, $ConsultantsTable, ConsultantRow> {
  $$ConsultantsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OrdersTable, List<OrderRow>> _ordersRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.orders,
    aliasName: 'consultants__id__orders__consultant_id',
  );

  $$OrdersTableProcessedTableManager get ordersRefs {
    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.consultantId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ordersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ConsultantsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsultantsTable> {
  $$ConsultantsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Salutation, Salutation, String>
  get salutation => $composableBuilder(
    column: $table.salutation,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone1 => $composableBuilder(
    column: $table.phone1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone2 => $composableBuilder(
    column: $table.phone2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Gender?, Gender, String> get gender =>
      $composableBuilder(
        column: $table.gender,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ConsultantRole, ConsultantRole, String>
  get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  Expression<bool> ordersRefs(
    Expression<bool> Function($$OrdersTableFilterComposer f) f,
  ) {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.consultantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConsultantsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsultantsTable> {
  $$ConsultantsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get salutation => $composableBuilder(
    column: $table.salutation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone1 => $composableBuilder(
    column: $table.phone1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone2 => $composableBuilder(
    column: $table.phone2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gender => $composableBuilder(
    column: $table.gender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsultantsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsultantsTable> {
  $$ConsultantsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Salutation, String> get salutation =>
      $composableBuilder(
        column: $table.salutation,
        builder: (column) => column,
      );

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<String> get phone1 =>
      $composableBuilder(column: $table.phone1, builder: (column) => column);

  GeneratedColumn<String> get phone2 =>
      $composableBuilder(column: $table.phone2, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Gender?, String> get gender =>
      $composableBuilder(column: $table.gender, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ConsultantRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  Expression<T> ordersRefs<T extends Object>(
    Expression<T> Function($$OrdersTableAnnotationComposer a) f,
  ) {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.consultantId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ConsultantsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsultantsTable,
          ConsultantRow,
          $$ConsultantsTableFilterComposer,
          $$ConsultantsTableOrderingComposer,
          $$ConsultantsTableAnnotationComposer,
          $$ConsultantsTableCreateCompanionBuilder,
          $$ConsultantsTableUpdateCompanionBuilder,
          (ConsultantRow, $$ConsultantsTableReferences),
          ConsultantRow,
          PrefetchHooks Function({bool ordersRefs})
        > {
  $$ConsultantsTableTableManager(_$AppDatabase db, $ConsultantsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsultantsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsultantsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsultantsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<Salutation> salutation = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<String> phone1 = const Value.absent(),
                Value<String?> phone2 = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<Gender?> gender = const Value.absent(),
                Value<ConsultantRole> role = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsultantsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                salutation: salutation,
                fullName: fullName,
                phone1: phone1,
                phone2: phone2,
                address: address,
                gender: gender,
                role: role,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required Salutation salutation,
                required String fullName,
                required String phone1,
                Value<String?> phone2 = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<Gender?> gender = const Value.absent(),
                required ConsultantRole role,
                Value<int> rowid = const Value.absent(),
              }) => ConsultantsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                salutation: salutation,
                fullName: fullName,
                phone1: phone1,
                phone2: phone2,
                address: address,
                gender: gender,
                role: role,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsultantsTable, ConsultantRow>(table),
                  $$ConsultantsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ordersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ordersRefs) db.orders],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ordersRefs)
                    await $_getPrefetchedDataByColumns<
                      ConsultantRow,
                      $ConsultantsTable,
                      OrderRow,
                      $OrdersTable
                    >(
                      currentTable: table,
                      referencedTable: $$ConsultantsTableReferences
                          ._ordersRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ConsultantsTableReferences(
                            db,
                            table,
                            p0,
                          ).ordersRefs,
                      currentColumn: 'id',
                      referencedColumn: 'consultant_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ConsultantsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsultantsTable,
      ConsultantRow,
      $$ConsultantsTableFilterComposer,
      $$ConsultantsTableOrderingComposer,
      $$ConsultantsTableAnnotationComposer,
      $$ConsultantsTableCreateCompanionBuilder,
      $$ConsultantsTableUpdateCompanionBuilder,
      (ConsultantRow, $$ConsultantsTableReferences),
      ConsultantRow,
      PrefetchHooks Function({bool ordersRefs})
    >;
typedef $$OrdersTableCreateCompanionBuilder = OrdersCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required int number,
  required String customerId,
  Value<String?> consultantId,
  required DateTime orderDate,
  Value<DateTime?> promisedDate,
  required OrderStatus status,
  Value<DateTime?> deliveredAt,
  required int totalAmount,
  Value<int> rowid,
});
typedef $$OrdersTableUpdateCompanionBuilder = OrdersCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> number,
  Value<String> customerId,
  Value<String?> consultantId,
  Value<DateTime> orderDate,
  Value<DateTime?> promisedDate,
  Value<OrderStatus> status,
  Value<DateTime?> deliveredAt,
  Value<int> totalAmount,
  Value<int> rowid,
});

final class $$OrdersTableReferences
    extends BaseReferences<_$AppDatabase, $OrdersTable, OrderRow> {
  $$OrdersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CustomersTable _customerIdTable(_$AppDatabase db) =>
      db.customers.createAlias('orders__customer_id__customers__id');

  $$CustomersTableProcessedTableManager get customerId {
    final $_column = $_itemColumn<String>('customer_id')!;

    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ConsultantsTable _consultantIdTable(_$AppDatabase db) =>
      db.consultants.createAlias('orders__consultant_id__consultants__id');

  $$ConsultantsTableProcessedTableManager? get consultantId {
    final $_column = $_itemColumn<String>('consultant_id');
    if ($_column == null) return null;
    final manager = $$ConsultantsTableTableManager(
      $_db,
      $_db.consultants,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_consultantIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PaymentsTable, List<PaymentRow>>
  _paymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.payments,
    aliasName: 'orders__id__payments__order_id',
  );

  $$PaymentsTableProcessedTableManager get paymentsRefs {
    final manager = $$PaymentsTableTableManager(
      $_db,
      $_db.payments,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrescriptionsTable, List<PrescriptionRow>>
  _prescriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.prescriptions,
    aliasName: 'orders__id__prescriptions__order_id',
  );

  $$PrescriptionsTableProcessedTableManager get prescriptionsRefs {
    final manager = $$PrescriptionsTableTableManager(
      $_db,
      $_db.prescriptions,
    ).filter((f) => f.orderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_prescriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OrdersTableFilterComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get orderDate => $composableBuilder(
    column: $table.orderDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get promisedDate => $composableBuilder(
    column: $table.promisedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OrderStatus, OrderStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnFilters(column),
  );

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConsultantsTableFilterComposer get consultantId {
    final $$ConsultantsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consultantId,
      referencedTable: $db.consultants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsultantsTableFilterComposer(
            $db: $db,
            $table: $db.consultants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paymentsRefs(
    Expression<bool> Function($$PaymentsTableFilterComposer f) f,
  ) {
    final $$PaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableFilterComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> prescriptionsRefs(
    Expression<bool> Function($$PrescriptionsTableFilterComposer f) f,
  ) {
    final $$PrescriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableFilterComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrdersTableOrderingComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get orderDate => $composableBuilder(
    column: $table.orderDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get promisedDate => $composableBuilder(
    column: $table.promisedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => ColumnOrderings(column),
  );

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConsultantsTableOrderingComposer get consultantId {
    final $$ConsultantsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consultantId,
      referencedTable: $db.consultants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsultantsTableOrderingComposer(
            $db: $db,
            $table: $db.consultants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OrdersTableAnnotationComposer
    extends Composer<_$AppDatabase, $OrdersTable> {
  $$OrdersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<DateTime> get orderDate =>
      $composableBuilder(column: $table.orderDate, builder: (column) => column);

  GeneratedColumn<DateTime> get promisedDate => $composableBuilder(
    column: $table.promisedDate,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<OrderStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get deliveredAt => $composableBuilder(
    column: $table.deliveredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalAmount => $composableBuilder(
    column: $table.totalAmount,
    builder: (column) => column,
  );

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ConsultantsTableAnnotationComposer get consultantId {
    final $$ConsultantsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.consultantId,
      referencedTable: $db.consultants,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ConsultantsTableAnnotationComposer(
            $db: $db,
            $table: $db.consultants,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> paymentsRefs<T extends Object>(
    Expression<T> Function($$PaymentsTableAnnotationComposer a) f,
  ) {
    final $$PaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.payments,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.payments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> prescriptionsRefs<T extends Object>(
    Expression<T> Function($$PrescriptionsTableAnnotationComposer a) f,
  ) {
    final $$PrescriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prescriptions,
      getReferencedColumn: (t) => t.orderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrescriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.prescriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OrdersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OrdersTable,
          OrderRow,
          $$OrdersTableFilterComposer,
          $$OrdersTableOrderingComposer,
          $$OrdersTableAnnotationComposer,
          $$OrdersTableCreateCompanionBuilder,
          $$OrdersTableUpdateCompanionBuilder,
          (OrderRow, $$OrdersTableReferences),
          OrderRow,
          PrefetchHooks Function({
            bool customerId,
            bool consultantId,
            bool paymentsRefs,
            bool prescriptionsRefs,
          })
        > {
  $$OrdersTableTableManager(_$AppDatabase db, $OrdersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OrdersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OrdersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OrdersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> customerId = const Value.absent(),
                Value<String?> consultantId = const Value.absent(),
                Value<DateTime> orderDate = const Value.absent(),
                Value<DateTime?> promisedDate = const Value.absent(),
                Value<OrderStatus> status = const Value.absent(),
                Value<DateTime?> deliveredAt = const Value.absent(),
                Value<int> totalAmount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                number: number,
                customerId: customerId,
                consultantId: consultantId,
                orderDate: orderDate,
                promisedDate: promisedDate,
                status: status,
                deliveredAt: deliveredAt,
                totalAmount: totalAmount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required int number,
                required String customerId,
                Value<String?> consultantId = const Value.absent(),
                required DateTime orderDate,
                Value<DateTime?> promisedDate = const Value.absent(),
                required OrderStatus status,
                Value<DateTime?> deliveredAt = const Value.absent(),
                required int totalAmount,
                Value<int> rowid = const Value.absent(),
              }) => OrdersCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                number: number,
                customerId: customerId,
                consultantId: consultantId,
                orderDate: orderDate,
                promisedDate: promisedDate,
                status: status,
                deliveredAt: deliveredAt,
                totalAmount: totalAmount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OrdersTable, OrderRow>(table),
                  $$OrdersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                customerId = false,
                consultantId = false,
                paymentsRefs = false,
                prescriptionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (paymentsRefs) db.payments,
                    if (prescriptionsRefs) db.prescriptions,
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
                        if (customerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.customerId,
                            referencedTable: $$OrdersTableReferences
                                ._customerIdTable(db),
                            referencedColumn: $$OrdersTableReferences
                                ._customerIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (consultantId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.consultantId,
                            referencedTable: $$OrdersTableReferences
                                ._consultantIdTable(db),
                            referencedColumn: $$OrdersTableReferences
                                ._consultantIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          OrderRow,
                          $OrdersTable,
                          PaymentRow,
                          $PaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OrdersTableReferences
                              ._paymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'order_id',
                          typedResults: items,
                        ),
                      if (prescriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          OrderRow,
                          $OrdersTable,
                          PrescriptionRow,
                          $PrescriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OrdersTableReferences
                              ._prescriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OrdersTableReferences(
                                db,
                                table,
                                p0,
                              ).prescriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'order_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OrdersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OrdersTable,
      OrderRow,
      $$OrdersTableFilterComposer,
      $$OrdersTableOrderingComposer,
      $$OrdersTableAnnotationComposer,
      $$OrdersTableCreateCompanionBuilder,
      $$OrdersTableUpdateCompanionBuilder,
      (OrderRow, $$OrdersTableReferences),
      OrderRow,
      PrefetchHooks Function({
        bool customerId,
        bool consultantId,
        bool paymentsRefs,
        bool prescriptionsRefs,
      })
    >;
typedef $$PaymentsTableCreateCompanionBuilder = PaymentsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String orderId,
  required int amount,
  required DateTime paidAt,
  required PaymentMethod method,
  required String receivedBy,
  Value<int> rowid,
});
typedef $$PaymentsTableUpdateCompanionBuilder = PaymentsCompanion Function({
  Value<String> id,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> orderId,
  Value<int> amount,
  Value<DateTime> paidAt,
  Value<PaymentMethod> method,
  Value<String> receivedBy,
  Value<int> rowid,
});

final class $$PaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $PaymentsTable, PaymentRow> {
  $$PaymentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OrdersTable _orderIdTable(_$AppDatabase db) =>
      db.orders.createAlias('payments__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UsersTable _receivedByTable(_$AppDatabase db) =>
      db.users.createAlias('payments__received_by__users__id');

  $$UsersTableProcessedTableManager get receivedBy {
    final $_column = $_itemColumn<String>('received_by')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_receivedByTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PaymentMethod, PaymentMethod, String>
  get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableFilterComposer get receivedBy {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivedBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get method => $composableBuilder(
    column: $table.method,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableOrderingComposer get receivedBy {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivedBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PaymentsTable> {
  $$PaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PaymentMethod, String> get method =>
      $composableBuilder(column: $table.method, builder: (column) => column);

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableAnnotationComposer get receivedBy {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.receivedBy,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PaymentsTable,
          PaymentRow,
          $$PaymentsTableFilterComposer,
          $$PaymentsTableOrderingComposer,
          $$PaymentsTableAnnotationComposer,
          $$PaymentsTableCreateCompanionBuilder,
          $$PaymentsTableUpdateCompanionBuilder,
          (PaymentRow, $$PaymentsTableReferences),
          PaymentRow,
          PrefetchHooks Function({bool orderId, bool receivedBy})
        > {
  $$PaymentsTableTableManager(_$AppDatabase db, $PaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> paidAt = const Value.absent(),
                Value<PaymentMethod> method = const Value.absent(),
                Value<String> receivedBy = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                orderId: orderId,
                amount: amount,
                paidAt: paidAt,
                method: method,
                receivedBy: receivedBy,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String orderId,
                required int amount,
                required DateTime paidAt,
                required PaymentMethod method,
                required String receivedBy,
                Value<int> rowid = const Value.absent(),
              }) => PaymentsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                orderId: orderId,
                amount: amount,
                paidAt: paidAt,
                method: method,
                receivedBy: receivedBy,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentsTable, PaymentRow>(table),
                  $$PaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({orderId = false, receivedBy = false}) {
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
                    if (orderId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.orderId,
                        referencedTable: $$PaymentsTableReferences
                            ._orderIdTable(db),
                        referencedColumn: $$PaymentsTableReferences
                            ._orderIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (receivedBy) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.receivedBy,
                        referencedTable: $$PaymentsTableReferences
                            ._receivedByTable(db),
                        referencedColumn: $$PaymentsTableReferences
                            ._receivedByTable(db)
                            .id,
                      ) as T;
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

typedef $$PaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PaymentsTable,
      PaymentRow,
      $$PaymentsTableFilterComposer,
      $$PaymentsTableOrderingComposer,
      $$PaymentsTableAnnotationComposer,
      $$PaymentsTableCreateCompanionBuilder,
      $$PaymentsTableUpdateCompanionBuilder,
      (PaymentRow, $$PaymentsTableReferences),
      PaymentRow,
      PrefetchHooks Function({bool orderId, bool receivedBy})
    >;
typedef $$PrescriptionsTableCreateCompanionBuilder =
    PrescriptionsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String orderId,
      required DateTime prescribedOn,
      Value<int?> rightSph,
      Value<int?> rightCyl,
      Value<int?> rightAxis,
      Value<String?> rightVa,
      Value<String?> rightNearVa,
      Value<int?> rightAddition,
      Value<int?> rightClSph,
      Value<int?> rightClCyl,
      Value<int?> rightClAxis,
      Value<String?> rightClVa,
      Value<int?> leftSph,
      Value<int?> leftCyl,
      Value<int?> leftAxis,
      Value<String?> leftVa,
      Value<String?> leftNearVa,
      Value<int?> leftAddition,
      Value<int?> leftClSph,
      Value<int?> leftClCyl,
      Value<int?> leftClAxis,
      Value<String?> leftClVa,
      Value<int?> pdRight,
      Value<int?> pdLeft,
      Value<int?> pdTotal,
      Value<String?> medicine,
      Value<String?> notes,
      Value<int> rowid,
    });
typedef $$PrescriptionsTableUpdateCompanionBuilder =
    PrescriptionsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> orderId,
      Value<DateTime> prescribedOn,
      Value<int?> rightSph,
      Value<int?> rightCyl,
      Value<int?> rightAxis,
      Value<String?> rightVa,
      Value<String?> rightNearVa,
      Value<int?> rightAddition,
      Value<int?> rightClSph,
      Value<int?> rightClCyl,
      Value<int?> rightClAxis,
      Value<String?> rightClVa,
      Value<int?> leftSph,
      Value<int?> leftCyl,
      Value<int?> leftAxis,
      Value<String?> leftVa,
      Value<String?> leftNearVa,
      Value<int?> leftAddition,
      Value<int?> leftClSph,
      Value<int?> leftClCyl,
      Value<int?> leftClAxis,
      Value<String?> leftClVa,
      Value<int?> pdRight,
      Value<int?> pdLeft,
      Value<int?> pdTotal,
      Value<String?> medicine,
      Value<String?> notes,
      Value<int> rowid,
    });

final class $$PrescriptionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $PrescriptionsTable, PrescriptionRow> {
  $$PrescriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OrdersTable _orderIdTable(_$AppDatabase db) =>
      db.orders.createAlias('prescriptions__order_id__orders__id');

  $$OrdersTableProcessedTableManager get orderId {
    final $_column = $_itemColumn<String>('order_id')!;

    final manager = $$OrdersTableTableManager(
      $_db,
      $_db.orders,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_orderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PrescriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $PrescriptionsTable> {
  $$PrescriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get prescribedOn => $composableBuilder(
    column: $table.prescribedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightSph => $composableBuilder(
    column: $table.rightSph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightCyl => $composableBuilder(
    column: $table.rightCyl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightAxis => $composableBuilder(
    column: $table.rightAxis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rightVa => $composableBuilder(
    column: $table.rightVa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rightNearVa => $composableBuilder(
    column: $table.rightNearVa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightAddition => $composableBuilder(
    column: $table.rightAddition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightClSph => $composableBuilder(
    column: $table.rightClSph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightClCyl => $composableBuilder(
    column: $table.rightClCyl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rightClAxis => $composableBuilder(
    column: $table.rightClAxis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rightClVa => $composableBuilder(
    column: $table.rightClVa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftSph => $composableBuilder(
    column: $table.leftSph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftCyl => $composableBuilder(
    column: $table.leftCyl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftAxis => $composableBuilder(
    column: $table.leftAxis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leftVa => $composableBuilder(
    column: $table.leftVa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leftNearVa => $composableBuilder(
    column: $table.leftNearVa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftAddition => $composableBuilder(
    column: $table.leftAddition,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftClSph => $composableBuilder(
    column: $table.leftClSph,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftClCyl => $composableBuilder(
    column: $table.leftClCyl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get leftClAxis => $composableBuilder(
    column: $table.leftClAxis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get leftClVa => $composableBuilder(
    column: $table.leftClVa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pdRight => $composableBuilder(
    column: $table.pdRight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pdLeft => $composableBuilder(
    column: $table.pdLeft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pdTotal => $composableBuilder(
    column: $table.pdTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicine => $composableBuilder(
    column: $table.medicine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  $$OrdersTableFilterComposer get orderId {
    final $$OrdersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableFilterComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrescriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrescriptionsTable> {
  $$PrescriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get prescribedOn => $composableBuilder(
    column: $table.prescribedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightSph => $composableBuilder(
    column: $table.rightSph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightCyl => $composableBuilder(
    column: $table.rightCyl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightAxis => $composableBuilder(
    column: $table.rightAxis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rightVa => $composableBuilder(
    column: $table.rightVa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rightNearVa => $composableBuilder(
    column: $table.rightNearVa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightAddition => $composableBuilder(
    column: $table.rightAddition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightClSph => $composableBuilder(
    column: $table.rightClSph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightClCyl => $composableBuilder(
    column: $table.rightClCyl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rightClAxis => $composableBuilder(
    column: $table.rightClAxis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rightClVa => $composableBuilder(
    column: $table.rightClVa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftSph => $composableBuilder(
    column: $table.leftSph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftCyl => $composableBuilder(
    column: $table.leftCyl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftAxis => $composableBuilder(
    column: $table.leftAxis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leftVa => $composableBuilder(
    column: $table.leftVa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leftNearVa => $composableBuilder(
    column: $table.leftNearVa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftAddition => $composableBuilder(
    column: $table.leftAddition,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftClSph => $composableBuilder(
    column: $table.leftClSph,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftClCyl => $composableBuilder(
    column: $table.leftClCyl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get leftClAxis => $composableBuilder(
    column: $table.leftClAxis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get leftClVa => $composableBuilder(
    column: $table.leftClVa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pdRight => $composableBuilder(
    column: $table.pdRight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pdLeft => $composableBuilder(
    column: $table.pdLeft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pdTotal => $composableBuilder(
    column: $table.pdTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicine => $composableBuilder(
    column: $table.medicine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  $$OrdersTableOrderingComposer get orderId {
    final $$OrdersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableOrderingComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrescriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrescriptionsTable> {
  $$PrescriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get prescribedOn => $composableBuilder(
    column: $table.prescribedOn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rightSph =>
      $composableBuilder(column: $table.rightSph, builder: (column) => column);

  GeneratedColumn<int> get rightCyl =>
      $composableBuilder(column: $table.rightCyl, builder: (column) => column);

  GeneratedColumn<int> get rightAxis =>
      $composableBuilder(column: $table.rightAxis, builder: (column) => column);

  GeneratedColumn<String> get rightVa =>
      $composableBuilder(column: $table.rightVa, builder: (column) => column);

  GeneratedColumn<String> get rightNearVa => $composableBuilder(
    column: $table.rightNearVa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rightAddition => $composableBuilder(
    column: $table.rightAddition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rightClSph => $composableBuilder(
    column: $table.rightClSph,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rightClCyl => $composableBuilder(
    column: $table.rightClCyl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rightClAxis => $composableBuilder(
    column: $table.rightClAxis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rightClVa =>
      $composableBuilder(column: $table.rightClVa, builder: (column) => column);

  GeneratedColumn<int> get leftSph =>
      $composableBuilder(column: $table.leftSph, builder: (column) => column);

  GeneratedColumn<int> get leftCyl =>
      $composableBuilder(column: $table.leftCyl, builder: (column) => column);

  GeneratedColumn<int> get leftAxis =>
      $composableBuilder(column: $table.leftAxis, builder: (column) => column);

  GeneratedColumn<String> get leftVa =>
      $composableBuilder(column: $table.leftVa, builder: (column) => column);

  GeneratedColumn<String> get leftNearVa => $composableBuilder(
    column: $table.leftNearVa,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leftAddition => $composableBuilder(
    column: $table.leftAddition,
    builder: (column) => column,
  );

  GeneratedColumn<int> get leftClSph =>
      $composableBuilder(column: $table.leftClSph, builder: (column) => column);

  GeneratedColumn<int> get leftClCyl =>
      $composableBuilder(column: $table.leftClCyl, builder: (column) => column);

  GeneratedColumn<int> get leftClAxis => $composableBuilder(
    column: $table.leftClAxis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get leftClVa =>
      $composableBuilder(column: $table.leftClVa, builder: (column) => column);

  GeneratedColumn<int> get pdRight =>
      $composableBuilder(column: $table.pdRight, builder: (column) => column);

  GeneratedColumn<int> get pdLeft =>
      $composableBuilder(column: $table.pdLeft, builder: (column) => column);

  GeneratedColumn<int> get pdTotal =>
      $composableBuilder(column: $table.pdTotal, builder: (column) => column);

  GeneratedColumn<String> get medicine =>
      $composableBuilder(column: $table.medicine, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$OrdersTableAnnotationComposer get orderId {
    final $$OrdersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.orderId,
      referencedTable: $db.orders,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OrdersTableAnnotationComposer(
            $db: $db,
            $table: $db.orders,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrescriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrescriptionsTable,
          PrescriptionRow,
          $$PrescriptionsTableFilterComposer,
          $$PrescriptionsTableOrderingComposer,
          $$PrescriptionsTableAnnotationComposer,
          $$PrescriptionsTableCreateCompanionBuilder,
          $$PrescriptionsTableUpdateCompanionBuilder,
          (PrescriptionRow, $$PrescriptionsTableReferences),
          PrescriptionRow,
          PrefetchHooks Function({bool orderId})
        > {
  $$PrescriptionsTableTableManager(_$AppDatabase db, $PrescriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrescriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrescriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrescriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> orderId = const Value.absent(),
                Value<DateTime> prescribedOn = const Value.absent(),
                Value<int?> rightSph = const Value.absent(),
                Value<int?> rightCyl = const Value.absent(),
                Value<int?> rightAxis = const Value.absent(),
                Value<String?> rightVa = const Value.absent(),
                Value<String?> rightNearVa = const Value.absent(),
                Value<int?> rightAddition = const Value.absent(),
                Value<int?> rightClSph = const Value.absent(),
                Value<int?> rightClCyl = const Value.absent(),
                Value<int?> rightClAxis = const Value.absent(),
                Value<String?> rightClVa = const Value.absent(),
                Value<int?> leftSph = const Value.absent(),
                Value<int?> leftCyl = const Value.absent(),
                Value<int?> leftAxis = const Value.absent(),
                Value<String?> leftVa = const Value.absent(),
                Value<String?> leftNearVa = const Value.absent(),
                Value<int?> leftAddition = const Value.absent(),
                Value<int?> leftClSph = const Value.absent(),
                Value<int?> leftClCyl = const Value.absent(),
                Value<int?> leftClAxis = const Value.absent(),
                Value<String?> leftClVa = const Value.absent(),
                Value<int?> pdRight = const Value.absent(),
                Value<int?> pdLeft = const Value.absent(),
                Value<int?> pdTotal = const Value.absent(),
                Value<String?> medicine = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrescriptionsCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                orderId: orderId,
                prescribedOn: prescribedOn,
                rightSph: rightSph,
                rightCyl: rightCyl,
                rightAxis: rightAxis,
                rightVa: rightVa,
                rightNearVa: rightNearVa,
                rightAddition: rightAddition,
                rightClSph: rightClSph,
                rightClCyl: rightClCyl,
                rightClAxis: rightClAxis,
                rightClVa: rightClVa,
                leftSph: leftSph,
                leftCyl: leftCyl,
                leftAxis: leftAxis,
                leftVa: leftVa,
                leftNearVa: leftNearVa,
                leftAddition: leftAddition,
                leftClSph: leftClSph,
                leftClCyl: leftClCyl,
                leftClAxis: leftClAxis,
                leftClVa: leftClVa,
                pdRight: pdRight,
                pdLeft: pdLeft,
                pdTotal: pdTotal,
                medicine: medicine,
                notes: notes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String orderId,
                required DateTime prescribedOn,
                Value<int?> rightSph = const Value.absent(),
                Value<int?> rightCyl = const Value.absent(),
                Value<int?> rightAxis = const Value.absent(),
                Value<String?> rightVa = const Value.absent(),
                Value<String?> rightNearVa = const Value.absent(),
                Value<int?> rightAddition = const Value.absent(),
                Value<int?> rightClSph = const Value.absent(),
                Value<int?> rightClCyl = const Value.absent(),
                Value<int?> rightClAxis = const Value.absent(),
                Value<String?> rightClVa = const Value.absent(),
                Value<int?> leftSph = const Value.absent(),
                Value<int?> leftCyl = const Value.absent(),
                Value<int?> leftAxis = const Value.absent(),
                Value<String?> leftVa = const Value.absent(),
                Value<String?> leftNearVa = const Value.absent(),
                Value<int?> leftAddition = const Value.absent(),
                Value<int?> leftClSph = const Value.absent(),
                Value<int?> leftClCyl = const Value.absent(),
                Value<int?> leftClAxis = const Value.absent(),
                Value<String?> leftClVa = const Value.absent(),
                Value<int?> pdRight = const Value.absent(),
                Value<int?> pdLeft = const Value.absent(),
                Value<int?> pdTotal = const Value.absent(),
                Value<String?> medicine = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrescriptionsCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                orderId: orderId,
                prescribedOn: prescribedOn,
                rightSph: rightSph,
                rightCyl: rightCyl,
                rightAxis: rightAxis,
                rightVa: rightVa,
                rightNearVa: rightNearVa,
                rightAddition: rightAddition,
                rightClSph: rightClSph,
                rightClCyl: rightClCyl,
                rightClAxis: rightClAxis,
                rightClVa: rightClVa,
                leftSph: leftSph,
                leftCyl: leftCyl,
                leftAxis: leftAxis,
                leftVa: leftVa,
                leftNearVa: leftNearVa,
                leftAddition: leftAddition,
                leftClSph: leftClSph,
                leftClCyl: leftClCyl,
                leftClAxis: leftClAxis,
                leftClVa: leftClVa,
                pdRight: pdRight,
                pdLeft: pdLeft,
                pdTotal: pdTotal,
                medicine: medicine,
                notes: notes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrescriptionsTable, PrescriptionRow>(table),
                  $$PrescriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({orderId = false}) {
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
                    if (orderId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.orderId,
                        referencedTable: $$PrescriptionsTableReferences
                            ._orderIdTable(db),
                        referencedColumn: $$PrescriptionsTableReferences
                            ._orderIdTable(db)
                            .id,
                      ) as T;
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

typedef $$PrescriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrescriptionsTable,
      PrescriptionRow,
      $$PrescriptionsTableFilterComposer,
      $$PrescriptionsTableOrderingComposer,
      $$PrescriptionsTableAnnotationComposer,
      $$PrescriptionsTableCreateCompanionBuilder,
      $$PrescriptionsTableUpdateCompanionBuilder,
      (PrescriptionRow, $$PrescriptionsTableReferences),
      PrescriptionRow,
      PrefetchHooks Function({bool orderId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$ConsultantsTableTableManager get consultants =>
      $$ConsultantsTableTableManager(_db, _db.consultants);
  $$OrdersTableTableManager get orders =>
      $$OrdersTableTableManager(_db, _db.orders);
  $$PaymentsTableTableManager get payments =>
      $$PaymentsTableTableManager(_db, _db.payments);
  $$PrescriptionsTableTableManager get prescriptions =>
      $$PrescriptionsTableTableManager(_db, _db.prescriptions);
}
