// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $TemplateCategoriesTable extends TemplateCategories
    with TableInfo<$TemplateCategoriesTable, TemplateCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TemplateCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortMeta = const VerificationMeta('sort');
  @override
  late final GeneratedColumn<int> sort = GeneratedColumn<int>(
    'sort',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, key, nameAr, nameEn, sort];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'template_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<TemplateCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('sort')) {
      context.handle(
        _sortMeta,
        sort.isAcceptableOrUnknown(data['sort']!, _sortMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TemplateCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TemplateCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      sort: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort'],
      )!,
    );
  }

  @override
  $TemplateCategoriesTable createAlias(String alias) {
    return $TemplateCategoriesTable(attachedDatabase, alias);
  }
}

class TemplateCategory extends DataClass
    implements Insertable<TemplateCategory> {
  final String id;
  final String key;
  final String nameAr;
  final String nameEn;
  final int sort;
  const TemplateCategory({
    required this.id,
    required this.key,
    required this.nameAr,
    required this.nameEn,
    required this.sort,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['key'] = Variable<String>(key);
    map['name_ar'] = Variable<String>(nameAr);
    map['name_en'] = Variable<String>(nameEn);
    map['sort'] = Variable<int>(sort);
    return map;
  }

  TemplateCategoriesCompanion toCompanion(bool nullToAbsent) {
    return TemplateCategoriesCompanion(
      id: Value(id),
      key: Value(key),
      nameAr: Value(nameAr),
      nameEn: Value(nameEn),
      sort: Value(sort),
    );
  }

  factory TemplateCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TemplateCategory(
      id: serializer.fromJson<String>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      sort: serializer.fromJson<int>(json['sort']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'key': serializer.toJson<String>(key),
      'nameAr': serializer.toJson<String>(nameAr),
      'nameEn': serializer.toJson<String>(nameEn),
      'sort': serializer.toJson<int>(sort),
    };
  }

  TemplateCategory copyWith({
    String? id,
    String? key,
    String? nameAr,
    String? nameEn,
    int? sort,
  }) => TemplateCategory(
    id: id ?? this.id,
    key: key ?? this.key,
    nameAr: nameAr ?? this.nameAr,
    nameEn: nameEn ?? this.nameEn,
    sort: sort ?? this.sort,
  );
  TemplateCategory copyWithCompanion(TemplateCategoriesCompanion data) {
    return TemplateCategory(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      sort: data.sort.present ? data.sort.value : this.sort,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TemplateCategory(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameEn: $nameEn, ')
          ..write('sort: $sort')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, key, nameAr, nameEn, sort);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TemplateCategory &&
          other.id == this.id &&
          other.key == this.key &&
          other.nameAr == this.nameAr &&
          other.nameEn == this.nameEn &&
          other.sort == this.sort);
}

class TemplateCategoriesCompanion extends UpdateCompanion<TemplateCategory> {
  final Value<String> id;
  final Value<String> key;
  final Value<String> nameAr;
  final Value<String> nameEn;
  final Value<int> sort;
  final Value<int> rowid;
  const TemplateCategoriesCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TemplateCategoriesCompanion.insert({
    required String id,
    required String key,
    required String nameAr,
    required String nameEn,
    this.sort = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       key = Value(key),
       nameAr = Value(nameAr),
       nameEn = Value(nameEn);
  static Insertable<TemplateCategory> custom({
    Expression<String>? id,
    Expression<String>? key,
    Expression<String>? nameAr,
    Expression<String>? nameEn,
    Expression<int>? sort,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (nameAr != null) 'name_ar': nameAr,
      if (nameEn != null) 'name_en': nameEn,
      if (sort != null) 'sort': sort,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TemplateCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? key,
    Value<String>? nameAr,
    Value<String>? nameEn,
    Value<int>? sort,
    Value<int>? rowid,
  }) {
    return TemplateCategoriesCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      sort: sort ?? this.sort,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (sort.present) {
      map['sort'] = Variable<int>(sort.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TemplateCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameEn: $nameEn, ')
          ..write('sort: $sort, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DesignsTable extends Designs with TableInfo<$DesignsTable, Design> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DesignsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 200,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('design'),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES template_categories (id)',
    ),
  );
  static const VerificationMeta _widthUmMeta = const VerificationMeta(
    'widthUm',
  );
  @override
  late final GeneratedColumn<int> widthUm = GeneratedColumn<int>(
    'width_um',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightUmMeta = const VerificationMeta(
    'heightUm',
  );
  @override
  late final GeneratedColumn<int> heightUm = GeneratedColumn<int>(
    'height_um',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentJsonMeta = const VerificationMeta(
    'documentJson',
  );
  @override
  late final GeneratedColumn<String> documentJson = GeneratedColumn<String>(
    'document_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _schemaVersionMeta = const VerificationMeta(
    'schemaVersion',
  );
  @override
  late final GeneratedColumn<String> schemaVersion = GeneratedColumn<String>(
    'schema_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbnailMeta = const VerificationMeta(
    'thumbnail',
  );
  @override
  late final GeneratedColumn<Uint8List> thumbnail = GeneratedColumn<Uint8List>(
    'thumbnail',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _checksumSha256Meta = const VerificationMeta(
    'checksumSha256',
  );
  @override
  late final GeneratedColumn<String> checksumSha256 = GeneratedColumn<String>(
    'checksum_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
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
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    categoryId,
    widthUm,
    heightUm,
    documentJson,
    schemaVersion,
    thumbnail,
    checksumSha256,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'designs';
  @override
  VerificationContext validateIntegrity(
    Insertable<Design> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('width_um')) {
      context.handle(
        _widthUmMeta,
        widthUm.isAcceptableOrUnknown(data['width_um']!, _widthUmMeta),
      );
    } else if (isInserting) {
      context.missing(_widthUmMeta);
    }
    if (data.containsKey('height_um')) {
      context.handle(
        _heightUmMeta,
        heightUm.isAcceptableOrUnknown(data['height_um']!, _heightUmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightUmMeta);
    }
    if (data.containsKey('document_json')) {
      context.handle(
        _documentJsonMeta,
        documentJson.isAcceptableOrUnknown(
          data['document_json']!,
          _documentJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentJsonMeta);
    }
    if (data.containsKey('schema_version')) {
      context.handle(
        _schemaVersionMeta,
        schemaVersion.isAcceptableOrUnknown(
          data['schema_version']!,
          _schemaVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_schemaVersionMeta);
    }
    if (data.containsKey('thumbnail')) {
      context.handle(
        _thumbnailMeta,
        thumbnail.isAcceptableOrUnknown(data['thumbnail']!, _thumbnailMeta),
      );
    }
    if (data.containsKey('checksum_sha256')) {
      context.handle(
        _checksumSha256Meta,
        checksumSha256.isAcceptableOrUnknown(
          data['checksum_sha256']!,
          _checksumSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checksumSha256Meta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Design map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Design(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      widthUm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width_um'],
      )!,
      heightUm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_um'],
      )!,
      documentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_json'],
      )!,
      schemaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schema_version'],
      )!,
      thumbnail: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}thumbnail'],
      ),
      checksumSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}checksum_sha256'],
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
    );
  }

  @override
  $DesignsTable createAlias(String alias) {
    return $DesignsTable(attachedDatabase, alias);
  }
}

class Design extends DataClass implements Insertable<Design> {
  final String id;
  final String name;

  /// `design` or `template`.
  final String kind;
  final String? categoryId;
  final int widthUm;
  final int heightUm;
  final String documentJson;
  final String schemaVersion;
  final Uint8List? thumbnail;
  final String checksumSha256;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const Design({
    required this.id,
    required this.name,
    required this.kind,
    this.categoryId,
    required this.widthUm,
    required this.heightUm,
    required this.documentJson,
    required this.schemaVersion,
    this.thumbnail,
    required this.checksumSha256,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['width_um'] = Variable<int>(widthUm);
    map['height_um'] = Variable<int>(heightUm);
    map['document_json'] = Variable<String>(documentJson);
    map['schema_version'] = Variable<String>(schemaVersion);
    if (!nullToAbsent || thumbnail != null) {
      map['thumbnail'] = Variable<Uint8List>(thumbnail);
    }
    map['checksum_sha256'] = Variable<String>(checksumSha256);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  DesignsCompanion toCompanion(bool nullToAbsent) {
    return DesignsCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      widthUm: Value(widthUm),
      heightUm: Value(heightUm),
      documentJson: Value(documentJson),
      schemaVersion: Value(schemaVersion),
      thumbnail: thumbnail == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbnail),
      checksumSha256: Value(checksumSha256),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory Design.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Design(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      widthUm: serializer.fromJson<int>(json['widthUm']),
      heightUm: serializer.fromJson<int>(json['heightUm']),
      documentJson: serializer.fromJson<String>(json['documentJson']),
      schemaVersion: serializer.fromJson<String>(json['schemaVersion']),
      thumbnail: serializer.fromJson<Uint8List?>(json['thumbnail']),
      checksumSha256: serializer.fromJson<String>(json['checksumSha256']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'categoryId': serializer.toJson<String?>(categoryId),
      'widthUm': serializer.toJson<int>(widthUm),
      'heightUm': serializer.toJson<int>(heightUm),
      'documentJson': serializer.toJson<String>(documentJson),
      'schemaVersion': serializer.toJson<String>(schemaVersion),
      'thumbnail': serializer.toJson<Uint8List?>(thumbnail),
      'checksumSha256': serializer.toJson<String>(checksumSha256),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  Design copyWith({
    String? id,
    String? name,
    String? kind,
    Value<String?> categoryId = const Value.absent(),
    int? widthUm,
    int? heightUm,
    String? documentJson,
    String? schemaVersion,
    Value<Uint8List?> thumbnail = const Value.absent(),
    String? checksumSha256,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => Design(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    widthUm: widthUm ?? this.widthUm,
    heightUm: heightUm ?? this.heightUm,
    documentJson: documentJson ?? this.documentJson,
    schemaVersion: schemaVersion ?? this.schemaVersion,
    thumbnail: thumbnail.present ? thumbnail.value : this.thumbnail,
    checksumSha256: checksumSha256 ?? this.checksumSha256,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  Design copyWithCompanion(DesignsCompanion data) {
    return Design(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      widthUm: data.widthUm.present ? data.widthUm.value : this.widthUm,
      heightUm: data.heightUm.present ? data.heightUm.value : this.heightUm,
      documentJson: data.documentJson.present
          ? data.documentJson.value
          : this.documentJson,
      schemaVersion: data.schemaVersion.present
          ? data.schemaVersion.value
          : this.schemaVersion,
      thumbnail: data.thumbnail.present ? data.thumbnail.value : this.thumbnail,
      checksumSha256: data.checksumSha256.present
          ? data.checksumSha256.value
          : this.checksumSha256,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Design(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('widthUm: $widthUm, ')
          ..write('heightUm: $heightUm, ')
          ..write('documentJson: $documentJson, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('thumbnail: $thumbnail, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    categoryId,
    widthUm,
    heightUm,
    documentJson,
    schemaVersion,
    $driftBlobEquality.hash(thumbnail),
    checksumSha256,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Design &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.categoryId == this.categoryId &&
          other.widthUm == this.widthUm &&
          other.heightUm == this.heightUm &&
          other.documentJson == this.documentJson &&
          other.schemaVersion == this.schemaVersion &&
          $driftBlobEquality.equals(other.thumbnail, this.thumbnail) &&
          other.checksumSha256 == this.checksumSha256 &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class DesignsCompanion extends UpdateCompanion<Design> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<String?> categoryId;
  final Value<int> widthUm;
  final Value<int> heightUm;
  final Value<String> documentJson;
  final Value<String> schemaVersion;
  final Value<Uint8List?> thumbnail;
  final Value<String> checksumSha256;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const DesignsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.widthUm = const Value.absent(),
    this.heightUm = const Value.absent(),
    this.documentJson = const Value.absent(),
    this.schemaVersion = const Value.absent(),
    this.thumbnail = const Value.absent(),
    this.checksumSha256 = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DesignsCompanion.insert({
    required String id,
    required String name,
    this.kind = const Value.absent(),
    this.categoryId = const Value.absent(),
    required int widthUm,
    required int heightUm,
    required String documentJson,
    required String schemaVersion,
    this.thumbnail = const Value.absent(),
    required String checksumSha256,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       widthUm = Value(widthUm),
       heightUm = Value(heightUm),
       documentJson = Value(documentJson),
       schemaVersion = Value(schemaVersion),
       checksumSha256 = Value(checksumSha256),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Design> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? categoryId,
    Expression<int>? widthUm,
    Expression<int>? heightUm,
    Expression<String>? documentJson,
    Expression<String>? schemaVersion,
    Expression<Uint8List>? thumbnail,
    Expression<String>? checksumSha256,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (categoryId != null) 'category_id': categoryId,
      if (widthUm != null) 'width_um': widthUm,
      if (heightUm != null) 'height_um': heightUm,
      if (documentJson != null) 'document_json': documentJson,
      if (schemaVersion != null) 'schema_version': schemaVersion,
      if (thumbnail != null) 'thumbnail': thumbnail,
      if (checksumSha256 != null) 'checksum_sha256': checksumSha256,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DesignsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<String?>? categoryId,
    Value<int>? widthUm,
    Value<int>? heightUm,
    Value<String>? documentJson,
    Value<String>? schemaVersion,
    Value<Uint8List?>? thumbnail,
    Value<String>? checksumSha256,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return DesignsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      categoryId: categoryId ?? this.categoryId,
      widthUm: widthUm ?? this.widthUm,
      heightUm: heightUm ?? this.heightUm,
      documentJson: documentJson ?? this.documentJson,
      schemaVersion: schemaVersion ?? this.schemaVersion,
      thumbnail: thumbnail ?? this.thumbnail,
      checksumSha256: checksumSha256 ?? this.checksumSha256,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (widthUm.present) {
      map['width_um'] = Variable<int>(widthUm.value);
    }
    if (heightUm.present) {
      map['height_um'] = Variable<int>(heightUm.value);
    }
    if (documentJson.present) {
      map['document_json'] = Variable<String>(documentJson.value);
    }
    if (schemaVersion.present) {
      map['schema_version'] = Variable<String>(schemaVersion.value);
    }
    if (thumbnail.present) {
      map['thumbnail'] = Variable<Uint8List>(thumbnail.value);
    }
    if (checksumSha256.present) {
      map['checksum_sha256'] = Variable<String>(checksumSha256.value);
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
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DesignsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('categoryId: $categoryId, ')
          ..write('widthUm: $widthUm, ')
          ..write('heightUm: $heightUm, ')
          ..write('documentJson: $documentJson, ')
          ..write('schemaVersion: $schemaVersion, ')
          ..write('thumbnail: $thumbnail, ')
          ..write('checksumSha256: $checksumSha256, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DesignRevisionsTable extends DesignRevisions
    with TableInfo<$DesignRevisionsTable, DesignRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DesignRevisionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _designIdMeta = const VerificationMeta(
    'designId',
  );
  @override
  late final GeneratedColumn<String> designId = GeneratedColumn<String>(
    'design_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES designs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _revisionNoMeta = const VerificationMeta(
    'revisionNo',
  );
  @override
  late final GeneratedColumn<int> revisionNo = GeneratedColumn<int>(
    'revision_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentJsonMeta = const VerificationMeta(
    'documentJson',
  );
  @override
  late final GeneratedColumn<String> documentJson = GeneratedColumn<String>(
    'document_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    designId,
    revisionNo,
    documentJson,
    reason,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'design_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DesignRevision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('design_id')) {
      context.handle(
        _designIdMeta,
        designId.isAcceptableOrUnknown(data['design_id']!, _designIdMeta),
      );
    } else if (isInserting) {
      context.missing(_designIdMeta);
    }
    if (data.containsKey('revision_no')) {
      context.handle(
        _revisionNoMeta,
        revisionNo.isAcceptableOrUnknown(data['revision_no']!, _revisionNoMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionNoMeta);
    }
    if (data.containsKey('document_json')) {
      context.handle(
        _documentJsonMeta,
        documentJson.isAcceptableOrUnknown(
          data['document_json']!,
          _documentJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentJsonMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {designId, revisionNo},
  ];
  @override
  DesignRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DesignRevision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      designId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}design_id'],
      )!,
      revisionNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_no'],
      )!,
      documentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_json'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DesignRevisionsTable createAlias(String alias) {
    return $DesignRevisionsTable(attachedDatabase, alias);
  }
}

class DesignRevision extends DataClass implements Insertable<DesignRevision> {
  final int id;
  final String designId;
  final int revisionNo;
  final String documentJson;

  /// `autosave` or `manual`.
  final String reason;
  final DateTime createdAt;
  const DesignRevision({
    required this.id,
    required this.designId,
    required this.revisionNo,
    required this.documentJson,
    required this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['design_id'] = Variable<String>(designId);
    map['revision_no'] = Variable<int>(revisionNo);
    map['document_json'] = Variable<String>(documentJson);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DesignRevisionsCompanion toCompanion(bool nullToAbsent) {
    return DesignRevisionsCompanion(
      id: Value(id),
      designId: Value(designId),
      revisionNo: Value(revisionNo),
      documentJson: Value(documentJson),
      reason: Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory DesignRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DesignRevision(
      id: serializer.fromJson<int>(json['id']),
      designId: serializer.fromJson<String>(json['designId']),
      revisionNo: serializer.fromJson<int>(json['revisionNo']),
      documentJson: serializer.fromJson<String>(json['documentJson']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'designId': serializer.toJson<String>(designId),
      'revisionNo': serializer.toJson<int>(revisionNo),
      'documentJson': serializer.toJson<String>(documentJson),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DesignRevision copyWith({
    int? id,
    String? designId,
    int? revisionNo,
    String? documentJson,
    String? reason,
    DateTime? createdAt,
  }) => DesignRevision(
    id: id ?? this.id,
    designId: designId ?? this.designId,
    revisionNo: revisionNo ?? this.revisionNo,
    documentJson: documentJson ?? this.documentJson,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  DesignRevision copyWithCompanion(DesignRevisionsCompanion data) {
    return DesignRevision(
      id: data.id.present ? data.id.value : this.id,
      designId: data.designId.present ? data.designId.value : this.designId,
      revisionNo: data.revisionNo.present
          ? data.revisionNo.value
          : this.revisionNo,
      documentJson: data.documentJson.present
          ? data.documentJson.value
          : this.documentJson,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DesignRevision(')
          ..write('id: $id, ')
          ..write('designId: $designId, ')
          ..write('revisionNo: $revisionNo, ')
          ..write('documentJson: $documentJson, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, designId, revisionNo, documentJson, reason, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DesignRevision &&
          other.id == this.id &&
          other.designId == this.designId &&
          other.revisionNo == this.revisionNo &&
          other.documentJson == this.documentJson &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class DesignRevisionsCompanion extends UpdateCompanion<DesignRevision> {
  final Value<int> id;
  final Value<String> designId;
  final Value<int> revisionNo;
  final Value<String> documentJson;
  final Value<String> reason;
  final Value<DateTime> createdAt;
  const DesignRevisionsCompanion({
    this.id = const Value.absent(),
    this.designId = const Value.absent(),
    this.revisionNo = const Value.absent(),
    this.documentJson = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  DesignRevisionsCompanion.insert({
    this.id = const Value.absent(),
    required String designId,
    required int revisionNo,
    required String documentJson,
    required String reason,
    required DateTime createdAt,
  }) : designId = Value(designId),
       revisionNo = Value(revisionNo),
       documentJson = Value(documentJson),
       reason = Value(reason),
       createdAt = Value(createdAt);
  static Insertable<DesignRevision> custom({
    Expression<int>? id,
    Expression<String>? designId,
    Expression<int>? revisionNo,
    Expression<String>? documentJson,
    Expression<String>? reason,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (designId != null) 'design_id': designId,
      if (revisionNo != null) 'revision_no': revisionNo,
      if (documentJson != null) 'document_json': documentJson,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  DesignRevisionsCompanion copyWith({
    Value<int>? id,
    Value<String>? designId,
    Value<int>? revisionNo,
    Value<String>? documentJson,
    Value<String>? reason,
    Value<DateTime>? createdAt,
  }) {
    return DesignRevisionsCompanion(
      id: id ?? this.id,
      designId: designId ?? this.designId,
      revisionNo: revisionNo ?? this.revisionNo,
      documentJson: documentJson ?? this.documentJson,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (designId.present) {
      map['design_id'] = Variable<String>(designId.value);
    }
    if (revisionNo.present) {
      map['revision_no'] = Variable<int>(revisionNo.value);
    }
    if (documentJson.present) {
      map['document_json'] = Variable<String>(documentJson.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DesignRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('designId: $designId, ')
          ..write('revisionNo: $revisionNo, ')
          ..write('documentJson: $documentJson, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthPxMeta = const VerificationMeta(
    'widthPx',
  );
  @override
  late final GeneratedColumn<int> widthPx = GeneratedColumn<int>(
    'width_px',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heightPxMeta = const VerificationMeta(
    'heightPx',
  );
  @override
  late final GeneratedColumn<int> heightPx = GeneratedColumn<int>(
    'height_px',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sha256,
    mime,
    bytes,
    path,
    widthPx,
    heightPx,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    }
    if (data.containsKey('width_px')) {
      context.handle(
        _widthPxMeta,
        widthPx.isAcceptableOrUnknown(data['width_px']!, _widthPxMeta),
      );
    }
    if (data.containsKey('height_px')) {
      context.handle(
        _heightPxMeta,
        heightPx.isAcceptableOrUnknown(data['height_px']!, _heightPxMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      ),
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      ),
      widthPx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width_px'],
      ),
      heightPx: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_px'],
      ),
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }
}

class Asset extends DataClass implements Insertable<Asset> {
  final String id;
  final String sha256;
  final String mime;
  final Uint8List? bytes;
  final String? path;
  final int? widthPx;
  final int? heightPx;
  const Asset({
    required this.id,
    required this.sha256,
    required this.mime,
    this.bytes,
    this.path,
    this.widthPx,
    this.heightPx,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sha256'] = Variable<String>(sha256);
    map['mime'] = Variable<String>(mime);
    if (!nullToAbsent || bytes != null) {
      map['bytes'] = Variable<Uint8List>(bytes);
    }
    if (!nullToAbsent || path != null) {
      map['path'] = Variable<String>(path);
    }
    if (!nullToAbsent || widthPx != null) {
      map['width_px'] = Variable<int>(widthPx);
    }
    if (!nullToAbsent || heightPx != null) {
      map['height_px'] = Variable<int>(heightPx);
    }
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      sha256: Value(sha256),
      mime: Value(mime),
      bytes: bytes == null && nullToAbsent
          ? const Value.absent()
          : Value(bytes),
      path: path == null && nullToAbsent ? const Value.absent() : Value(path),
      widthPx: widthPx == null && nullToAbsent
          ? const Value.absent()
          : Value(widthPx),
      heightPx: heightPx == null && nullToAbsent
          ? const Value.absent()
          : Value(heightPx),
    );
  }

  factory Asset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<String>(json['id']),
      sha256: serializer.fromJson<String>(json['sha256']),
      mime: serializer.fromJson<String>(json['mime']),
      bytes: serializer.fromJson<Uint8List?>(json['bytes']),
      path: serializer.fromJson<String?>(json['path']),
      widthPx: serializer.fromJson<int?>(json['widthPx']),
      heightPx: serializer.fromJson<int?>(json['heightPx']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sha256': serializer.toJson<String>(sha256),
      'mime': serializer.toJson<String>(mime),
      'bytes': serializer.toJson<Uint8List?>(bytes),
      'path': serializer.toJson<String?>(path),
      'widthPx': serializer.toJson<int?>(widthPx),
      'heightPx': serializer.toJson<int?>(heightPx),
    };
  }

  Asset copyWith({
    String? id,
    String? sha256,
    String? mime,
    Value<Uint8List?> bytes = const Value.absent(),
    Value<String?> path = const Value.absent(),
    Value<int?> widthPx = const Value.absent(),
    Value<int?> heightPx = const Value.absent(),
  }) => Asset(
    id: id ?? this.id,
    sha256: sha256 ?? this.sha256,
    mime: mime ?? this.mime,
    bytes: bytes.present ? bytes.value : this.bytes,
    path: path.present ? path.value : this.path,
    widthPx: widthPx.present ? widthPx.value : this.widthPx,
    heightPx: heightPx.present ? heightPx.value : this.heightPx,
  );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      mime: data.mime.present ? data.mime.value : this.mime,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      path: data.path.present ? data.path.value : this.path,
      widthPx: data.widthPx.present ? data.widthPx.value : this.widthPx,
      heightPx: data.heightPx.present ? data.heightPx.value : this.heightPx,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('mime: $mime, ')
          ..write('bytes: $bytes, ')
          ..write('path: $path, ')
          ..write('widthPx: $widthPx, ')
          ..write('heightPx: $heightPx')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sha256,
    mime,
    $driftBlobEquality.hash(bytes),
    path,
    widthPx,
    heightPx,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.sha256 == this.sha256 &&
          other.mime == this.mime &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.path == this.path &&
          other.widthPx == this.widthPx &&
          other.heightPx == this.heightPx);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<String> id;
  final Value<String> sha256;
  final Value<String> mime;
  final Value<Uint8List?> bytes;
  final Value<String?> path;
  final Value<int?> widthPx;
  final Value<int?> heightPx;
  final Value<int> rowid;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.mime = const Value.absent(),
    this.bytes = const Value.absent(),
    this.path = const Value.absent(),
    this.widthPx = const Value.absent(),
    this.heightPx = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AssetsCompanion.insert({
    required String id,
    required String sha256,
    required String mime,
    this.bytes = const Value.absent(),
    this.path = const Value.absent(),
    this.widthPx = const Value.absent(),
    this.heightPx = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sha256 = Value(sha256),
       mime = Value(mime);
  static Insertable<Asset> custom({
    Expression<String>? id,
    Expression<String>? sha256,
    Expression<String>? mime,
    Expression<Uint8List>? bytes,
    Expression<String>? path,
    Expression<int>? widthPx,
    Expression<int>? heightPx,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sha256 != null) 'sha256': sha256,
      if (mime != null) 'mime': mime,
      if (bytes != null) 'bytes': bytes,
      if (path != null) 'path': path,
      if (widthPx != null) 'width_px': widthPx,
      if (heightPx != null) 'height_px': heightPx,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? sha256,
    Value<String>? mime,
    Value<Uint8List?>? bytes,
    Value<String?>? path,
    Value<int?>? widthPx,
    Value<int?>? heightPx,
    Value<int>? rowid,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      sha256: sha256 ?? this.sha256,
      mime: mime ?? this.mime,
      bytes: bytes ?? this.bytes,
      path: path ?? this.path,
      widthPx: widthPx ?? this.widthPx,
      heightPx: heightPx ?? this.heightPx,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (widthPx.present) {
      map['width_px'] = Variable<int>(widthPx.value);
    }
    if (heightPx.present) {
      map['height_px'] = Variable<int>(heightPx.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('mime: $mime, ')
          ..write('bytes: $bytes, ')
          ..write('path: $path, ')
          ..write('widthPx: $widthPx, ')
          ..write('heightPx: $heightPx, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrintersTable extends Printers with TableInfo<$PrintersTable, Printer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrintersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _modelMeta = const VerificationMeta('model');
  @override
  late final GeneratedColumn<String> model = GeneratedColumn<String>(
    'model',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transportMeta = const VerificationMeta(
    'transport',
  );
  @override
  late final GeneratedColumn<String> transport = GeneratedColumn<String>(
    'transport',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _transportParamsJsonMeta =
      const VerificationMeta('transportParamsJson');
  @override
  late final GeneratedColumn<String> transportParamsJson =
      GeneratedColumn<String>(
        'transport_params_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _dpiMeta = const VerificationMeta('dpi');
  @override
  late final GeneratedColumn<int> dpi = GeneratedColumn<int>(
    'dpi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _maxWidthDotsMeta = const VerificationMeta(
    'maxWidthDots',
  );
  @override
  late final GeneratedColumn<int> maxWidthDots = GeneratedColumn<int>(
    'max_width_dots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _imageMemoryBytesMeta = const VerificationMeta(
    'imageMemoryBytes',
  );
  @override
  late final GeneratedColumn<int> imageMemoryBytes = GeneratedColumn<int>(
    'image_memory_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(262144),
  );
  static const VerificationMeta _verifiedAtMeta = const VerificationMeta(
    'verifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> verifiedAt = GeneratedColumn<DateTime>(
    'verified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detectedAsMeta = const VerificationMeta(
    'detectedAs',
  );
  @override
  late final GeneratedColumn<String> detectedAs = GeneratedColumn<String>(
    'detected_as',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    model,
    language,
    transport,
    transportParamsJson,
    dpi,
    maxWidthDots,
    isDefault,
    imageMemoryBytes,
    verifiedAt,
    detectedAs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'printers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Printer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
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
    if (data.containsKey('model')) {
      context.handle(
        _modelMeta,
        model.isAcceptableOrUnknown(data['model']!, _modelMeta),
      );
    } else if (isInserting) {
      context.missing(_modelMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('transport')) {
      context.handle(
        _transportMeta,
        transport.isAcceptableOrUnknown(data['transport']!, _transportMeta),
      );
    } else if (isInserting) {
      context.missing(_transportMeta);
    }
    if (data.containsKey('transport_params_json')) {
      context.handle(
        _transportParamsJsonMeta,
        transportParamsJson.isAcceptableOrUnknown(
          data['transport_params_json']!,
          _transportParamsJsonMeta,
        ),
      );
    }
    if (data.containsKey('dpi')) {
      context.handle(
        _dpiMeta,
        dpi.isAcceptableOrUnknown(data['dpi']!, _dpiMeta),
      );
    } else if (isInserting) {
      context.missing(_dpiMeta);
    }
    if (data.containsKey('max_width_dots')) {
      context.handle(
        _maxWidthDotsMeta,
        maxWidthDots.isAcceptableOrUnknown(
          data['max_width_dots']!,
          _maxWidthDotsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_maxWidthDotsMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    if (data.containsKey('image_memory_bytes')) {
      context.handle(
        _imageMemoryBytesMeta,
        imageMemoryBytes.isAcceptableOrUnknown(
          data['image_memory_bytes']!,
          _imageMemoryBytesMeta,
        ),
      );
    }
    if (data.containsKey('verified_at')) {
      context.handle(
        _verifiedAtMeta,
        verifiedAt.isAcceptableOrUnknown(data['verified_at']!, _verifiedAtMeta),
      );
    }
    if (data.containsKey('detected_as')) {
      context.handle(
        _detectedAsMeta,
        detectedAs.isAcceptableOrUnknown(data['detected_as']!, _detectedAsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Printer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Printer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      model: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      transport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport'],
      )!,
      transportParamsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport_params_json'],
      )!,
      dpi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dpi'],
      )!,
      maxWidthDots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_width_dots'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      imageMemoryBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}image_memory_bytes'],
      )!,
      verifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}verified_at'],
      ),
      detectedAs: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detected_as'],
      ),
    );
  }

  @override
  $PrintersTable createAlias(String alias) {
    return $PrintersTable(attachedDatabase, alias);
  }
}

class Printer extends DataClass implements Insertable<Printer> {
  final String id;
  final String displayName;
  final String model;

  /// `PrinterLanguage.name`: `epl2` | `zpl` | `raster` | `tspl` | `escpos` |
  /// `cpcl` | `systemDriver`.
  final String language;

  /// `winspool` | `usb` | `tcp` | `serial` | `system`.
  final String transport;
  final String transportParamsJson;
  final int dpi;
  final int maxWidthDots;
  final bool isDefault;

  /// Printer image memory the planner checks labels against (schema v2).
  /// TLP 2844 standard model: 256 KB SRAM.
  final int imageMemoryBytes;

  /// When the user confirmed a test label printed correctly; null =
  /// unverified (schema v3). Changing the language/DPI clears it.
  final DateTime? verifiedAt;

  /// How the language was suggested, e.g. `driver:TSC*@0.85` (schema v3).
  final String? detectedAs;
  const Printer({
    required this.id,
    required this.displayName,
    required this.model,
    required this.language,
    required this.transport,
    required this.transportParamsJson,
    required this.dpi,
    required this.maxWidthDots,
    required this.isDefault,
    required this.imageMemoryBytes,
    this.verifiedAt,
    this.detectedAs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['model'] = Variable<String>(model);
    map['language'] = Variable<String>(language);
    map['transport'] = Variable<String>(transport);
    map['transport_params_json'] = Variable<String>(transportParamsJson);
    map['dpi'] = Variable<int>(dpi);
    map['max_width_dots'] = Variable<int>(maxWidthDots);
    map['is_default'] = Variable<bool>(isDefault);
    map['image_memory_bytes'] = Variable<int>(imageMemoryBytes);
    if (!nullToAbsent || verifiedAt != null) {
      map['verified_at'] = Variable<DateTime>(verifiedAt);
    }
    if (!nullToAbsent || detectedAs != null) {
      map['detected_as'] = Variable<String>(detectedAs);
    }
    return map;
  }

  PrintersCompanion toCompanion(bool nullToAbsent) {
    return PrintersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      model: Value(model),
      language: Value(language),
      transport: Value(transport),
      transportParamsJson: Value(transportParamsJson),
      dpi: Value(dpi),
      maxWidthDots: Value(maxWidthDots),
      isDefault: Value(isDefault),
      imageMemoryBytes: Value(imageMemoryBytes),
      verifiedAt: verifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedAt),
      detectedAs: detectedAs == null && nullToAbsent
          ? const Value.absent()
          : Value(detectedAs),
    );
  }

  factory Printer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Printer(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      model: serializer.fromJson<String>(json['model']),
      language: serializer.fromJson<String>(json['language']),
      transport: serializer.fromJson<String>(json['transport']),
      transportParamsJson: serializer.fromJson<String>(
        json['transportParamsJson'],
      ),
      dpi: serializer.fromJson<int>(json['dpi']),
      maxWidthDots: serializer.fromJson<int>(json['maxWidthDots']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      imageMemoryBytes: serializer.fromJson<int>(json['imageMemoryBytes']),
      verifiedAt: serializer.fromJson<DateTime?>(json['verifiedAt']),
      detectedAs: serializer.fromJson<String?>(json['detectedAs']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'model': serializer.toJson<String>(model),
      'language': serializer.toJson<String>(language),
      'transport': serializer.toJson<String>(transport),
      'transportParamsJson': serializer.toJson<String>(transportParamsJson),
      'dpi': serializer.toJson<int>(dpi),
      'maxWidthDots': serializer.toJson<int>(maxWidthDots),
      'isDefault': serializer.toJson<bool>(isDefault),
      'imageMemoryBytes': serializer.toJson<int>(imageMemoryBytes),
      'verifiedAt': serializer.toJson<DateTime?>(verifiedAt),
      'detectedAs': serializer.toJson<String?>(detectedAs),
    };
  }

  Printer copyWith({
    String? id,
    String? displayName,
    String? model,
    String? language,
    String? transport,
    String? transportParamsJson,
    int? dpi,
    int? maxWidthDots,
    bool? isDefault,
    int? imageMemoryBytes,
    Value<DateTime?> verifiedAt = const Value.absent(),
    Value<String?> detectedAs = const Value.absent(),
  }) => Printer(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    model: model ?? this.model,
    language: language ?? this.language,
    transport: transport ?? this.transport,
    transportParamsJson: transportParamsJson ?? this.transportParamsJson,
    dpi: dpi ?? this.dpi,
    maxWidthDots: maxWidthDots ?? this.maxWidthDots,
    isDefault: isDefault ?? this.isDefault,
    imageMemoryBytes: imageMemoryBytes ?? this.imageMemoryBytes,
    verifiedAt: verifiedAt.present ? verifiedAt.value : this.verifiedAt,
    detectedAs: detectedAs.present ? detectedAs.value : this.detectedAs,
  );
  Printer copyWithCompanion(PrintersCompanion data) {
    return Printer(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      model: data.model.present ? data.model.value : this.model,
      language: data.language.present ? data.language.value : this.language,
      transport: data.transport.present ? data.transport.value : this.transport,
      transportParamsJson: data.transportParamsJson.present
          ? data.transportParamsJson.value
          : this.transportParamsJson,
      dpi: data.dpi.present ? data.dpi.value : this.dpi,
      maxWidthDots: data.maxWidthDots.present
          ? data.maxWidthDots.value
          : this.maxWidthDots,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      imageMemoryBytes: data.imageMemoryBytes.present
          ? data.imageMemoryBytes.value
          : this.imageMemoryBytes,
      verifiedAt: data.verifiedAt.present
          ? data.verifiedAt.value
          : this.verifiedAt,
      detectedAs: data.detectedAs.present
          ? data.detectedAs.value
          : this.detectedAs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Printer(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('model: $model, ')
          ..write('language: $language, ')
          ..write('transport: $transport, ')
          ..write('transportParamsJson: $transportParamsJson, ')
          ..write('dpi: $dpi, ')
          ..write('maxWidthDots: $maxWidthDots, ')
          ..write('isDefault: $isDefault, ')
          ..write('imageMemoryBytes: $imageMemoryBytes, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('detectedAs: $detectedAs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    model,
    language,
    transport,
    transportParamsJson,
    dpi,
    maxWidthDots,
    isDefault,
    imageMemoryBytes,
    verifiedAt,
    detectedAs,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Printer &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.model == this.model &&
          other.language == this.language &&
          other.transport == this.transport &&
          other.transportParamsJson == this.transportParamsJson &&
          other.dpi == this.dpi &&
          other.maxWidthDots == this.maxWidthDots &&
          other.isDefault == this.isDefault &&
          other.imageMemoryBytes == this.imageMemoryBytes &&
          other.verifiedAt == this.verifiedAt &&
          other.detectedAs == this.detectedAs);
}

class PrintersCompanion extends UpdateCompanion<Printer> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<String> model;
  final Value<String> language;
  final Value<String> transport;
  final Value<String> transportParamsJson;
  final Value<int> dpi;
  final Value<int> maxWidthDots;
  final Value<bool> isDefault;
  final Value<int> imageMemoryBytes;
  final Value<DateTime?> verifiedAt;
  final Value<String?> detectedAs;
  final Value<int> rowid;
  const PrintersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.model = const Value.absent(),
    this.language = const Value.absent(),
    this.transport = const Value.absent(),
    this.transportParamsJson = const Value.absent(),
    this.dpi = const Value.absent(),
    this.maxWidthDots = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.imageMemoryBytes = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.detectedAs = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrintersCompanion.insert({
    required String id,
    required String displayName,
    required String model,
    required String language,
    required String transport,
    this.transportParamsJson = const Value.absent(),
    required int dpi,
    required int maxWidthDots,
    this.isDefault = const Value.absent(),
    this.imageMemoryBytes = const Value.absent(),
    this.verifiedAt = const Value.absent(),
    this.detectedAs = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       model = Value(model),
       language = Value(language),
       transport = Value(transport),
       dpi = Value(dpi),
       maxWidthDots = Value(maxWidthDots);
  static Insertable<Printer> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? model,
    Expression<String>? language,
    Expression<String>? transport,
    Expression<String>? transportParamsJson,
    Expression<int>? dpi,
    Expression<int>? maxWidthDots,
    Expression<bool>? isDefault,
    Expression<int>? imageMemoryBytes,
    Expression<DateTime>? verifiedAt,
    Expression<String>? detectedAs,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (model != null) 'model': model,
      if (language != null) 'language': language,
      if (transport != null) 'transport': transport,
      if (transportParamsJson != null)
        'transport_params_json': transportParamsJson,
      if (dpi != null) 'dpi': dpi,
      if (maxWidthDots != null) 'max_width_dots': maxWidthDots,
      if (isDefault != null) 'is_default': isDefault,
      if (imageMemoryBytes != null) 'image_memory_bytes': imageMemoryBytes,
      if (verifiedAt != null) 'verified_at': verifiedAt,
      if (detectedAs != null) 'detected_as': detectedAs,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrintersCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<String>? model,
    Value<String>? language,
    Value<String>? transport,
    Value<String>? transportParamsJson,
    Value<int>? dpi,
    Value<int>? maxWidthDots,
    Value<bool>? isDefault,
    Value<int>? imageMemoryBytes,
    Value<DateTime?>? verifiedAt,
    Value<String?>? detectedAs,
    Value<int>? rowid,
  }) {
    return PrintersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      model: model ?? this.model,
      language: language ?? this.language,
      transport: transport ?? this.transport,
      transportParamsJson: transportParamsJson ?? this.transportParamsJson,
      dpi: dpi ?? this.dpi,
      maxWidthDots: maxWidthDots ?? this.maxWidthDots,
      isDefault: isDefault ?? this.isDefault,
      imageMemoryBytes: imageMemoryBytes ?? this.imageMemoryBytes,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      detectedAs: detectedAs ?? this.detectedAs,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (model.present) {
      map['model'] = Variable<String>(model.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (transport.present) {
      map['transport'] = Variable<String>(transport.value);
    }
    if (transportParamsJson.present) {
      map['transport_params_json'] = Variable<String>(
        transportParamsJson.value,
      );
    }
    if (dpi.present) {
      map['dpi'] = Variable<int>(dpi.value);
    }
    if (maxWidthDots.present) {
      map['max_width_dots'] = Variable<int>(maxWidthDots.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (imageMemoryBytes.present) {
      map['image_memory_bytes'] = Variable<int>(imageMemoryBytes.value);
    }
    if (verifiedAt.present) {
      map['verified_at'] = Variable<DateTime>(verifiedAt.value);
    }
    if (detectedAs.present) {
      map['detected_as'] = Variable<String>(detectedAs.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('model: $model, ')
          ..write('language: $language, ')
          ..write('transport: $transport, ')
          ..write('transportParamsJson: $transportParamsJson, ')
          ..write('dpi: $dpi, ')
          ..write('maxWidthDots: $maxWidthDots, ')
          ..write('isDefault: $isDefault, ')
          ..write('imageMemoryBytes: $imageMemoryBytes, ')
          ..write('verifiedAt: $verifiedAt, ')
          ..write('detectedAs: $detectedAs, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrinterProfilesTable extends PrinterProfiles
    with TableInfo<$PrinterProfilesTable, PrinterProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrinterProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _printerIdMeta = const VerificationMeta(
    'printerId',
  );
  @override
  late final GeneratedColumn<String> printerId = GeneratedColumn<String>(
    'printer_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES printers (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaMeta = const VerificationMeta('media');
  @override
  late final GeneratedColumn<String> media = GeneratedColumn<String>(
    'media',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthUmMeta = const VerificationMeta(
    'widthUm',
  );
  @override
  late final GeneratedColumn<int> widthUm = GeneratedColumn<int>(
    'width_um',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightUmMeta = const VerificationMeta(
    'heightUm',
  );
  @override
  late final GeneratedColumn<int> heightUm = GeneratedColumn<int>(
    'height_um',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gapUmMeta = const VerificationMeta('gapUm');
  @override
  late final GeneratedColumn<int> gapUm = GeneratedColumn<int>(
    'gap_um',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speedMeta = const VerificationMeta('speed');
  @override
  late final GeneratedColumn<int> speed = GeneratedColumn<int>(
    'speed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _densityMeta = const VerificationMeta(
    'density',
  );
  @override
  late final GeneratedColumn<int> density = GeneratedColumn<int>(
    'density',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directionMeta = const VerificationMeta(
    'direction',
  );
  @override
  late final GeneratedColumn<String> direction = GeneratedColumn<String>(
    'direction',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _offsetXDotsMeta = const VerificationMeta(
    'offsetXDots',
  );
  @override
  late final GeneratedColumn<int> offsetXDots = GeneratedColumn<int>(
    'offset_x_dots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _offsetYDotsMeta = const VerificationMeta(
    'offsetYDots',
  );
  @override
  late final GeneratedColumn<int> offsetYDots = GeneratedColumn<int>(
    'offset_y_dots',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _calibratedAtMeta = const VerificationMeta(
    'calibratedAt',
  );
  @override
  late final GeneratedColumn<DateTime> calibratedAt = GeneratedColumn<DateTime>(
    'calibrated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stockPresetIdMeta = const VerificationMeta(
    'stockPresetId',
  );
  @override
  late final GeneratedColumn<String> stockPresetId = GeneratedColumn<String>(
    'stock_preset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    printerId,
    name,
    media,
    widthUm,
    heightUm,
    gapUm,
    speed,
    density,
    direction,
    offsetXDots,
    offsetYDots,
    calibratedAt,
    stockPresetId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'printer_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrinterProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('printer_id')) {
      context.handle(
        _printerIdMeta,
        printerId.isAcceptableOrUnknown(data['printer_id']!, _printerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_printerIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('media')) {
      context.handle(
        _mediaMeta,
        media.isAcceptableOrUnknown(data['media']!, _mediaMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaMeta);
    }
    if (data.containsKey('width_um')) {
      context.handle(
        _widthUmMeta,
        widthUm.isAcceptableOrUnknown(data['width_um']!, _widthUmMeta),
      );
    } else if (isInserting) {
      context.missing(_widthUmMeta);
    }
    if (data.containsKey('height_um')) {
      context.handle(
        _heightUmMeta,
        heightUm.isAcceptableOrUnknown(data['height_um']!, _heightUmMeta),
      );
    } else if (isInserting) {
      context.missing(_heightUmMeta);
    }
    if (data.containsKey('gap_um')) {
      context.handle(
        _gapUmMeta,
        gapUm.isAcceptableOrUnknown(data['gap_um']!, _gapUmMeta),
      );
    } else if (isInserting) {
      context.missing(_gapUmMeta);
    }
    if (data.containsKey('speed')) {
      context.handle(
        _speedMeta,
        speed.isAcceptableOrUnknown(data['speed']!, _speedMeta),
      );
    } else if (isInserting) {
      context.missing(_speedMeta);
    }
    if (data.containsKey('density')) {
      context.handle(
        _densityMeta,
        density.isAcceptableOrUnknown(data['density']!, _densityMeta),
      );
    } else if (isInserting) {
      context.missing(_densityMeta);
    }
    if (data.containsKey('direction')) {
      context.handle(
        _directionMeta,
        direction.isAcceptableOrUnknown(data['direction']!, _directionMeta),
      );
    } else if (isInserting) {
      context.missing(_directionMeta);
    }
    if (data.containsKey('offset_x_dots')) {
      context.handle(
        _offsetXDotsMeta,
        offsetXDots.isAcceptableOrUnknown(
          data['offset_x_dots']!,
          _offsetXDotsMeta,
        ),
      );
    }
    if (data.containsKey('offset_y_dots')) {
      context.handle(
        _offsetYDotsMeta,
        offsetYDots.isAcceptableOrUnknown(
          data['offset_y_dots']!,
          _offsetYDotsMeta,
        ),
      );
    }
    if (data.containsKey('calibrated_at')) {
      context.handle(
        _calibratedAtMeta,
        calibratedAt.isAcceptableOrUnknown(
          data['calibrated_at']!,
          _calibratedAtMeta,
        ),
      );
    }
    if (data.containsKey('stock_preset_id')) {
      context.handle(
        _stockPresetIdMeta,
        stockPresetId.isAcceptableOrUnknown(
          data['stock_preset_id']!,
          _stockPresetIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrinterProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrinterProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      printerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}printer_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      media: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media'],
      )!,
      widthUm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width_um'],
      )!,
      heightUm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height_um'],
      )!,
      gapUm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gap_um'],
      )!,
      speed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}speed'],
      )!,
      density: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}density'],
      )!,
      direction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direction'],
      )!,
      offsetXDots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_x_dots'],
      )!,
      offsetYDots: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_y_dots'],
      )!,
      calibratedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}calibrated_at'],
      ),
      stockPresetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stock_preset_id'],
      ),
    );
  }

  @override
  $PrinterProfilesTable createAlias(String alias) {
    return $PrinterProfilesTable(attachedDatabase, alias);
  }
}

class PrinterProfile extends DataClass implements Insertable<PrinterProfile> {
  final String id;
  final String printerId;
  final String name;

  /// `gap` | `blackMark` | `continuous` (`MediaType.name`).
  final String media;
  final int widthUm;
  final int heightUm;
  final int gapUm;
  final int speed;
  final int density;
  final String direction;
  final int offsetXDots;
  final int offsetYDots;
  final DateTime? calibratedAt;

  /// Label stock preset the profile started from (schema v3).
  final String? stockPresetId;
  const PrinterProfile({
    required this.id,
    required this.printerId,
    required this.name,
    required this.media,
    required this.widthUm,
    required this.heightUm,
    required this.gapUm,
    required this.speed,
    required this.density,
    required this.direction,
    required this.offsetXDots,
    required this.offsetYDots,
    this.calibratedAt,
    this.stockPresetId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['printer_id'] = Variable<String>(printerId);
    map['name'] = Variable<String>(name);
    map['media'] = Variable<String>(media);
    map['width_um'] = Variable<int>(widthUm);
    map['height_um'] = Variable<int>(heightUm);
    map['gap_um'] = Variable<int>(gapUm);
    map['speed'] = Variable<int>(speed);
    map['density'] = Variable<int>(density);
    map['direction'] = Variable<String>(direction);
    map['offset_x_dots'] = Variable<int>(offsetXDots);
    map['offset_y_dots'] = Variable<int>(offsetYDots);
    if (!nullToAbsent || calibratedAt != null) {
      map['calibrated_at'] = Variable<DateTime>(calibratedAt);
    }
    if (!nullToAbsent || stockPresetId != null) {
      map['stock_preset_id'] = Variable<String>(stockPresetId);
    }
    return map;
  }

  PrinterProfilesCompanion toCompanion(bool nullToAbsent) {
    return PrinterProfilesCompanion(
      id: Value(id),
      printerId: Value(printerId),
      name: Value(name),
      media: Value(media),
      widthUm: Value(widthUm),
      heightUm: Value(heightUm),
      gapUm: Value(gapUm),
      speed: Value(speed),
      density: Value(density),
      direction: Value(direction),
      offsetXDots: Value(offsetXDots),
      offsetYDots: Value(offsetYDots),
      calibratedAt: calibratedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(calibratedAt),
      stockPresetId: stockPresetId == null && nullToAbsent
          ? const Value.absent()
          : Value(stockPresetId),
    );
  }

  factory PrinterProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrinterProfile(
      id: serializer.fromJson<String>(json['id']),
      printerId: serializer.fromJson<String>(json['printerId']),
      name: serializer.fromJson<String>(json['name']),
      media: serializer.fromJson<String>(json['media']),
      widthUm: serializer.fromJson<int>(json['widthUm']),
      heightUm: serializer.fromJson<int>(json['heightUm']),
      gapUm: serializer.fromJson<int>(json['gapUm']),
      speed: serializer.fromJson<int>(json['speed']),
      density: serializer.fromJson<int>(json['density']),
      direction: serializer.fromJson<String>(json['direction']),
      offsetXDots: serializer.fromJson<int>(json['offsetXDots']),
      offsetYDots: serializer.fromJson<int>(json['offsetYDots']),
      calibratedAt: serializer.fromJson<DateTime?>(json['calibratedAt']),
      stockPresetId: serializer.fromJson<String?>(json['stockPresetId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'printerId': serializer.toJson<String>(printerId),
      'name': serializer.toJson<String>(name),
      'media': serializer.toJson<String>(media),
      'widthUm': serializer.toJson<int>(widthUm),
      'heightUm': serializer.toJson<int>(heightUm),
      'gapUm': serializer.toJson<int>(gapUm),
      'speed': serializer.toJson<int>(speed),
      'density': serializer.toJson<int>(density),
      'direction': serializer.toJson<String>(direction),
      'offsetXDots': serializer.toJson<int>(offsetXDots),
      'offsetYDots': serializer.toJson<int>(offsetYDots),
      'calibratedAt': serializer.toJson<DateTime?>(calibratedAt),
      'stockPresetId': serializer.toJson<String?>(stockPresetId),
    };
  }

  PrinterProfile copyWith({
    String? id,
    String? printerId,
    String? name,
    String? media,
    int? widthUm,
    int? heightUm,
    int? gapUm,
    int? speed,
    int? density,
    String? direction,
    int? offsetXDots,
    int? offsetYDots,
    Value<DateTime?> calibratedAt = const Value.absent(),
    Value<String?> stockPresetId = const Value.absent(),
  }) => PrinterProfile(
    id: id ?? this.id,
    printerId: printerId ?? this.printerId,
    name: name ?? this.name,
    media: media ?? this.media,
    widthUm: widthUm ?? this.widthUm,
    heightUm: heightUm ?? this.heightUm,
    gapUm: gapUm ?? this.gapUm,
    speed: speed ?? this.speed,
    density: density ?? this.density,
    direction: direction ?? this.direction,
    offsetXDots: offsetXDots ?? this.offsetXDots,
    offsetYDots: offsetYDots ?? this.offsetYDots,
    calibratedAt: calibratedAt.present ? calibratedAt.value : this.calibratedAt,
    stockPresetId: stockPresetId.present
        ? stockPresetId.value
        : this.stockPresetId,
  );
  PrinterProfile copyWithCompanion(PrinterProfilesCompanion data) {
    return PrinterProfile(
      id: data.id.present ? data.id.value : this.id,
      printerId: data.printerId.present ? data.printerId.value : this.printerId,
      name: data.name.present ? data.name.value : this.name,
      media: data.media.present ? data.media.value : this.media,
      widthUm: data.widthUm.present ? data.widthUm.value : this.widthUm,
      heightUm: data.heightUm.present ? data.heightUm.value : this.heightUm,
      gapUm: data.gapUm.present ? data.gapUm.value : this.gapUm,
      speed: data.speed.present ? data.speed.value : this.speed,
      density: data.density.present ? data.density.value : this.density,
      direction: data.direction.present ? data.direction.value : this.direction,
      offsetXDots: data.offsetXDots.present
          ? data.offsetXDots.value
          : this.offsetXDots,
      offsetYDots: data.offsetYDots.present
          ? data.offsetYDots.value
          : this.offsetYDots,
      calibratedAt: data.calibratedAt.present
          ? data.calibratedAt.value
          : this.calibratedAt,
      stockPresetId: data.stockPresetId.present
          ? data.stockPresetId.value
          : this.stockPresetId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrinterProfile(')
          ..write('id: $id, ')
          ..write('printerId: $printerId, ')
          ..write('name: $name, ')
          ..write('media: $media, ')
          ..write('widthUm: $widthUm, ')
          ..write('heightUm: $heightUm, ')
          ..write('gapUm: $gapUm, ')
          ..write('speed: $speed, ')
          ..write('density: $density, ')
          ..write('direction: $direction, ')
          ..write('offsetXDots: $offsetXDots, ')
          ..write('offsetYDots: $offsetYDots, ')
          ..write('calibratedAt: $calibratedAt, ')
          ..write('stockPresetId: $stockPresetId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    printerId,
    name,
    media,
    widthUm,
    heightUm,
    gapUm,
    speed,
    density,
    direction,
    offsetXDots,
    offsetYDots,
    calibratedAt,
    stockPresetId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrinterProfile &&
          other.id == this.id &&
          other.printerId == this.printerId &&
          other.name == this.name &&
          other.media == this.media &&
          other.widthUm == this.widthUm &&
          other.heightUm == this.heightUm &&
          other.gapUm == this.gapUm &&
          other.speed == this.speed &&
          other.density == this.density &&
          other.direction == this.direction &&
          other.offsetXDots == this.offsetXDots &&
          other.offsetYDots == this.offsetYDots &&
          other.calibratedAt == this.calibratedAt &&
          other.stockPresetId == this.stockPresetId);
}

class PrinterProfilesCompanion extends UpdateCompanion<PrinterProfile> {
  final Value<String> id;
  final Value<String> printerId;
  final Value<String> name;
  final Value<String> media;
  final Value<int> widthUm;
  final Value<int> heightUm;
  final Value<int> gapUm;
  final Value<int> speed;
  final Value<int> density;
  final Value<String> direction;
  final Value<int> offsetXDots;
  final Value<int> offsetYDots;
  final Value<DateTime?> calibratedAt;
  final Value<String?> stockPresetId;
  final Value<int> rowid;
  const PrinterProfilesCompanion({
    this.id = const Value.absent(),
    this.printerId = const Value.absent(),
    this.name = const Value.absent(),
    this.media = const Value.absent(),
    this.widthUm = const Value.absent(),
    this.heightUm = const Value.absent(),
    this.gapUm = const Value.absent(),
    this.speed = const Value.absent(),
    this.density = const Value.absent(),
    this.direction = const Value.absent(),
    this.offsetXDots = const Value.absent(),
    this.offsetYDots = const Value.absent(),
    this.calibratedAt = const Value.absent(),
    this.stockPresetId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrinterProfilesCompanion.insert({
    required String id,
    required String printerId,
    required String name,
    required String media,
    required int widthUm,
    required int heightUm,
    required int gapUm,
    required int speed,
    required int density,
    required String direction,
    this.offsetXDots = const Value.absent(),
    this.offsetYDots = const Value.absent(),
    this.calibratedAt = const Value.absent(),
    this.stockPresetId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       printerId = Value(printerId),
       name = Value(name),
       media = Value(media),
       widthUm = Value(widthUm),
       heightUm = Value(heightUm),
       gapUm = Value(gapUm),
       speed = Value(speed),
       density = Value(density),
       direction = Value(direction);
  static Insertable<PrinterProfile> custom({
    Expression<String>? id,
    Expression<String>? printerId,
    Expression<String>? name,
    Expression<String>? media,
    Expression<int>? widthUm,
    Expression<int>? heightUm,
    Expression<int>? gapUm,
    Expression<int>? speed,
    Expression<int>? density,
    Expression<String>? direction,
    Expression<int>? offsetXDots,
    Expression<int>? offsetYDots,
    Expression<DateTime>? calibratedAt,
    Expression<String>? stockPresetId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (printerId != null) 'printer_id': printerId,
      if (name != null) 'name': name,
      if (media != null) 'media': media,
      if (widthUm != null) 'width_um': widthUm,
      if (heightUm != null) 'height_um': heightUm,
      if (gapUm != null) 'gap_um': gapUm,
      if (speed != null) 'speed': speed,
      if (density != null) 'density': density,
      if (direction != null) 'direction': direction,
      if (offsetXDots != null) 'offset_x_dots': offsetXDots,
      if (offsetYDots != null) 'offset_y_dots': offsetYDots,
      if (calibratedAt != null) 'calibrated_at': calibratedAt,
      if (stockPresetId != null) 'stock_preset_id': stockPresetId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrinterProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? printerId,
    Value<String>? name,
    Value<String>? media,
    Value<int>? widthUm,
    Value<int>? heightUm,
    Value<int>? gapUm,
    Value<int>? speed,
    Value<int>? density,
    Value<String>? direction,
    Value<int>? offsetXDots,
    Value<int>? offsetYDots,
    Value<DateTime?>? calibratedAt,
    Value<String?>? stockPresetId,
    Value<int>? rowid,
  }) {
    return PrinterProfilesCompanion(
      id: id ?? this.id,
      printerId: printerId ?? this.printerId,
      name: name ?? this.name,
      media: media ?? this.media,
      widthUm: widthUm ?? this.widthUm,
      heightUm: heightUm ?? this.heightUm,
      gapUm: gapUm ?? this.gapUm,
      speed: speed ?? this.speed,
      density: density ?? this.density,
      direction: direction ?? this.direction,
      offsetXDots: offsetXDots ?? this.offsetXDots,
      offsetYDots: offsetYDots ?? this.offsetYDots,
      calibratedAt: calibratedAt ?? this.calibratedAt,
      stockPresetId: stockPresetId ?? this.stockPresetId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (printerId.present) {
      map['printer_id'] = Variable<String>(printerId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (media.present) {
      map['media'] = Variable<String>(media.value);
    }
    if (widthUm.present) {
      map['width_um'] = Variable<int>(widthUm.value);
    }
    if (heightUm.present) {
      map['height_um'] = Variable<int>(heightUm.value);
    }
    if (gapUm.present) {
      map['gap_um'] = Variable<int>(gapUm.value);
    }
    if (speed.present) {
      map['speed'] = Variable<int>(speed.value);
    }
    if (density.present) {
      map['density'] = Variable<int>(density.value);
    }
    if (direction.present) {
      map['direction'] = Variable<String>(direction.value);
    }
    if (offsetXDots.present) {
      map['offset_x_dots'] = Variable<int>(offsetXDots.value);
    }
    if (offsetYDots.present) {
      map['offset_y_dots'] = Variable<int>(offsetYDots.value);
    }
    if (calibratedAt.present) {
      map['calibrated_at'] = Variable<DateTime>(calibratedAt.value);
    }
    if (stockPresetId.present) {
      map['stock_preset_id'] = Variable<String>(stockPresetId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrinterProfilesCompanion(')
          ..write('id: $id, ')
          ..write('printerId: $printerId, ')
          ..write('name: $name, ')
          ..write('media: $media, ')
          ..write('widthUm: $widthUm, ')
          ..write('heightUm: $heightUm, ')
          ..write('gapUm: $gapUm, ')
          ..write('speed: $speed, ')
          ..write('density: $density, ')
          ..write('direction: $direction, ')
          ..write('offsetXDots: $offsetXDots, ')
          ..write('offsetYDots: $offsetYDots, ')
          ..write('calibratedAt: $calibratedAt, ')
          ..write('stockPresetId: $stockPresetId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DataSourcesTable extends DataSources
    with TableInfo<$DataSourcesTable, DataSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DataSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _configJsonMeta = const VerificationMeta(
    'configJson',
  );
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
    'config_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _columnMapJsonMeta = const VerificationMeta(
    'columnMapJson',
  );
  @override
  late final GeneratedColumn<String> columnMapJson = GeneratedColumn<String>(
    'column_map_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _importedAtMeta = const VerificationMeta(
    'importedAt',
  );
  @override
  late final GeneratedColumn<DateTime> importedAt = GeneratedColumn<DateTime>(
    'imported_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    type,
    configJson,
    columnMapJson,
    importedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'data_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('config_json')) {
      context.handle(
        _configJsonMeta,
        configJson.isAcceptableOrUnknown(data['config_json']!, _configJsonMeta),
      );
    }
    if (data.containsKey('column_map_json')) {
      context.handle(
        _columnMapJsonMeta,
        columnMapJson.isAcceptableOrUnknown(
          data['column_map_json']!,
          _columnMapJsonMeta,
        ),
      );
    }
    if (data.containsKey('imported_at')) {
      context.handle(
        _importedAtMeta,
        importedAt.isAcceptableOrUnknown(data['imported_at']!, _importedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DataSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataSource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      configJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}config_json'],
      )!,
      columnMapJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}column_map_json'],
      )!,
      importedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}imported_at'],
      ),
    );
  }

  @override
  $DataSourcesTable createAlias(String alias) {
    return $DataSourcesTable(attachedDatabase, alias);
  }
}

class DataSource extends DataClass implements Insertable<DataSource> {
  final String id;
  final String name;

  /// `csv` | `xlsx` | `json` | `manual` | `local` | `fatoora`.
  final String type;
  final String configJson;
  final String columnMapJson;
  final DateTime? importedAt;
  const DataSource({
    required this.id,
    required this.name,
    required this.type,
    required this.configJson,
    required this.columnMapJson,
    this.importedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['config_json'] = Variable<String>(configJson);
    map['column_map_json'] = Variable<String>(columnMapJson);
    if (!nullToAbsent || importedAt != null) {
      map['imported_at'] = Variable<DateTime>(importedAt);
    }
    return map;
  }

  DataSourcesCompanion toCompanion(bool nullToAbsent) {
    return DataSourcesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      configJson: Value(configJson),
      columnMapJson: Value(columnMapJson),
      importedAt: importedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(importedAt),
    );
  }

  factory DataSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataSource(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      configJson: serializer.fromJson<String>(json['configJson']),
      columnMapJson: serializer.fromJson<String>(json['columnMapJson']),
      importedAt: serializer.fromJson<DateTime?>(json['importedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'configJson': serializer.toJson<String>(configJson),
      'columnMapJson': serializer.toJson<String>(columnMapJson),
      'importedAt': serializer.toJson<DateTime?>(importedAt),
    };
  }

  DataSource copyWith({
    String? id,
    String? name,
    String? type,
    String? configJson,
    String? columnMapJson,
    Value<DateTime?> importedAt = const Value.absent(),
  }) => DataSource(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    configJson: configJson ?? this.configJson,
    columnMapJson: columnMapJson ?? this.columnMapJson,
    importedAt: importedAt.present ? importedAt.value : this.importedAt,
  );
  DataSource copyWithCompanion(DataSourcesCompanion data) {
    return DataSource(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      configJson: data.configJson.present
          ? data.configJson.value
          : this.configJson,
      columnMapJson: data.columnMapJson.present
          ? data.columnMapJson.value
          : this.columnMapJson,
      importedAt: data.importedAt.present
          ? data.importedAt.value
          : this.importedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataSource(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('configJson: $configJson, ')
          ..write('columnMapJson: $columnMapJson, ')
          ..write('importedAt: $importedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, type, configJson, columnMapJson, importedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataSource &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.configJson == this.configJson &&
          other.columnMapJson == this.columnMapJson &&
          other.importedAt == this.importedAt);
}

class DataSourcesCompanion extends UpdateCompanion<DataSource> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> configJson;
  final Value<String> columnMapJson;
  final Value<DateTime?> importedAt;
  final Value<int> rowid;
  const DataSourcesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.configJson = const Value.absent(),
    this.columnMapJson = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DataSourcesCompanion.insert({
    required String id,
    required String name,
    required String type,
    this.configJson = const Value.absent(),
    this.columnMapJson = const Value.absent(),
    this.importedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       type = Value(type);
  static Insertable<DataSource> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? configJson,
    Expression<String>? columnMapJson,
    Expression<DateTime>? importedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (configJson != null) 'config_json': configJson,
      if (columnMapJson != null) 'column_map_json': columnMapJson,
      if (importedAt != null) 'imported_at': importedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DataSourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? type,
    Value<String>? configJson,
    Value<String>? columnMapJson,
    Value<DateTime?>? importedAt,
    Value<int>? rowid,
  }) {
    return DataSourcesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      configJson: configJson ?? this.configJson,
      columnMapJson: columnMapJson ?? this.columnMapJson,
      importedAt: importedAt ?? this.importedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (columnMapJson.present) {
      map['column_map_json'] = Variable<String>(columnMapJson.value);
    }
    if (importedAt.present) {
      map['imported_at'] = Variable<DateTime>(importedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DataSourcesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('configJson: $configJson, ')
          ..write('columnMapJson: $columnMapJson, ')
          ..write('importedAt: $importedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DataRecordsTable extends DataRecords
    with TableInfo<$DataRecordsTable, DataRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DataRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES data_sources (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _rowNoMeta = const VerificationMeta('rowNo');
  @override
  late final GeneratedColumn<int> rowNo = GeneratedColumn<int>(
    'row_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _validMeta = const VerificationMeta('valid');
  @override
  late final GeneratedColumn<bool> valid = GeneratedColumn<bool>(
    'valid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("valid" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _errorsJsonMeta = const VerificationMeta(
    'errorsJson',
  );
  @override
  late final GeneratedColumn<String> errorsJson = GeneratedColumn<String>(
    'errors_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceId,
    rowNo,
    payloadJson,
    valid,
    errorsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'data_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DataRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('row_no')) {
      context.handle(
        _rowNoMeta,
        rowNo.isAcceptableOrUnknown(data['row_no']!, _rowNoMeta),
      );
    } else if (isInserting) {
      context.missing(_rowNoMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('valid')) {
      context.handle(
        _validMeta,
        valid.isAcceptableOrUnknown(data['valid']!, _validMeta),
      );
    }
    if (data.containsKey('errors_json')) {
      context.handle(
        _errorsJsonMeta,
        errorsJson.isAcceptableOrUnknown(data['errors_json']!, _errorsJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DataRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DataRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      rowNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row_no'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      valid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}valid'],
      )!,
      errorsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}errors_json'],
      )!,
    );
  }

  @override
  $DataRecordsTable createAlias(String alias) {
    return $DataRecordsTable(attachedDatabase, alias);
  }
}

class DataRecord extends DataClass implements Insertable<DataRecord> {
  final int id;
  final String sourceId;
  final int rowNo;
  final String payloadJson;
  final bool valid;
  final String errorsJson;
  const DataRecord({
    required this.id,
    required this.sourceId,
    required this.rowNo,
    required this.payloadJson,
    required this.valid,
    required this.errorsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_id'] = Variable<String>(sourceId);
    map['row_no'] = Variable<int>(rowNo);
    map['payload_json'] = Variable<String>(payloadJson);
    map['valid'] = Variable<bool>(valid);
    map['errors_json'] = Variable<String>(errorsJson);
    return map;
  }

  DataRecordsCompanion toCompanion(bool nullToAbsent) {
    return DataRecordsCompanion(
      id: Value(id),
      sourceId: Value(sourceId),
      rowNo: Value(rowNo),
      payloadJson: Value(payloadJson),
      valid: Value(valid),
      errorsJson: Value(errorsJson),
    );
  }

  factory DataRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DataRecord(
      id: serializer.fromJson<int>(json['id']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      rowNo: serializer.fromJson<int>(json['rowNo']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      valid: serializer.fromJson<bool>(json['valid']),
      errorsJson: serializer.fromJson<String>(json['errorsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceId': serializer.toJson<String>(sourceId),
      'rowNo': serializer.toJson<int>(rowNo),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'valid': serializer.toJson<bool>(valid),
      'errorsJson': serializer.toJson<String>(errorsJson),
    };
  }

  DataRecord copyWith({
    int? id,
    String? sourceId,
    int? rowNo,
    String? payloadJson,
    bool? valid,
    String? errorsJson,
  }) => DataRecord(
    id: id ?? this.id,
    sourceId: sourceId ?? this.sourceId,
    rowNo: rowNo ?? this.rowNo,
    payloadJson: payloadJson ?? this.payloadJson,
    valid: valid ?? this.valid,
    errorsJson: errorsJson ?? this.errorsJson,
  );
  DataRecord copyWithCompanion(DataRecordsCompanion data) {
    return DataRecord(
      id: data.id.present ? data.id.value : this.id,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      rowNo: data.rowNo.present ? data.rowNo.value : this.rowNo,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      valid: data.valid.present ? data.valid.value : this.valid,
      errorsJson: data.errorsJson.present
          ? data.errorsJson.value
          : this.errorsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DataRecord(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('rowNo: $rowNo, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('valid: $valid, ')
          ..write('errorsJson: $errorsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sourceId, rowNo, payloadJson, valid, errorsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DataRecord &&
          other.id == this.id &&
          other.sourceId == this.sourceId &&
          other.rowNo == this.rowNo &&
          other.payloadJson == this.payloadJson &&
          other.valid == this.valid &&
          other.errorsJson == this.errorsJson);
}

class DataRecordsCompanion extends UpdateCompanion<DataRecord> {
  final Value<int> id;
  final Value<String> sourceId;
  final Value<int> rowNo;
  final Value<String> payloadJson;
  final Value<bool> valid;
  final Value<String> errorsJson;
  const DataRecordsCompanion({
    this.id = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.rowNo = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.valid = const Value.absent(),
    this.errorsJson = const Value.absent(),
  });
  DataRecordsCompanion.insert({
    this.id = const Value.absent(),
    required String sourceId,
    required int rowNo,
    required String payloadJson,
    this.valid = const Value.absent(),
    this.errorsJson = const Value.absent(),
  }) : sourceId = Value(sourceId),
       rowNo = Value(rowNo),
       payloadJson = Value(payloadJson);
  static Insertable<DataRecord> custom({
    Expression<int>? id,
    Expression<String>? sourceId,
    Expression<int>? rowNo,
    Expression<String>? payloadJson,
    Expression<bool>? valid,
    Expression<String>? errorsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceId != null) 'source_id': sourceId,
      if (rowNo != null) 'row_no': rowNo,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (valid != null) 'valid': valid,
      if (errorsJson != null) 'errors_json': errorsJson,
    });
  }

  DataRecordsCompanion copyWith({
    Value<int>? id,
    Value<String>? sourceId,
    Value<int>? rowNo,
    Value<String>? payloadJson,
    Value<bool>? valid,
    Value<String>? errorsJson,
  }) {
    return DataRecordsCompanion(
      id: id ?? this.id,
      sourceId: sourceId ?? this.sourceId,
      rowNo: rowNo ?? this.rowNo,
      payloadJson: payloadJson ?? this.payloadJson,
      valid: valid ?? this.valid,
      errorsJson: errorsJson ?? this.errorsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (rowNo.present) {
      map['row_no'] = Variable<int>(rowNo.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (valid.present) {
      map['valid'] = Variable<bool>(valid.value);
    }
    if (errorsJson.present) {
      map['errors_json'] = Variable<String>(errorsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DataRecordsCompanion(')
          ..write('id: $id, ')
          ..write('sourceId: $sourceId, ')
          ..write('rowNo: $rowNo, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('valid: $valid, ')
          ..write('errorsJson: $errorsJson')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skuMeta = const VerificationMeta('sku');
  @override
  late final GeneratedColumn<String> sku = GeneratedColumn<String>(
    'sku',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameArMeta = const VerificationMeta('nameAr');
  @override
  late final GeneratedColumn<String> nameAr = GeneratedColumn<String>(
    'name_ar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMinorMeta = const VerificationMeta(
    'priceMinor',
  );
  @override
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 3,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _externalRefMeta = const VerificationMeta(
    'externalRef',
  );
  @override
  late final GeneratedColumn<String> externalRef = GeneratedColumn<String>(
    'external_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryDaysMeta = const VerificationMeta(
    'expiryDays',
  );
  @override
  late final GeneratedColumn<int> expiryDays = GeneratedColumn<int>(
    'expiry_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
  static const VerificationMeta _imageAssetIdMeta = const VerificationMeta(
    'imageAssetId',
  );
  @override
  late final GeneratedColumn<String> imageAssetId = GeneratedColumn<String>(
    'image_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultTemplateIdMeta = const VerificationMeta(
    'defaultTemplateId',
  );
  @override
  late final GeneratedColumn<String> defaultTemplateId =
      GeneratedColumn<String>(
        'default_template_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sku,
    nameAr,
    nameEn,
    priceMinor,
    currency,
    unit,
    barcode,
    source,
    externalRef,
    expiryDays,
    notes,
    imageAssetId,
    updatedAt,
    defaultTemplateId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sku')) {
      context.handle(
        _skuMeta,
        sku.isAcceptableOrUnknown(data['sku']!, _skuMeta),
      );
    } else if (isInserting) {
      context.missing(_skuMeta);
    }
    if (data.containsKey('name_ar')) {
      context.handle(
        _nameArMeta,
        nameAr.isAcceptableOrUnknown(data['name_ar']!, _nameArMeta),
      );
    } else if (isInserting) {
      context.missing(_nameArMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    }
    if (data.containsKey('price_minor')) {
      context.handle(
        _priceMinorMeta,
        priceMinor.isAcceptableOrUnknown(data['price_minor']!, _priceMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('external_ref')) {
      context.handle(
        _externalRefMeta,
        externalRef.isAcceptableOrUnknown(
          data['external_ref']!,
          _externalRefMeta,
        ),
      );
    }
    if (data.containsKey('expiry_days')) {
      context.handle(
        _expiryDaysMeta,
        expiryDays.isAcceptableOrUnknown(data['expiry_days']!, _expiryDaysMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('image_asset_id')) {
      context.handle(
        _imageAssetIdMeta,
        imageAssetId.isAcceptableOrUnknown(
          data['image_asset_id']!,
          _imageAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('default_template_id')) {
      context.handle(
        _defaultTemplateIdMeta,
        defaultTemplateId.isAcceptableOrUnknown(
          data['default_template_id']!,
          _defaultTemplateIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sku: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sku'],
      )!,
      nameAr: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_ar'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      ),
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      externalRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_ref'],
      ),
      expiryDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expiry_days'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      imageAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_asset_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      defaultTemplateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_template_id'],
      ),
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final String sku;
  final String nameAr;
  final String? nameEn;
  final int priceMinor;
  final String currency;
  final String? unit;
  final String? barcode;
  final String source;
  final String? externalRef;

  /// Schema v4 (0.4.0 product library): shelf life in days, free notes, an
  /// optional picture (content-addressed asset id) and timestamps.
  final int? expiryDays;
  final String? notes;
  final String? imageAssetId;
  final DateTime? updatedAt;

  /// Schema v5 (0.5.0): built-in template (catalog or gallery id) used when
  /// printing this product from the library.
  final String? defaultTemplateId;
  const Product({
    required this.id,
    required this.sku,
    required this.nameAr,
    this.nameEn,
    required this.priceMinor,
    required this.currency,
    this.unit,
    this.barcode,
    required this.source,
    this.externalRef,
    this.expiryDays,
    this.notes,
    this.imageAssetId,
    this.updatedAt,
    this.defaultTemplateId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sku'] = Variable<String>(sku);
    map['name_ar'] = Variable<String>(nameAr);
    if (!nullToAbsent || nameEn != null) {
      map['name_en'] = Variable<String>(nameEn);
    }
    map['price_minor'] = Variable<int>(priceMinor);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || unit != null) {
      map['unit'] = Variable<String>(unit);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || externalRef != null) {
      map['external_ref'] = Variable<String>(externalRef);
    }
    if (!nullToAbsent || expiryDays != null) {
      map['expiry_days'] = Variable<int>(expiryDays);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || imageAssetId != null) {
      map['image_asset_id'] = Variable<String>(imageAssetId);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || defaultTemplateId != null) {
      map['default_template_id'] = Variable<String>(defaultTemplateId);
    }
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      sku: Value(sku),
      nameAr: Value(nameAr),
      nameEn: nameEn == null && nullToAbsent
          ? const Value.absent()
          : Value(nameEn),
      priceMinor: Value(priceMinor),
      currency: Value(currency),
      unit: unit == null && nullToAbsent ? const Value.absent() : Value(unit),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      source: Value(source),
      externalRef: externalRef == null && nullToAbsent
          ? const Value.absent()
          : Value(externalRef),
      expiryDays: expiryDays == null && nullToAbsent
          ? const Value.absent()
          : Value(expiryDays),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      imageAssetId: imageAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(imageAssetId),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      defaultTemplateId: defaultTemplateId == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultTemplateId),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      sku: serializer.fromJson<String>(json['sku']),
      nameAr: serializer.fromJson<String>(json['nameAr']),
      nameEn: serializer.fromJson<String?>(json['nameEn']),
      priceMinor: serializer.fromJson<int>(json['priceMinor']),
      currency: serializer.fromJson<String>(json['currency']),
      unit: serializer.fromJson<String?>(json['unit']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      source: serializer.fromJson<String>(json['source']),
      externalRef: serializer.fromJson<String?>(json['externalRef']),
      expiryDays: serializer.fromJson<int?>(json['expiryDays']),
      notes: serializer.fromJson<String?>(json['notes']),
      imageAssetId: serializer.fromJson<String?>(json['imageAssetId']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      defaultTemplateId: serializer.fromJson<String?>(
        json['defaultTemplateId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sku': serializer.toJson<String>(sku),
      'nameAr': serializer.toJson<String>(nameAr),
      'nameEn': serializer.toJson<String?>(nameEn),
      'priceMinor': serializer.toJson<int>(priceMinor),
      'currency': serializer.toJson<String>(currency),
      'unit': serializer.toJson<String?>(unit),
      'barcode': serializer.toJson<String?>(barcode),
      'source': serializer.toJson<String>(source),
      'externalRef': serializer.toJson<String?>(externalRef),
      'expiryDays': serializer.toJson<int?>(expiryDays),
      'notes': serializer.toJson<String?>(notes),
      'imageAssetId': serializer.toJson<String?>(imageAssetId),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'defaultTemplateId': serializer.toJson<String?>(defaultTemplateId),
    };
  }

  Product copyWith({
    String? id,
    String? sku,
    String? nameAr,
    Value<String?> nameEn = const Value.absent(),
    int? priceMinor,
    String? currency,
    Value<String?> unit = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    String? source,
    Value<String?> externalRef = const Value.absent(),
    Value<int?> expiryDays = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    Value<String?> imageAssetId = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<String?> defaultTemplateId = const Value.absent(),
  }) => Product(
    id: id ?? this.id,
    sku: sku ?? this.sku,
    nameAr: nameAr ?? this.nameAr,
    nameEn: nameEn.present ? nameEn.value : this.nameEn,
    priceMinor: priceMinor ?? this.priceMinor,
    currency: currency ?? this.currency,
    unit: unit.present ? unit.value : this.unit,
    barcode: barcode.present ? barcode.value : this.barcode,
    source: source ?? this.source,
    externalRef: externalRef.present ? externalRef.value : this.externalRef,
    expiryDays: expiryDays.present ? expiryDays.value : this.expiryDays,
    notes: notes.present ? notes.value : this.notes,
    imageAssetId: imageAssetId.present ? imageAssetId.value : this.imageAssetId,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    defaultTemplateId: defaultTemplateId.present
        ? defaultTemplateId.value
        : this.defaultTemplateId,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      sku: data.sku.present ? data.sku.value : this.sku,
      nameAr: data.nameAr.present ? data.nameAr.value : this.nameAr,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      unit: data.unit.present ? data.unit.value : this.unit,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      source: data.source.present ? data.source.value : this.source,
      externalRef: data.externalRef.present
          ? data.externalRef.value
          : this.externalRef,
      expiryDays: data.expiryDays.present
          ? data.expiryDays.value
          : this.expiryDays,
      notes: data.notes.present ? data.notes.value : this.notes,
      imageAssetId: data.imageAssetId.present
          ? data.imageAssetId.value
          : this.imageAssetId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      defaultTemplateId: data.defaultTemplateId.present
          ? data.defaultTemplateId.value
          : this.defaultTemplateId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('sku: $sku, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameEn: $nameEn, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currency: $currency, ')
          ..write('unit: $unit, ')
          ..write('barcode: $barcode, ')
          ..write('source: $source, ')
          ..write('externalRef: $externalRef, ')
          ..write('expiryDays: $expiryDays, ')
          ..write('notes: $notes, ')
          ..write('imageAssetId: $imageAssetId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('defaultTemplateId: $defaultTemplateId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sku,
    nameAr,
    nameEn,
    priceMinor,
    currency,
    unit,
    barcode,
    source,
    externalRef,
    expiryDays,
    notes,
    imageAssetId,
    updatedAt,
    defaultTemplateId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.sku == this.sku &&
          other.nameAr == this.nameAr &&
          other.nameEn == this.nameEn &&
          other.priceMinor == this.priceMinor &&
          other.currency == this.currency &&
          other.unit == this.unit &&
          other.barcode == this.barcode &&
          other.source == this.source &&
          other.externalRef == this.externalRef &&
          other.expiryDays == this.expiryDays &&
          other.notes == this.notes &&
          other.imageAssetId == this.imageAssetId &&
          other.updatedAt == this.updatedAt &&
          other.defaultTemplateId == this.defaultTemplateId);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<String> sku;
  final Value<String> nameAr;
  final Value<String?> nameEn;
  final Value<int> priceMinor;
  final Value<String> currency;
  final Value<String?> unit;
  final Value<String?> barcode;
  final Value<String> source;
  final Value<String?> externalRef;
  final Value<int?> expiryDays;
  final Value<String?> notes;
  final Value<String?> imageAssetId;
  final Value<DateTime?> updatedAt;
  final Value<String?> defaultTemplateId;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.sku = const Value.absent(),
    this.nameAr = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.unit = const Value.absent(),
    this.barcode = const Value.absent(),
    this.source = const Value.absent(),
    this.externalRef = const Value.absent(),
    this.expiryDays = const Value.absent(),
    this.notes = const Value.absent(),
    this.imageAssetId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.defaultTemplateId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required String sku,
    required String nameAr,
    this.nameEn = const Value.absent(),
    required int priceMinor,
    required String currency,
    this.unit = const Value.absent(),
    this.barcode = const Value.absent(),
    this.source = const Value.absent(),
    this.externalRef = const Value.absent(),
    this.expiryDays = const Value.absent(),
    this.notes = const Value.absent(),
    this.imageAssetId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.defaultTemplateId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sku = Value(sku),
       nameAr = Value(nameAr),
       priceMinor = Value(priceMinor),
       currency = Value(currency);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? sku,
    Expression<String>? nameAr,
    Expression<String>? nameEn,
    Expression<int>? priceMinor,
    Expression<String>? currency,
    Expression<String>? unit,
    Expression<String>? barcode,
    Expression<String>? source,
    Expression<String>? externalRef,
    Expression<int>? expiryDays,
    Expression<String>? notes,
    Expression<String>? imageAssetId,
    Expression<DateTime>? updatedAt,
    Expression<String>? defaultTemplateId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sku != null) 'sku': sku,
      if (nameAr != null) 'name_ar': nameAr,
      if (nameEn != null) 'name_en': nameEn,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (currency != null) 'currency': currency,
      if (unit != null) 'unit': unit,
      if (barcode != null) 'barcode': barcode,
      if (source != null) 'source': source,
      if (externalRef != null) 'external_ref': externalRef,
      if (expiryDays != null) 'expiry_days': expiryDays,
      if (notes != null) 'notes': notes,
      if (imageAssetId != null) 'image_asset_id': imageAssetId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (defaultTemplateId != null) 'default_template_id': defaultTemplateId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<String>? sku,
    Value<String>? nameAr,
    Value<String?>? nameEn,
    Value<int>? priceMinor,
    Value<String>? currency,
    Value<String?>? unit,
    Value<String?>? barcode,
    Value<String>? source,
    Value<String?>? externalRef,
    Value<int?>? expiryDays,
    Value<String?>? notes,
    Value<String?>? imageAssetId,
    Value<DateTime?>? updatedAt,
    Value<String?>? defaultTemplateId,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      priceMinor: priceMinor ?? this.priceMinor,
      currency: currency ?? this.currency,
      unit: unit ?? this.unit,
      barcode: barcode ?? this.barcode,
      source: source ?? this.source,
      externalRef: externalRef ?? this.externalRef,
      expiryDays: expiryDays ?? this.expiryDays,
      notes: notes ?? this.notes,
      imageAssetId: imageAssetId ?? this.imageAssetId,
      updatedAt: updatedAt ?? this.updatedAt,
      defaultTemplateId: defaultTemplateId ?? this.defaultTemplateId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sku.present) {
      map['sku'] = Variable<String>(sku.value);
    }
    if (nameAr.present) {
      map['name_ar'] = Variable<String>(nameAr.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (externalRef.present) {
      map['external_ref'] = Variable<String>(externalRef.value);
    }
    if (expiryDays.present) {
      map['expiry_days'] = Variable<int>(expiryDays.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (imageAssetId.present) {
      map['image_asset_id'] = Variable<String>(imageAssetId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (defaultTemplateId.present) {
      map['default_template_id'] = Variable<String>(defaultTemplateId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('sku: $sku, ')
          ..write('nameAr: $nameAr, ')
          ..write('nameEn: $nameEn, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currency: $currency, ')
          ..write('unit: $unit, ')
          ..write('barcode: $barcode, ')
          ..write('source: $source, ')
          ..write('externalRef: $externalRef, ')
          ..write('expiryDays: $expiryDays, ')
          ..write('notes: $notes, ')
          ..write('imageAssetId: $imageAssetId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('defaultTemplateId: $defaultTemplateId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductBatchesTable extends ProductBatches
    with TableInfo<$ProductBatchesTable, ProductBatche> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductBatchesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _batchNoMeta = const VerificationMeta(
    'batchNo',
  );
  @override
  late final GeneratedColumn<String> batchNo = GeneratedColumn<String>(
    'batch_no',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expiryMeta = const VerificationMeta('expiry');
  @override
  late final GeneratedColumn<DateTime> expiry = GeneratedColumn<DateTime>(
    'expiry',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    batchNo,
    expiry,
    quantity,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_batches';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductBatche> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('batch_no')) {
      context.handle(
        _batchNoMeta,
        batchNo.isAcceptableOrUnknown(data['batch_no']!, _batchNoMeta),
      );
    }
    if (data.containsKey('expiry')) {
      context.handle(
        _expiryMeta,
        expiry.isAcceptableOrUnknown(data['expiry']!, _expiryMeta),
      );
    } else if (isInserting) {
      context.missing(_expiryMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductBatche map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductBatche(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      batchNo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}batch_no'],
      ),
      expiry: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expiry'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProductBatchesTable createAlias(String alias) {
    return $ProductBatchesTable(attachedDatabase, alias);
  }
}

class ProductBatche extends DataClass implements Insertable<ProductBatche> {
  final String id;
  final String productId;
  final String? batchNo;
  final DateTime expiry;
  final int? quantity;
  final DateTime createdAt;
  const ProductBatche({
    required this.id,
    required this.productId,
    this.batchNo,
    required this.expiry,
    this.quantity,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    if (!nullToAbsent || batchNo != null) {
      map['batch_no'] = Variable<String>(batchNo);
    }
    map['expiry'] = Variable<DateTime>(expiry);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<int>(quantity);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProductBatchesCompanion toCompanion(bool nullToAbsent) {
    return ProductBatchesCompanion(
      id: Value(id),
      productId: Value(productId),
      batchNo: batchNo == null && nullToAbsent
          ? const Value.absent()
          : Value(batchNo),
      expiry: Value(expiry),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      createdAt: Value(createdAt),
    );
  }

  factory ProductBatche.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductBatche(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      batchNo: serializer.fromJson<String?>(json['batchNo']),
      expiry: serializer.fromJson<DateTime>(json['expiry']),
      quantity: serializer.fromJson<int?>(json['quantity']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'batchNo': serializer.toJson<String?>(batchNo),
      'expiry': serializer.toJson<DateTime>(expiry),
      'quantity': serializer.toJson<int?>(quantity),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ProductBatche copyWith({
    String? id,
    String? productId,
    Value<String?> batchNo = const Value.absent(),
    DateTime? expiry,
    Value<int?> quantity = const Value.absent(),
    DateTime? createdAt,
  }) => ProductBatche(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    batchNo: batchNo.present ? batchNo.value : this.batchNo,
    expiry: expiry ?? this.expiry,
    quantity: quantity.present ? quantity.value : this.quantity,
    createdAt: createdAt ?? this.createdAt,
  );
  ProductBatche copyWithCompanion(ProductBatchesCompanion data) {
    return ProductBatche(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      batchNo: data.batchNo.present ? data.batchNo.value : this.batchNo,
      expiry: data.expiry.present ? data.expiry.value : this.expiry,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductBatche(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('batchNo: $batchNo, ')
          ..write('expiry: $expiry, ')
          ..write('quantity: $quantity, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, productId, batchNo, expiry, quantity, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductBatche &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.batchNo == this.batchNo &&
          other.expiry == this.expiry &&
          other.quantity == this.quantity &&
          other.createdAt == this.createdAt);
}

class ProductBatchesCompanion extends UpdateCompanion<ProductBatche> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String?> batchNo;
  final Value<DateTime> expiry;
  final Value<int?> quantity;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ProductBatchesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.batchNo = const Value.absent(),
    this.expiry = const Value.absent(),
    this.quantity = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductBatchesCompanion.insert({
    required String id,
    required String productId,
    this.batchNo = const Value.absent(),
    required DateTime expiry,
    this.quantity = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       expiry = Value(expiry),
       createdAt = Value(createdAt);
  static Insertable<ProductBatche> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? batchNo,
    Expression<DateTime>? expiry,
    Expression<int>? quantity,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (batchNo != null) 'batch_no': batchNo,
      if (expiry != null) 'expiry': expiry,
      if (quantity != null) 'quantity': quantity,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductBatchesCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String?>? batchNo,
    Value<DateTime>? expiry,
    Value<int?>? quantity,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ProductBatchesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      batchNo: batchNo ?? this.batchNo,
      expiry: expiry ?? this.expiry,
      quantity: quantity ?? this.quantity,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (batchNo.present) {
      map['batch_no'] = Variable<String>(batchNo.value);
    }
    if (expiry.present) {
      map['expiry'] = Variable<DateTime>(expiry.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductBatchesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('batchNo: $batchNo, ')
          ..write('expiry: $expiry, ')
          ..write('quantity: $quantity, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrintJobsTable extends PrintJobs
    with TableInfo<$PrintJobsTable, PrintJob> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrintJobsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _designIdMeta = const VerificationMeta(
    'designId',
  );
  @override
  late final GeneratedColumn<String> designId = GeneratedColumn<String>(
    'design_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES designs (id)',
    ),
  );
  static const VerificationMeta _revisionNoMeta = const VerificationMeta(
    'revisionNo',
  );
  @override
  late final GeneratedColumn<int> revisionNo = GeneratedColumn<int>(
    'revision_no',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _printerIdMeta = const VerificationMeta(
    'printerId',
  );
  @override
  late final GeneratedColumn<String> printerId = GeneratedColumn<String>(
    'printer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES printers (id)',
    ),
  );
  static const VerificationMeta _profileSnapshotJsonMeta =
      const VerificationMeta('profileSnapshotJson');
  @override
  late final GeneratedColumn<String> profileSnapshotJson =
      GeneratedColumn<String>(
        'profile_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES data_sources (id)',
    ),
  );
  static const VerificationMeta _recordCountMeta = const VerificationMeta(
    'recordCount',
  );
  @override
  late final GeneratedColumn<int> recordCount = GeneratedColumn<int>(
    'record_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _copiesMeta = const VerificationMeta('copies');
  @override
  late final GeneratedColumn<int> copies = GeneratedColumn<int>(
    'copies',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pathUsedMeta = const VerificationMeta(
    'pathUsed',
  );
  @override
  late final GeneratedColumn<String> pathUsed = GeneratedColumn<String>(
    'path_used',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payloadSha256Meta = const VerificationMeta(
    'payloadSha256',
  );
  @override
  late final GeneratedColumn<String> payloadSha256 = GeneratedColumn<String>(
    'payload_sha256',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    designId,
    revisionNo,
    printerId,
    profileSnapshotJson,
    sourceId,
    recordCount,
    copies,
    pathUsed,
    payloadSha256,
    status,
    error,
    createdAt,
    finishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'print_jobs';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrintJob> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('design_id')) {
      context.handle(
        _designIdMeta,
        designId.isAcceptableOrUnknown(data['design_id']!, _designIdMeta),
      );
    } else if (isInserting) {
      context.missing(_designIdMeta);
    }
    if (data.containsKey('revision_no')) {
      context.handle(
        _revisionNoMeta,
        revisionNo.isAcceptableOrUnknown(data['revision_no']!, _revisionNoMeta),
      );
    } else if (isInserting) {
      context.missing(_revisionNoMeta);
    }
    if (data.containsKey('printer_id')) {
      context.handle(
        _printerIdMeta,
        printerId.isAcceptableOrUnknown(data['printer_id']!, _printerIdMeta),
      );
    }
    if (data.containsKey('profile_snapshot_json')) {
      context.handle(
        _profileSnapshotJsonMeta,
        profileSnapshotJson.isAcceptableOrUnknown(
          data['profile_snapshot_json']!,
          _profileSnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_profileSnapshotJsonMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('record_count')) {
      context.handle(
        _recordCountMeta,
        recordCount.isAcceptableOrUnknown(
          data['record_count']!,
          _recordCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recordCountMeta);
    }
    if (data.containsKey('copies')) {
      context.handle(
        _copiesMeta,
        copies.isAcceptableOrUnknown(data['copies']!, _copiesMeta),
      );
    } else if (isInserting) {
      context.missing(_copiesMeta);
    }
    if (data.containsKey('path_used')) {
      context.handle(
        _pathUsedMeta,
        pathUsed.isAcceptableOrUnknown(data['path_used']!, _pathUsedMeta),
      );
    }
    if (data.containsKey('payload_sha256')) {
      context.handle(
        _payloadSha256Meta,
        payloadSha256.isAcceptableOrUnknown(
          data['payload_sha256']!,
          _payloadSha256Meta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrintJob map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrintJob(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      designId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}design_id'],
      )!,
      revisionNo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_no'],
      )!,
      printerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}printer_id'],
      ),
      profileSnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_snapshot_json'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      ),
      recordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}record_count'],
      )!,
      copies: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}copies'],
      )!,
      pathUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path_used'],
      ),
      payloadSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_sha256'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
    );
  }

  @override
  $PrintJobsTable createAlias(String alias) {
    return $PrintJobsTable(attachedDatabase, alias);
  }
}

class PrintJob extends DataClass implements Insertable<PrintJob> {
  final String id;
  final String designId;
  final int revisionNo;
  final String? printerId;
  final String profileSnapshotJson;
  final String? sourceId;
  final int recordCount;
  final int copies;

  /// `native` | `hybrid` | `raster`.
  final String? pathUsed;
  final String? payloadSha256;
  final String status;
  final String? error;
  final DateTime createdAt;
  final DateTime? finishedAt;
  const PrintJob({
    required this.id,
    required this.designId,
    required this.revisionNo,
    this.printerId,
    required this.profileSnapshotJson,
    this.sourceId,
    required this.recordCount,
    required this.copies,
    this.pathUsed,
    this.payloadSha256,
    required this.status,
    this.error,
    required this.createdAt,
    this.finishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['design_id'] = Variable<String>(designId);
    map['revision_no'] = Variable<int>(revisionNo);
    if (!nullToAbsent || printerId != null) {
      map['printer_id'] = Variable<String>(printerId);
    }
    map['profile_snapshot_json'] = Variable<String>(profileSnapshotJson);
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<String>(sourceId);
    }
    map['record_count'] = Variable<int>(recordCount);
    map['copies'] = Variable<int>(copies);
    if (!nullToAbsent || pathUsed != null) {
      map['path_used'] = Variable<String>(pathUsed);
    }
    if (!nullToAbsent || payloadSha256 != null) {
      map['payload_sha256'] = Variable<String>(payloadSha256);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    return map;
  }

  PrintJobsCompanion toCompanion(bool nullToAbsent) {
    return PrintJobsCompanion(
      id: Value(id),
      designId: Value(designId),
      revisionNo: Value(revisionNo),
      printerId: printerId == null && nullToAbsent
          ? const Value.absent()
          : Value(printerId),
      profileSnapshotJson: Value(profileSnapshotJson),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      recordCount: Value(recordCount),
      copies: Value(copies),
      pathUsed: pathUsed == null && nullToAbsent
          ? const Value.absent()
          : Value(pathUsed),
      payloadSha256: payloadSha256 == null && nullToAbsent
          ? const Value.absent()
          : Value(payloadSha256),
      status: Value(status),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
      createdAt: Value(createdAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
    );
  }

  factory PrintJob.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrintJob(
      id: serializer.fromJson<String>(json['id']),
      designId: serializer.fromJson<String>(json['designId']),
      revisionNo: serializer.fromJson<int>(json['revisionNo']),
      printerId: serializer.fromJson<String?>(json['printerId']),
      profileSnapshotJson: serializer.fromJson<String>(
        json['profileSnapshotJson'],
      ),
      sourceId: serializer.fromJson<String?>(json['sourceId']),
      recordCount: serializer.fromJson<int>(json['recordCount']),
      copies: serializer.fromJson<int>(json['copies']),
      pathUsed: serializer.fromJson<String?>(json['pathUsed']),
      payloadSha256: serializer.fromJson<String?>(json['payloadSha256']),
      status: serializer.fromJson<String>(json['status']),
      error: serializer.fromJson<String?>(json['error']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'designId': serializer.toJson<String>(designId),
      'revisionNo': serializer.toJson<int>(revisionNo),
      'printerId': serializer.toJson<String?>(printerId),
      'profileSnapshotJson': serializer.toJson<String>(profileSnapshotJson),
      'sourceId': serializer.toJson<String?>(sourceId),
      'recordCount': serializer.toJson<int>(recordCount),
      'copies': serializer.toJson<int>(copies),
      'pathUsed': serializer.toJson<String?>(pathUsed),
      'payloadSha256': serializer.toJson<String?>(payloadSha256),
      'status': serializer.toJson<String>(status),
      'error': serializer.toJson<String?>(error),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
    };
  }

  PrintJob copyWith({
    String? id,
    String? designId,
    int? revisionNo,
    Value<String?> printerId = const Value.absent(),
    String? profileSnapshotJson,
    Value<String?> sourceId = const Value.absent(),
    int? recordCount,
    int? copies,
    Value<String?> pathUsed = const Value.absent(),
    Value<String?> payloadSha256 = const Value.absent(),
    String? status,
    Value<String?> error = const Value.absent(),
    DateTime? createdAt,
    Value<DateTime?> finishedAt = const Value.absent(),
  }) => PrintJob(
    id: id ?? this.id,
    designId: designId ?? this.designId,
    revisionNo: revisionNo ?? this.revisionNo,
    printerId: printerId.present ? printerId.value : this.printerId,
    profileSnapshotJson: profileSnapshotJson ?? this.profileSnapshotJson,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    recordCount: recordCount ?? this.recordCount,
    copies: copies ?? this.copies,
    pathUsed: pathUsed.present ? pathUsed.value : this.pathUsed,
    payloadSha256: payloadSha256.present
        ? payloadSha256.value
        : this.payloadSha256,
    status: status ?? this.status,
    error: error.present ? error.value : this.error,
    createdAt: createdAt ?? this.createdAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
  );
  PrintJob copyWithCompanion(PrintJobsCompanion data) {
    return PrintJob(
      id: data.id.present ? data.id.value : this.id,
      designId: data.designId.present ? data.designId.value : this.designId,
      revisionNo: data.revisionNo.present
          ? data.revisionNo.value
          : this.revisionNo,
      printerId: data.printerId.present ? data.printerId.value : this.printerId,
      profileSnapshotJson: data.profileSnapshotJson.present
          ? data.profileSnapshotJson.value
          : this.profileSnapshotJson,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      recordCount: data.recordCount.present
          ? data.recordCount.value
          : this.recordCount,
      copies: data.copies.present ? data.copies.value : this.copies,
      pathUsed: data.pathUsed.present ? data.pathUsed.value : this.pathUsed,
      payloadSha256: data.payloadSha256.present
          ? data.payloadSha256.value
          : this.payloadSha256,
      status: data.status.present ? data.status.value : this.status,
      error: data.error.present ? data.error.value : this.error,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrintJob(')
          ..write('id: $id, ')
          ..write('designId: $designId, ')
          ..write('revisionNo: $revisionNo, ')
          ..write('printerId: $printerId, ')
          ..write('profileSnapshotJson: $profileSnapshotJson, ')
          ..write('sourceId: $sourceId, ')
          ..write('recordCount: $recordCount, ')
          ..write('copies: $copies, ')
          ..write('pathUsed: $pathUsed, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    designId,
    revisionNo,
    printerId,
    profileSnapshotJson,
    sourceId,
    recordCount,
    copies,
    pathUsed,
    payloadSha256,
    status,
    error,
    createdAt,
    finishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrintJob &&
          other.id == this.id &&
          other.designId == this.designId &&
          other.revisionNo == this.revisionNo &&
          other.printerId == this.printerId &&
          other.profileSnapshotJson == this.profileSnapshotJson &&
          other.sourceId == this.sourceId &&
          other.recordCount == this.recordCount &&
          other.copies == this.copies &&
          other.pathUsed == this.pathUsed &&
          other.payloadSha256 == this.payloadSha256 &&
          other.status == this.status &&
          other.error == this.error &&
          other.createdAt == this.createdAt &&
          other.finishedAt == this.finishedAt);
}

class PrintJobsCompanion extends UpdateCompanion<PrintJob> {
  final Value<String> id;
  final Value<String> designId;
  final Value<int> revisionNo;
  final Value<String?> printerId;
  final Value<String> profileSnapshotJson;
  final Value<String?> sourceId;
  final Value<int> recordCount;
  final Value<int> copies;
  final Value<String?> pathUsed;
  final Value<String?> payloadSha256;
  final Value<String> status;
  final Value<String?> error;
  final Value<DateTime> createdAt;
  final Value<DateTime?> finishedAt;
  final Value<int> rowid;
  const PrintJobsCompanion({
    this.id = const Value.absent(),
    this.designId = const Value.absent(),
    this.revisionNo = const Value.absent(),
    this.printerId = const Value.absent(),
    this.profileSnapshotJson = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.recordCount = const Value.absent(),
    this.copies = const Value.absent(),
    this.pathUsed = const Value.absent(),
    this.payloadSha256 = const Value.absent(),
    this.status = const Value.absent(),
    this.error = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PrintJobsCompanion.insert({
    required String id,
    required String designId,
    required int revisionNo,
    this.printerId = const Value.absent(),
    required String profileSnapshotJson,
    this.sourceId = const Value.absent(),
    required int recordCount,
    required int copies,
    this.pathUsed = const Value.absent(),
    this.payloadSha256 = const Value.absent(),
    required String status,
    this.error = const Value.absent(),
    required DateTime createdAt,
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       designId = Value(designId),
       revisionNo = Value(revisionNo),
       profileSnapshotJson = Value(profileSnapshotJson),
       recordCount = Value(recordCount),
       copies = Value(copies),
       status = Value(status),
       createdAt = Value(createdAt);
  static Insertable<PrintJob> custom({
    Expression<String>? id,
    Expression<String>? designId,
    Expression<int>? revisionNo,
    Expression<String>? printerId,
    Expression<String>? profileSnapshotJson,
    Expression<String>? sourceId,
    Expression<int>? recordCount,
    Expression<int>? copies,
    Expression<String>? pathUsed,
    Expression<String>? payloadSha256,
    Expression<String>? status,
    Expression<String>? error,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (designId != null) 'design_id': designId,
      if (revisionNo != null) 'revision_no': revisionNo,
      if (printerId != null) 'printer_id': printerId,
      if (profileSnapshotJson != null)
        'profile_snapshot_json': profileSnapshotJson,
      if (sourceId != null) 'source_id': sourceId,
      if (recordCount != null) 'record_count': recordCount,
      if (copies != null) 'copies': copies,
      if (pathUsed != null) 'path_used': pathUsed,
      if (payloadSha256 != null) 'payload_sha256': payloadSha256,
      if (status != null) 'status': status,
      if (error != null) 'error': error,
      if (createdAt != null) 'created_at': createdAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PrintJobsCompanion copyWith({
    Value<String>? id,
    Value<String>? designId,
    Value<int>? revisionNo,
    Value<String?>? printerId,
    Value<String>? profileSnapshotJson,
    Value<String?>? sourceId,
    Value<int>? recordCount,
    Value<int>? copies,
    Value<String?>? pathUsed,
    Value<String?>? payloadSha256,
    Value<String>? status,
    Value<String?>? error,
    Value<DateTime>? createdAt,
    Value<DateTime?>? finishedAt,
    Value<int>? rowid,
  }) {
    return PrintJobsCompanion(
      id: id ?? this.id,
      designId: designId ?? this.designId,
      revisionNo: revisionNo ?? this.revisionNo,
      printerId: printerId ?? this.printerId,
      profileSnapshotJson: profileSnapshotJson ?? this.profileSnapshotJson,
      sourceId: sourceId ?? this.sourceId,
      recordCount: recordCount ?? this.recordCount,
      copies: copies ?? this.copies,
      pathUsed: pathUsed ?? this.pathUsed,
      payloadSha256: payloadSha256 ?? this.payloadSha256,
      status: status ?? this.status,
      error: error ?? this.error,
      createdAt: createdAt ?? this.createdAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (designId.present) {
      map['design_id'] = Variable<String>(designId.value);
    }
    if (revisionNo.present) {
      map['revision_no'] = Variable<int>(revisionNo.value);
    }
    if (printerId.present) {
      map['printer_id'] = Variable<String>(printerId.value);
    }
    if (profileSnapshotJson.present) {
      map['profile_snapshot_json'] = Variable<String>(
        profileSnapshotJson.value,
      );
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (recordCount.present) {
      map['record_count'] = Variable<int>(recordCount.value);
    }
    if (copies.present) {
      map['copies'] = Variable<int>(copies.value);
    }
    if (pathUsed.present) {
      map['path_used'] = Variable<String>(pathUsed.value);
    }
    if (payloadSha256.present) {
      map['payload_sha256'] = Variable<String>(payloadSha256.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintJobsCompanion(')
          ..write('id: $id, ')
          ..write('designId: $designId, ')
          ..write('revisionNo: $revisionNo, ')
          ..write('printerId: $printerId, ')
          ..write('profileSnapshotJson: $profileSnapshotJson, ')
          ..write('sourceId: $sourceId, ')
          ..write('recordCount: $recordCount, ')
          ..write('copies: $copies, ')
          ..write('pathUsed: $pathUsed, ')
          ..write('payloadSha256: $payloadSha256, ')
          ..write('status: $status, ')
          ..write('error: $error, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PrintJobItemsTable extends PrintJobItems
    with TableInfo<$PrintJobItemsTable, PrintJobItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrintJobItemsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<String> jobId = GeneratedColumn<String>(
    'job_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES print_jobs (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<int> recordId = GeneratedColumn<int>(
    'record_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES data_records (id)',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, jobId, recordId, status];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'print_job_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrintJobItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('job_id')) {
      context.handle(
        _jobIdMeta,
        jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta),
      );
    } else if (isInserting) {
      context.missing(_jobIdMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PrintJobItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrintJobItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      jobId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}job_id'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}record_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $PrintJobItemsTable createAlias(String alias) {
    return $PrintJobItemsTable(attachedDatabase, alias);
  }
}

class PrintJobItem extends DataClass implements Insertable<PrintJobItem> {
  final int id;
  final String jobId;
  final int? recordId;
  final String status;
  const PrintJobItem({
    required this.id,
    required this.jobId,
    this.recordId,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['job_id'] = Variable<String>(jobId);
    if (!nullToAbsent || recordId != null) {
      map['record_id'] = Variable<int>(recordId);
    }
    map['status'] = Variable<String>(status);
    return map;
  }

  PrintJobItemsCompanion toCompanion(bool nullToAbsent) {
    return PrintJobItemsCompanion(
      id: Value(id),
      jobId: Value(jobId),
      recordId: recordId == null && nullToAbsent
          ? const Value.absent()
          : Value(recordId),
      status: Value(status),
    );
  }

  factory PrintJobItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrintJobItem(
      id: serializer.fromJson<int>(json['id']),
      jobId: serializer.fromJson<String>(json['jobId']),
      recordId: serializer.fromJson<int?>(json['recordId']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jobId': serializer.toJson<String>(jobId),
      'recordId': serializer.toJson<int?>(recordId),
      'status': serializer.toJson<String>(status),
    };
  }

  PrintJobItem copyWith({
    int? id,
    String? jobId,
    Value<int?> recordId = const Value.absent(),
    String? status,
  }) => PrintJobItem(
    id: id ?? this.id,
    jobId: jobId ?? this.jobId,
    recordId: recordId.present ? recordId.value : this.recordId,
    status: status ?? this.status,
  );
  PrintJobItem copyWithCompanion(PrintJobItemsCompanion data) {
    return PrintJobItem(
      id: data.id.present ? data.id.value : this.id,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrintJobItem(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('recordId: $recordId, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, jobId, recordId, status);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrintJobItem &&
          other.id == this.id &&
          other.jobId == this.jobId &&
          other.recordId == this.recordId &&
          other.status == this.status);
}

class PrintJobItemsCompanion extends UpdateCompanion<PrintJobItem> {
  final Value<int> id;
  final Value<String> jobId;
  final Value<int?> recordId;
  final Value<String> status;
  const PrintJobItemsCompanion({
    this.id = const Value.absent(),
    this.jobId = const Value.absent(),
    this.recordId = const Value.absent(),
    this.status = const Value.absent(),
  });
  PrintJobItemsCompanion.insert({
    this.id = const Value.absent(),
    required String jobId,
    this.recordId = const Value.absent(),
    required String status,
  }) : jobId = Value(jobId),
       status = Value(status);
  static Insertable<PrintJobItem> custom({
    Expression<int>? id,
    Expression<String>? jobId,
    Expression<int>? recordId,
    Expression<String>? status,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jobId != null) 'job_id': jobId,
      if (recordId != null) 'record_id': recordId,
      if (status != null) 'status': status,
    });
  }

  PrintJobItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? jobId,
    Value<int?>? recordId,
    Value<String>? status,
  }) {
    return PrintJobItemsCompanion(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      recordId: recordId ?? this.recordId,
      status: status ?? this.status,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<String>(jobId.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<int>(recordId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintJobItemsCompanion(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('recordId: $recordId, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }
}

class $AuditLogTable extends AuditLog
    with TableInfo<$AuditLogTable, AuditLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorMeta = const VerificationMeta('actor');
  @override
  late final GeneratedColumn<String> actor = GeneratedColumn<String>(
    'actor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityMeta = const VerificationMeta('entity');
  @override
  late final GeneratedColumn<String> entity = GeneratedColumn<String>(
    'entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entityIdMeta = const VerificationMeta(
    'entityId',
  );
  @override
  late final GeneratedColumn<String> entityId = GeneratedColumn<String>(
    'entity_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detailsJsonMeta = const VerificationMeta(
    'detailsJson',
  );
  @override
  late final GeneratedColumn<String> detailsJson = GeneratedColumn<String>(
    'details_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    at,
    actor,
    action,
    entity,
    entityId,
    detailsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('actor')) {
      context.handle(
        _actorMeta,
        actor.isAcceptableOrUnknown(data['actor']!, _actorMeta),
      );
    } else if (isInserting) {
      context.missing(_actorMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('entity')) {
      context.handle(
        _entityMeta,
        entity.isAcceptableOrUnknown(data['entity']!, _entityMeta),
      );
    } else if (isInserting) {
      context.missing(_entityMeta);
    }
    if (data.containsKey('entity_id')) {
      context.handle(
        _entityIdMeta,
        entityId.isAcceptableOrUnknown(data['entity_id']!, _entityIdMeta),
      );
    }
    if (data.containsKey('details_json')) {
      context.handle(
        _detailsJsonMeta,
        detailsJson.isAcceptableOrUnknown(
          data['details_json']!,
          _detailsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditLogData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      actor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}actor'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      entity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity'],
      )!,
      entityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entity_id'],
      ),
      detailsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}details_json'],
      )!,
    );
  }

  @override
  $AuditLogTable createAlias(String alias) {
    return $AuditLogTable(attachedDatabase, alias);
  }
}

class AuditLogData extends DataClass implements Insertable<AuditLogData> {
  final int id;
  final DateTime at;
  final String actor;
  final String action;
  final String entity;
  final String? entityId;
  final String detailsJson;
  const AuditLogData({
    required this.id,
    required this.at,
    required this.actor,
    required this.action,
    required this.entity,
    this.entityId,
    required this.detailsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['at'] = Variable<DateTime>(at);
    map['actor'] = Variable<String>(actor);
    map['action'] = Variable<String>(action);
    map['entity'] = Variable<String>(entity);
    if (!nullToAbsent || entityId != null) {
      map['entity_id'] = Variable<String>(entityId);
    }
    map['details_json'] = Variable<String>(detailsJson);
    return map;
  }

  AuditLogCompanion toCompanion(bool nullToAbsent) {
    return AuditLogCompanion(
      id: Value(id),
      at: Value(at),
      actor: Value(actor),
      action: Value(action),
      entity: Value(entity),
      entityId: entityId == null && nullToAbsent
          ? const Value.absent()
          : Value(entityId),
      detailsJson: Value(detailsJson),
    );
  }

  factory AuditLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditLogData(
      id: serializer.fromJson<int>(json['id']),
      at: serializer.fromJson<DateTime>(json['at']),
      actor: serializer.fromJson<String>(json['actor']),
      action: serializer.fromJson<String>(json['action']),
      entity: serializer.fromJson<String>(json['entity']),
      entityId: serializer.fromJson<String?>(json['entityId']),
      detailsJson: serializer.fromJson<String>(json['detailsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'at': serializer.toJson<DateTime>(at),
      'actor': serializer.toJson<String>(actor),
      'action': serializer.toJson<String>(action),
      'entity': serializer.toJson<String>(entity),
      'entityId': serializer.toJson<String?>(entityId),
      'detailsJson': serializer.toJson<String>(detailsJson),
    };
  }

  AuditLogData copyWith({
    int? id,
    DateTime? at,
    String? actor,
    String? action,
    String? entity,
    Value<String?> entityId = const Value.absent(),
    String? detailsJson,
  }) => AuditLogData(
    id: id ?? this.id,
    at: at ?? this.at,
    actor: actor ?? this.actor,
    action: action ?? this.action,
    entity: entity ?? this.entity,
    entityId: entityId.present ? entityId.value : this.entityId,
    detailsJson: detailsJson ?? this.detailsJson,
  );
  AuditLogData copyWithCompanion(AuditLogCompanion data) {
    return AuditLogData(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      actor: data.actor.present ? data.actor.value : this.actor,
      action: data.action.present ? data.action.value : this.action,
      entity: data.entity.present ? data.entity.value : this.entity,
      entityId: data.entityId.present ? data.entityId.value : this.entityId,
      detailsJson: data.detailsJson.present
          ? data.detailsJson.value
          : this.detailsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogData(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('actor: $actor, ')
          ..write('action: $action, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('detailsJson: $detailsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, at, actor, action, entity, entityId, detailsJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditLogData &&
          other.id == this.id &&
          other.at == this.at &&
          other.actor == this.actor &&
          other.action == this.action &&
          other.entity == this.entity &&
          other.entityId == this.entityId &&
          other.detailsJson == this.detailsJson);
}

class AuditLogCompanion extends UpdateCompanion<AuditLogData> {
  final Value<int> id;
  final Value<DateTime> at;
  final Value<String> actor;
  final Value<String> action;
  final Value<String> entity;
  final Value<String?> entityId;
  final Value<String> detailsJson;
  const AuditLogCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.actor = const Value.absent(),
    this.action = const Value.absent(),
    this.entity = const Value.absent(),
    this.entityId = const Value.absent(),
    this.detailsJson = const Value.absent(),
  });
  AuditLogCompanion.insert({
    this.id = const Value.absent(),
    required DateTime at,
    required String actor,
    required String action,
    required String entity,
    this.entityId = const Value.absent(),
    this.detailsJson = const Value.absent(),
  }) : at = Value(at),
       actor = Value(actor),
       action = Value(action),
       entity = Value(entity);
  static Insertable<AuditLogData> custom({
    Expression<int>? id,
    Expression<DateTime>? at,
    Expression<String>? actor,
    Expression<String>? action,
    Expression<String>? entity,
    Expression<String>? entityId,
    Expression<String>? detailsJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (actor != null) 'actor': actor,
      if (action != null) 'action': action,
      if (entity != null) 'entity': entity,
      if (entityId != null) 'entity_id': entityId,
      if (detailsJson != null) 'details_json': detailsJson,
    });
  }

  AuditLogCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? at,
    Value<String>? actor,
    Value<String>? action,
    Value<String>? entity,
    Value<String?>? entityId,
    Value<String>? detailsJson,
  }) {
    return AuditLogCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      actor: actor ?? this.actor,
      action: action ?? this.action,
      entity: entity ?? this.entity,
      entityId: entityId ?? this.entityId,
      detailsJson: detailsJson ?? this.detailsJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (actor.present) {
      map['actor'] = Variable<String>(actor.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (entity.present) {
      map['entity'] = Variable<String>(entity.value);
    }
    if (entityId.present) {
      map['entity_id'] = Variable<String>(entityId.value);
    }
    if (detailsJson.present) {
      map['details_json'] = Variable<String>(detailsJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('actor: $actor, ')
          ..write('action: $action, ')
          ..write('entity: $entity, ')
          ..write('entityId: $entityId, ')
          ..write('detailsJson: $detailsJson')
          ..write(')'))
        .toString();
  }
}

class $ConsentsTable extends Consents with TableInfo<$ConsentsTable, Consent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _grantedMeta = const VerificationMeta(
    'granted',
  );
  @override
  late final GeneratedColumn<bool> granted = GeneratedColumn<bool>(
    'granted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("granted" IN (0, 1))',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, scope, granted, at];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Consent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    } else if (isInserting) {
      context.missing(_scopeMeta);
    }
    if (data.containsKey('granted')) {
      context.handle(
        _grantedMeta,
        granted.isAcceptableOrUnknown(data['granted']!, _grantedMeta),
      );
    } else if (isInserting) {
      context.missing(_grantedMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Consent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Consent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      )!,
      granted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}granted'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
    );
  }

  @override
  $ConsentsTable createAlias(String alias) {
    return $ConsentsTable(attachedDatabase, alias);
  }
}

class Consent extends DataClass implements Insertable<Consent> {
  final int id;

  /// e.g. `cloud_ai`.
  final String scope;
  final bool granted;
  final DateTime at;
  const Consent({
    required this.id,
    required this.scope,
    required this.granted,
    required this.at,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['scope'] = Variable<String>(scope);
    map['granted'] = Variable<bool>(granted);
    map['at'] = Variable<DateTime>(at);
    return map;
  }

  ConsentsCompanion toCompanion(bool nullToAbsent) {
    return ConsentsCompanion(
      id: Value(id),
      scope: Value(scope),
      granted: Value(granted),
      at: Value(at),
    );
  }

  factory Consent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Consent(
      id: serializer.fromJson<int>(json['id']),
      scope: serializer.fromJson<String>(json['scope']),
      granted: serializer.fromJson<bool>(json['granted']),
      at: serializer.fromJson<DateTime>(json['at']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'scope': serializer.toJson<String>(scope),
      'granted': serializer.toJson<bool>(granted),
      'at': serializer.toJson<DateTime>(at),
    };
  }

  Consent copyWith({int? id, String? scope, bool? granted, DateTime? at}) =>
      Consent(
        id: id ?? this.id,
        scope: scope ?? this.scope,
        granted: granted ?? this.granted,
        at: at ?? this.at,
      );
  Consent copyWithCompanion(ConsentsCompanion data) {
    return Consent(
      id: data.id.present ? data.id.value : this.id,
      scope: data.scope.present ? data.scope.value : this.scope,
      granted: data.granted.present ? data.granted.value : this.granted,
      at: data.at.present ? data.at.value : this.at,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Consent(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('granted: $granted, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, scope, granted, at);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Consent &&
          other.id == this.id &&
          other.scope == this.scope &&
          other.granted == this.granted &&
          other.at == this.at);
}

class ConsentsCompanion extends UpdateCompanion<Consent> {
  final Value<int> id;
  final Value<String> scope;
  final Value<bool> granted;
  final Value<DateTime> at;
  const ConsentsCompanion({
    this.id = const Value.absent(),
    this.scope = const Value.absent(),
    this.granted = const Value.absent(),
    this.at = const Value.absent(),
  });
  ConsentsCompanion.insert({
    this.id = const Value.absent(),
    required String scope,
    required bool granted,
    required DateTime at,
  }) : scope = Value(scope),
       granted = Value(granted),
       at = Value(at);
  static Insertable<Consent> custom({
    Expression<int>? id,
    Expression<String>? scope,
    Expression<bool>? granted,
    Expression<DateTime>? at,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (scope != null) 'scope': scope,
      if (granted != null) 'granted': granted,
      if (at != null) 'at': at,
    });
  }

  ConsentsCompanion copyWith({
    Value<int>? id,
    Value<String>? scope,
    Value<bool>? granted,
    Value<DateTime>? at,
  }) {
    return ConsentsCompanion(
      id: id ?? this.id,
      scope: scope ?? this.scope,
      granted: granted ?? this.granted,
      at: at ?? this.at,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (granted.present) {
      map['granted'] = Variable<bool>(granted.value);
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentsCompanion(')
          ..write('id: $id, ')
          ..write('scope: $scope, ')
          ..write('granted: $granted, ')
          ..write('at: $at')
          ..write(')'))
        .toString();
  }
}

class $IntegrationLinksTable extends IntegrationLinks
    with TableInfo<$IntegrationLinksTable, IntegrationLink> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IntegrationLinksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _systemMeta = const VerificationMeta('system');
  @override
  late final GeneratedColumn<String> system = GeneratedColumn<String>(
    'system',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localEntityMeta = const VerificationMeta(
    'localEntity',
  );
  @override
  late final GeneratedColumn<String> localEntity = GeneratedColumn<String>(
    'local_entity',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<String> localId = GeneratedColumn<String>(
    'local_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _syncedAtMeta = const VerificationMeta(
    'syncedAt',
  );
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
    'synced_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    system,
    externalId,
    localEntity,
    localId,
    syncedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'integration_links';
  @override
  VerificationContext validateIntegrity(
    Insertable<IntegrationLink> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('system')) {
      context.handle(
        _systemMeta,
        system.isAcceptableOrUnknown(data['system']!, _systemMeta),
      );
    } else if (isInserting) {
      context.missing(_systemMeta);
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_externalIdMeta);
    }
    if (data.containsKey('local_entity')) {
      context.handle(
        _localEntityMeta,
        localEntity.isAcceptableOrUnknown(
          data['local_entity']!,
          _localEntityMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_localEntityMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(
        _syncedAtMeta,
        syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {system, externalId, localEntity},
  ];
  @override
  IntegrationLink map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IntegrationLink(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      system: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}system'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      )!,
      localEntity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_entity'],
      )!,
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_id'],
      )!,
      syncedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}synced_at'],
      ),
    );
  }

  @override
  $IntegrationLinksTable createAlias(String alias) {
    return $IntegrationLinksTable(attachedDatabase, alias);
  }
}

class IntegrationLink extends DataClass implements Insertable<IntegrationLink> {
  final int id;
  final String system;
  final String externalId;
  final String localEntity;
  final String localId;
  final DateTime? syncedAt;
  const IntegrationLink({
    required this.id,
    required this.system,
    required this.externalId,
    required this.localEntity,
    required this.localId,
    this.syncedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['system'] = Variable<String>(system);
    map['external_id'] = Variable<String>(externalId);
    map['local_entity'] = Variable<String>(localEntity);
    map['local_id'] = Variable<String>(localId);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  IntegrationLinksCompanion toCompanion(bool nullToAbsent) {
    return IntegrationLinksCompanion(
      id: Value(id),
      system: Value(system),
      externalId: Value(externalId),
      localEntity: Value(localEntity),
      localId: Value(localId),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory IntegrationLink.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IntegrationLink(
      id: serializer.fromJson<int>(json['id']),
      system: serializer.fromJson<String>(json['system']),
      externalId: serializer.fromJson<String>(json['externalId']),
      localEntity: serializer.fromJson<String>(json['localEntity']),
      localId: serializer.fromJson<String>(json['localId']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'system': serializer.toJson<String>(system),
      'externalId': serializer.toJson<String>(externalId),
      'localEntity': serializer.toJson<String>(localEntity),
      'localId': serializer.toJson<String>(localId),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  IntegrationLink copyWith({
    int? id,
    String? system,
    String? externalId,
    String? localEntity,
    String? localId,
    Value<DateTime?> syncedAt = const Value.absent(),
  }) => IntegrationLink(
    id: id ?? this.id,
    system: system ?? this.system,
    externalId: externalId ?? this.externalId,
    localEntity: localEntity ?? this.localEntity,
    localId: localId ?? this.localId,
    syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
  );
  IntegrationLink copyWithCompanion(IntegrationLinksCompanion data) {
    return IntegrationLink(
      id: data.id.present ? data.id.value : this.id,
      system: data.system.present ? data.system.value : this.system,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      localEntity: data.localEntity.present
          ? data.localEntity.value
          : this.localEntity,
      localId: data.localId.present ? data.localId.value : this.localId,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IntegrationLink(')
          ..write('id: $id, ')
          ..write('system: $system, ')
          ..write('externalId: $externalId, ')
          ..write('localEntity: $localEntity, ')
          ..write('localId: $localId, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, system, externalId, localEntity, localId, syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IntegrationLink &&
          other.id == this.id &&
          other.system == this.system &&
          other.externalId == this.externalId &&
          other.localEntity == this.localEntity &&
          other.localId == this.localId &&
          other.syncedAt == this.syncedAt);
}

class IntegrationLinksCompanion extends UpdateCompanion<IntegrationLink> {
  final Value<int> id;
  final Value<String> system;
  final Value<String> externalId;
  final Value<String> localEntity;
  final Value<String> localId;
  final Value<DateTime?> syncedAt;
  const IntegrationLinksCompanion({
    this.id = const Value.absent(),
    this.system = const Value.absent(),
    this.externalId = const Value.absent(),
    this.localEntity = const Value.absent(),
    this.localId = const Value.absent(),
    this.syncedAt = const Value.absent(),
  });
  IntegrationLinksCompanion.insert({
    this.id = const Value.absent(),
    required String system,
    required String externalId,
    required String localEntity,
    required String localId,
    this.syncedAt = const Value.absent(),
  }) : system = Value(system),
       externalId = Value(externalId),
       localEntity = Value(localEntity),
       localId = Value(localId);
  static Insertable<IntegrationLink> custom({
    Expression<int>? id,
    Expression<String>? system,
    Expression<String>? externalId,
    Expression<String>? localEntity,
    Expression<String>? localId,
    Expression<DateTime>? syncedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (system != null) 'system': system,
      if (externalId != null) 'external_id': externalId,
      if (localEntity != null) 'local_entity': localEntity,
      if (localId != null) 'local_id': localId,
      if (syncedAt != null) 'synced_at': syncedAt,
    });
  }

  IntegrationLinksCompanion copyWith({
    Value<int>? id,
    Value<String>? system,
    Value<String>? externalId,
    Value<String>? localEntity,
    Value<String>? localId,
    Value<DateTime?>? syncedAt,
  }) {
    return IntegrationLinksCompanion(
      id: id ?? this.id,
      system: system ?? this.system,
      externalId: externalId ?? this.externalId,
      localEntity: localEntity ?? this.localEntity,
      localId: localId ?? this.localId,
      syncedAt: syncedAt ?? this.syncedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (system.present) {
      map['system'] = Variable<String>(system.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (localEntity.present) {
      map['local_entity'] = Variable<String>(localEntity.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<String>(localId.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IntegrationLinksCompanion(')
          ..write('id: $id, ')
          ..write('system: $system, ')
          ..write('externalId: $externalId, ')
          ..write('localEntity: $localEntity, ')
          ..write('localId: $localId, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueJsonMeta = const VerificationMeta(
    'valueJson',
  );
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
    'value_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(
        _valueJsonMeta,
        valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      valueJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value_json'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String valueJson;
  const Setting({required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), valueJson: Value(valueJson));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
    };
  }

  Setting copyWith({String? key, String? valueJson}) =>
      Setting(key: key ?? this.key, valueJson: valueJson ?? this.valueJson);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.key == this.key &&
          other.valueJson == this.valueJson);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String valueJson,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       valueJson = Value(valueJson);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? valueJson,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $TemplateCategoriesTable templateCategories =
      $TemplateCategoriesTable(this);
  late final $DesignsTable designs = $DesignsTable(this);
  late final $DesignRevisionsTable designRevisions = $DesignRevisionsTable(
    this,
  );
  late final $AssetsTable assets = $AssetsTable(this);
  late final $PrintersTable printers = $PrintersTable(this);
  late final $PrinterProfilesTable printerProfiles = $PrinterProfilesTable(
    this,
  );
  late final $DataSourcesTable dataSources = $DataSourcesTable(this);
  late final $DataRecordsTable dataRecords = $DataRecordsTable(this);
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductBatchesTable productBatches = $ProductBatchesTable(this);
  late final $PrintJobsTable printJobs = $PrintJobsTable(this);
  late final $PrintJobItemsTable printJobItems = $PrintJobItemsTable(this);
  late final $AuditLogTable auditLog = $AuditLogTable(this);
  late final $ConsentsTable consents = $ConsentsTable(this);
  late final $IntegrationLinksTable integrationLinks = $IntegrationLinksTable(
    this,
  );
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    templateCategories,
    designs,
    designRevisions,
    assets,
    printers,
    printerProfiles,
    dataSources,
    dataRecords,
    products,
    productBatches,
    printJobs,
    printJobItems,
    auditLog,
    consents,
    integrationLinks,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'designs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('design_revisions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'printers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('printer_profiles', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'data_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('data_records', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'products',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('product_batches', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'print_jobs',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('print_job_items', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$TemplateCategoriesTableCreateCompanionBuilder =
    TemplateCategoriesCompanion Function({
      required String id,
      required String key,
      required String nameAr,
      required String nameEn,
      Value<int> sort,
      Value<int> rowid,
    });
typedef $$TemplateCategoriesTableUpdateCompanionBuilder =
    TemplateCategoriesCompanion Function({
      Value<String> id,
      Value<String> key,
      Value<String> nameAr,
      Value<String> nameEn,
      Value<int> sort,
      Value<int> rowid,
    });

final class $$TemplateCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TemplateCategoriesTable,
          TemplateCategory
        > {
  $$TemplateCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DesignsTable, List<Design>> _designsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.designs,
    aliasName: 'template_categories__id__designs__category_id',
  );

  $$DesignsTableProcessedTableManager get designsRefs {
    final manager = $$DesignsTableTableManager(
      $_db,
      $_db.designs,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_designsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TemplateCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $TemplateCategoriesTable> {
  $$TemplateCategoriesTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> designsRefs(
    Expression<bool> Function($$DesignsTableFilterComposer f) f,
  ) {
    final $$DesignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableFilterComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplateCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TemplateCategoriesTable> {
  $$TemplateCategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sort => $composableBuilder(
    column: $table.sort,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TemplateCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TemplateCategoriesTable> {
  $$TemplateCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<int> get sort =>
      $composableBuilder(column: $table.sort, builder: (column) => column);

  Expression<T> designsRefs<T extends Object>(
    Expression<T> Function($$DesignsTableAnnotationComposer a) f,
  ) {
    final $$DesignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableAnnotationComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TemplateCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TemplateCategoriesTable,
          TemplateCategory,
          $$TemplateCategoriesTableFilterComposer,
          $$TemplateCategoriesTableOrderingComposer,
          $$TemplateCategoriesTableAnnotationComposer,
          $$TemplateCategoriesTableCreateCompanionBuilder,
          $$TemplateCategoriesTableUpdateCompanionBuilder,
          (TemplateCategory, $$TemplateCategoriesTableReferences),
          TemplateCategory,
          PrefetchHooks Function({bool designsRefs})
        > {
  $$TemplateCategoriesTableTableManager(
    _$AppDatabase db,
    $TemplateCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TemplateCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TemplateCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TemplateCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplateCategoriesCompanion(
                id: id,
                key: key,
                nameAr: nameAr,
                nameEn: nameEn,
                sort: sort,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String key,
                required String nameAr,
                required String nameEn,
                Value<int> sort = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TemplateCategoriesCompanion.insert(
                id: id,
                key: key,
                nameAr: nameAr,
                nameEn: nameEn,
                sort: sort,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TemplateCategoriesTable, TemplateCategory>(
                    table,
                  ),
                  $$TemplateCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({designsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (designsRefs) db.designs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (designsRefs)
                    await $_getPrefetchedDataByColumns<
                      TemplateCategory,
                      $TemplateCategoriesTable,
                      Design,
                      $DesignsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TemplateCategoriesTableReferences
                          ._designsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TemplateCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).designsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TemplateCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TemplateCategoriesTable,
      TemplateCategory,
      $$TemplateCategoriesTableFilterComposer,
      $$TemplateCategoriesTableOrderingComposer,
      $$TemplateCategoriesTableAnnotationComposer,
      $$TemplateCategoriesTableCreateCompanionBuilder,
      $$TemplateCategoriesTableUpdateCompanionBuilder,
      (TemplateCategory, $$TemplateCategoriesTableReferences),
      TemplateCategory,
      PrefetchHooks Function({bool designsRefs})
    >;
typedef $$DesignsTableCreateCompanionBuilder =
    DesignsCompanion Function({
      required String id,
      required String name,
      Value<String> kind,
      Value<String?> categoryId,
      required int widthUm,
      required int heightUm,
      required String documentJson,
      required String schemaVersion,
      Value<Uint8List?> thumbnail,
      required String checksumSha256,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });
typedef $$DesignsTableUpdateCompanionBuilder =
    DesignsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> kind,
      Value<String?> categoryId,
      Value<int> widthUm,
      Value<int> heightUm,
      Value<String> documentJson,
      Value<String> schemaVersion,
      Value<Uint8List?> thumbnail,
      Value<String> checksumSha256,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<int> rowid,
    });

final class $$DesignsTableReferences
    extends BaseReferences<_$AppDatabase, $DesignsTable, Design> {
  $$DesignsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TemplateCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .templateCategories
      .createAlias('designs__category_id__template_categories__id');

  $$TemplateCategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$TemplateCategoriesTableTableManager(
      $_db,
      $_db.templateCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DesignRevisionsTable, List<DesignRevision>>
  _designRevisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.designRevisions,
    aliasName: 'designs__id__design_revisions__design_id',
  );

  $$DesignRevisionsTableProcessedTableManager get designRevisionsRefs {
    final manager = $$DesignRevisionsTableTableManager(
      $_db,
      $_db.designRevisions,
    ).filter((f) => f.designId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _designRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrintJobsTable, List<PrintJob>>
  _printJobsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.printJobs,
    aliasName: 'designs__id__print_jobs__design_id',
  );

  $$PrintJobsTableProcessedTableManager get printJobsRefs {
    final manager = $$PrintJobsTableTableManager(
      $_db,
      $_db.printJobs,
    ).filter((f) => f.designId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printJobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DesignsTableFilterComposer
    extends Composer<_$AppDatabase, $DesignsTable> {
  $$DesignsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get widthUm => $composableBuilder(
    column: $table.widthUm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightUm => $composableBuilder(
    column: $table.heightUm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentJson => $composableBuilder(
    column: $table.documentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get thumbnail => $composableBuilder(
    column: $table.thumbnail,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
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

  $$TemplateCategoriesTableFilterComposer get categoryId {
    final $$TemplateCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.templateCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.templateCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> designRevisionsRefs(
    Expression<bool> Function($$DesignRevisionsTableFilterComposer f) f,
  ) {
    final $$DesignRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.designRevisions,
      getReferencedColumn: (t) => t.designId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.designRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> printJobsRefs(
    Expression<bool> Function($$PrintJobsTableFilterComposer f) f,
  ) {
    final $$PrintJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.designId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableFilterComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DesignsTableOrderingComposer
    extends Composer<_$AppDatabase, $DesignsTable> {
  $$DesignsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get widthUm => $composableBuilder(
    column: $table.widthUm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightUm => $composableBuilder(
    column: $table.heightUm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentJson => $composableBuilder(
    column: $table.documentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get thumbnail => $composableBuilder(
    column: $table.thumbnail,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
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

  $$TemplateCategoriesTableOrderingComposer get categoryId {
    final $$TemplateCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.templateCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TemplateCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.templateCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DesignsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DesignsTable> {
  $$DesignsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get widthUm =>
      $composableBuilder(column: $table.widthUm, builder: (column) => column);

  GeneratedColumn<int> get heightUm =>
      $composableBuilder(column: $table.heightUm, builder: (column) => column);

  GeneratedColumn<String> get documentJson => $composableBuilder(
    column: $table.documentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get schemaVersion => $composableBuilder(
    column: $table.schemaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get thumbnail =>
      $composableBuilder(column: $table.thumbnail, builder: (column) => column);

  GeneratedColumn<String> get checksumSha256 => $composableBuilder(
    column: $table.checksumSha256,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  $$TemplateCategoriesTableAnnotationComposer get categoryId {
    final $$TemplateCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.templateCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TemplateCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.templateCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> designRevisionsRefs<T extends Object>(
    Expression<T> Function($$DesignRevisionsTableAnnotationComposer a) f,
  ) {
    final $$DesignRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.designRevisions,
      getReferencedColumn: (t) => t.designId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.designRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> printJobsRefs<T extends Object>(
    Expression<T> Function($$PrintJobsTableAnnotationComposer a) f,
  ) {
    final $$PrintJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.designId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DesignsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DesignsTable,
          Design,
          $$DesignsTableFilterComposer,
          $$DesignsTableOrderingComposer,
          $$DesignsTableAnnotationComposer,
          $$DesignsTableCreateCompanionBuilder,
          $$DesignsTableUpdateCompanionBuilder,
          (Design, $$DesignsTableReferences),
          Design,
          PrefetchHooks Function({
            bool categoryId,
            bool designRevisionsRefs,
            bool printJobsRefs,
          })
        > {
  $$DesignsTableTableManager(_$AppDatabase db, $DesignsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DesignsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DesignsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DesignsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int> widthUm = const Value.absent(),
                Value<int> heightUm = const Value.absent(),
                Value<String> documentJson = const Value.absent(),
                Value<String> schemaVersion = const Value.absent(),
                Value<Uint8List?> thumbnail = const Value.absent(),
                Value<String> checksumSha256 = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DesignsCompanion(
                id: id,
                name: name,
                kind: kind,
                categoryId: categoryId,
                widthUm: widthUm,
                heightUm: heightUm,
                documentJson: documentJson,
                schemaVersion: schemaVersion,
                thumbnail: thumbnail,
                checksumSha256: checksumSha256,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> kind = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                required int widthUm,
                required int heightUm,
                required String documentJson,
                required String schemaVersion,
                Value<Uint8List?> thumbnail = const Value.absent(),
                required String checksumSha256,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DesignsCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                categoryId: categoryId,
                widthUm: widthUm,
                heightUm: heightUm,
                documentJson: documentJson,
                schemaVersion: schemaVersion,
                thumbnail: thumbnail,
                checksumSha256: checksumSha256,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DesignsTable, Design>(table),
                  $$DesignsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                designRevisionsRefs = false,
                printJobsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (designRevisionsRefs) db.designRevisions,
                    if (printJobsRefs) db.printJobs,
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
                        if (categoryId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.categoryId,
                                    referencedTable: $$DesignsTableReferences
                                        ._categoryIdTable(db),
                                    referencedColumn: $$DesignsTableReferences
                                        ._categoryIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (designRevisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Design,
                          $DesignsTable,
                          DesignRevision,
                          $DesignRevisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DesignsTableReferences
                              ._designRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DesignsTableReferences(
                                db,
                                table,
                                p0,
                              ).designRevisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'design_id',
                          typedResults: items,
                        ),
                      if (printJobsRefs)
                        await $_getPrefetchedDataByColumns<
                          Design,
                          $DesignsTable,
                          PrintJob,
                          $PrintJobsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DesignsTableReferences
                              ._printJobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DesignsTableReferences(
                                db,
                                table,
                                p0,
                              ).printJobsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'design_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DesignsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DesignsTable,
      Design,
      $$DesignsTableFilterComposer,
      $$DesignsTableOrderingComposer,
      $$DesignsTableAnnotationComposer,
      $$DesignsTableCreateCompanionBuilder,
      $$DesignsTableUpdateCompanionBuilder,
      (Design, $$DesignsTableReferences),
      Design,
      PrefetchHooks Function({
        bool categoryId,
        bool designRevisionsRefs,
        bool printJobsRefs,
      })
    >;
typedef $$DesignRevisionsTableCreateCompanionBuilder =
    DesignRevisionsCompanion Function({
      Value<int> id,
      required String designId,
      required int revisionNo,
      required String documentJson,
      required String reason,
      required DateTime createdAt,
    });
typedef $$DesignRevisionsTableUpdateCompanionBuilder =
    DesignRevisionsCompanion Function({
      Value<int> id,
      Value<String> designId,
      Value<int> revisionNo,
      Value<String> documentJson,
      Value<String> reason,
      Value<DateTime> createdAt,
    });

final class $$DesignRevisionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $DesignRevisionsTable, DesignRevision> {
  $$DesignRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DesignsTable _designIdTable(_$AppDatabase db) =>
      db.designs.createAlias('design_revisions__design_id__designs__id');

  $$DesignsTableProcessedTableManager get designId {
    final $_column = $_itemColumn<String>('design_id')!;

    final manager = $$DesignsTableTableManager(
      $_db,
      $_db.designs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_designIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DesignRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $DesignRevisionsTable> {
  $$DesignRevisionsTableFilterComposer({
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

  ColumnFilters<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentJson => $composableBuilder(
    column: $table.documentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DesignsTableFilterComposer get designId {
    final $$DesignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableFilterComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DesignRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $DesignRevisionsTable> {
  $$DesignRevisionsTableOrderingComposer({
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

  ColumnOrderings<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentJson => $composableBuilder(
    column: $table.documentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DesignsTableOrderingComposer get designId {
    final $$DesignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableOrderingComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DesignRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DesignRevisionsTable> {
  $$DesignRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get documentJson => $composableBuilder(
    column: $table.documentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DesignsTableAnnotationComposer get designId {
    final $$DesignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableAnnotationComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DesignRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DesignRevisionsTable,
          DesignRevision,
          $$DesignRevisionsTableFilterComposer,
          $$DesignRevisionsTableOrderingComposer,
          $$DesignRevisionsTableAnnotationComposer,
          $$DesignRevisionsTableCreateCompanionBuilder,
          $$DesignRevisionsTableUpdateCompanionBuilder,
          (DesignRevision, $$DesignRevisionsTableReferences),
          DesignRevision,
          PrefetchHooks Function({bool designId})
        > {
  $$DesignRevisionsTableTableManager(
    _$AppDatabase db,
    $DesignRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DesignRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DesignRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DesignRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> designId = const Value.absent(),
                Value<int> revisionNo = const Value.absent(),
                Value<String> documentJson = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => DesignRevisionsCompanion(
                id: id,
                designId: designId,
                revisionNo: revisionNo,
                documentJson: documentJson,
                reason: reason,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String designId,
                required int revisionNo,
                required String documentJson,
                required String reason,
                required DateTime createdAt,
              }) => DesignRevisionsCompanion.insert(
                id: id,
                designId: designId,
                revisionNo: revisionNo,
                documentJson: documentJson,
                reason: reason,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DesignRevisionsTable, DesignRevision>(table),
                  $$DesignRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({designId = false}) {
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
                    if (designId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.designId,
                                referencedTable:
                                    $$DesignRevisionsTableReferences
                                        ._designIdTable(db),
                                referencedColumn:
                                    $$DesignRevisionsTableReferences
                                        ._designIdTable(db)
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

typedef $$DesignRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DesignRevisionsTable,
      DesignRevision,
      $$DesignRevisionsTableFilterComposer,
      $$DesignRevisionsTableOrderingComposer,
      $$DesignRevisionsTableAnnotationComposer,
      $$DesignRevisionsTableCreateCompanionBuilder,
      $$DesignRevisionsTableUpdateCompanionBuilder,
      (DesignRevision, $$DesignRevisionsTableReferences),
      DesignRevision,
      PrefetchHooks Function({bool designId})
    >;
typedef $$AssetsTableCreateCompanionBuilder =
    AssetsCompanion Function({
      required String id,
      required String sha256,
      required String mime,
      Value<Uint8List?> bytes,
      Value<String?> path,
      Value<int?> widthPx,
      Value<int?> heightPx,
      Value<int> rowid,
    });
typedef $$AssetsTableUpdateCompanionBuilder =
    AssetsCompanion Function({
      Value<String> id,
      Value<String> sha256,
      Value<String> mime,
      Value<Uint8List?> bytes,
      Value<String?> path,
      Value<int?> widthPx,
      Value<int?> heightPx,
      Value<int> rowid,
    });

class $$AssetsTableFilterComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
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

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get widthPx => $composableBuilder(
    column: $table.widthPx,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightPx => $composableBuilder(
    column: $table.heightPx,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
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

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get widthPx => $composableBuilder(
    column: $table.widthPx,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightPx => $composableBuilder(
    column: $table.heightPx,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<int> get widthPx =>
      $composableBuilder(column: $table.widthPx, builder: (column) => column);

  GeneratedColumn<int> get heightPx =>
      $composableBuilder(column: $table.heightPx, builder: (column) => column);
}

class $$AssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AssetsTable,
          Asset,
          $$AssetsTableFilterComposer,
          $$AssetsTableOrderingComposer,
          $$AssetsTableAnnotationComposer,
          $$AssetsTableCreateCompanionBuilder,
          $$AssetsTableUpdateCompanionBuilder,
          (Asset, BaseReferences<_$AppDatabase, $AssetsTable, Asset>),
          Asset,
          PrefetchHooks Function()
        > {
  $$AssetsTableTableManager(_$AppDatabase db, $AssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<Uint8List?> bytes = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<int?> widthPx = const Value.absent(),
                Value<int?> heightPx = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                sha256: sha256,
                mime: mime,
                bytes: bytes,
                path: path,
                widthPx: widthPx,
                heightPx: heightPx,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sha256,
                required String mime,
                Value<Uint8List?> bytes = const Value.absent(),
                Value<String?> path = const Value.absent(),
                Value<int?> widthPx = const Value.absent(),
                Value<int?> heightPx = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                sha256: sha256,
                mime: mime,
                bytes: bytes,
                path: path,
                widthPx: widthPx,
                heightPx: heightPx,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssetsTable, Asset>(table),
                  BaseReferences<_$AppDatabase, $AssetsTable, Asset>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AssetsTable,
      Asset,
      $$AssetsTableFilterComposer,
      $$AssetsTableOrderingComposer,
      $$AssetsTableAnnotationComposer,
      $$AssetsTableCreateCompanionBuilder,
      $$AssetsTableUpdateCompanionBuilder,
      (Asset, BaseReferences<_$AppDatabase, $AssetsTable, Asset>),
      Asset,
      PrefetchHooks Function()
    >;
typedef $$PrintersTableCreateCompanionBuilder =
    PrintersCompanion Function({
      required String id,
      required String displayName,
      required String model,
      required String language,
      required String transport,
      Value<String> transportParamsJson,
      required int dpi,
      required int maxWidthDots,
      Value<bool> isDefault,
      Value<int> imageMemoryBytes,
      Value<DateTime?> verifiedAt,
      Value<String?> detectedAs,
      Value<int> rowid,
    });
typedef $$PrintersTableUpdateCompanionBuilder =
    PrintersCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<String> model,
      Value<String> language,
      Value<String> transport,
      Value<String> transportParamsJson,
      Value<int> dpi,
      Value<int> maxWidthDots,
      Value<bool> isDefault,
      Value<int> imageMemoryBytes,
      Value<DateTime?> verifiedAt,
      Value<String?> detectedAs,
      Value<int> rowid,
    });

final class $$PrintersTableReferences
    extends BaseReferences<_$AppDatabase, $PrintersTable, Printer> {
  $$PrintersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PrinterProfilesTable, List<PrinterProfile>>
  _printerProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.printerProfiles,
    aliasName: 'printers__id__printer_profiles__printer_id',
  );

  $$PrinterProfilesTableProcessedTableManager get printerProfilesRefs {
    final manager = $$PrinterProfilesTableTableManager(
      $_db,
      $_db.printerProfiles,
    ).filter((f) => f.printerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _printerProfilesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrintJobsTable, List<PrintJob>>
  _printJobsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.printJobs,
    aliasName: 'printers__id__print_jobs__printer_id',
  );

  $$PrintJobsTableProcessedTableManager get printJobsRefs {
    final manager = $$PrintJobsTableTableManager(
      $_db,
      $_db.printJobs,
    ).filter((f) => f.printerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printJobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PrintersTableFilterComposer
    extends Composer<_$AppDatabase, $PrintersTable> {
  $$PrintersTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transportParamsJson => $composableBuilder(
    column: $table.transportParamsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dpi => $composableBuilder(
    column: $table.dpi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxWidthDots => $composableBuilder(
    column: $table.maxWidthDots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get imageMemoryBytes => $composableBuilder(
    column: $table.imageMemoryBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectedAs => $composableBuilder(
    column: $table.detectedAs,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> printerProfilesRefs(
    Expression<bool> Function($$PrinterProfilesTableFilterComposer f) f,
  ) {
    final $$PrinterProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printerProfiles,
      getReferencedColumn: (t) => t.printerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrinterProfilesTableFilterComposer(
            $db: $db,
            $table: $db.printerProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> printJobsRefs(
    Expression<bool> Function($$PrintJobsTableFilterComposer f) f,
  ) {
    final $$PrintJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.printerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableFilterComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PrintersTableOrderingComposer
    extends Composer<_$AppDatabase, $PrintersTable> {
  $$PrintersTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get model => $composableBuilder(
    column: $table.model,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transport => $composableBuilder(
    column: $table.transport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transportParamsJson => $composableBuilder(
    column: $table.transportParamsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dpi => $composableBuilder(
    column: $table.dpi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxWidthDots => $composableBuilder(
    column: $table.maxWidthDots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get imageMemoryBytes => $composableBuilder(
    column: $table.imageMemoryBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectedAs => $composableBuilder(
    column: $table.detectedAs,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PrintersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrintersTable> {
  $$PrintersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get model =>
      $composableBuilder(column: $table.model, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get transport =>
      $composableBuilder(column: $table.transport, builder: (column) => column);

  GeneratedColumn<String> get transportParamsJson => $composableBuilder(
    column: $table.transportParamsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dpi =>
      $composableBuilder(column: $table.dpi, builder: (column) => column);

  GeneratedColumn<int> get maxWidthDots => $composableBuilder(
    column: $table.maxWidthDots,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<int> get imageMemoryBytes => $composableBuilder(
    column: $table.imageMemoryBytes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get verifiedAt => $composableBuilder(
    column: $table.verifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detectedAs => $composableBuilder(
    column: $table.detectedAs,
    builder: (column) => column,
  );

  Expression<T> printerProfilesRefs<T extends Object>(
    Expression<T> Function($$PrinterProfilesTableAnnotationComposer a) f,
  ) {
    final $$PrinterProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printerProfiles,
      getReferencedColumn: (t) => t.printerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrinterProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.printerProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> printJobsRefs<T extends Object>(
    Expression<T> Function($$PrintJobsTableAnnotationComposer a) f,
  ) {
    final $$PrintJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.printerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PrintersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrintersTable,
          Printer,
          $$PrintersTableFilterComposer,
          $$PrintersTableOrderingComposer,
          $$PrintersTableAnnotationComposer,
          $$PrintersTableCreateCompanionBuilder,
          $$PrintersTableUpdateCompanionBuilder,
          (Printer, $$PrintersTableReferences),
          Printer,
          PrefetchHooks Function({bool printerProfilesRefs, bool printJobsRefs})
        > {
  $$PrintersTableTableManager(_$AppDatabase db, $PrintersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrintersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrintersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrintersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> model = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<String> transport = const Value.absent(),
                Value<String> transportParamsJson = const Value.absent(),
                Value<int> dpi = const Value.absent(),
                Value<int> maxWidthDots = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<int> imageMemoryBytes = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<String?> detectedAs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrintersCompanion(
                id: id,
                displayName: displayName,
                model: model,
                language: language,
                transport: transport,
                transportParamsJson: transportParamsJson,
                dpi: dpi,
                maxWidthDots: maxWidthDots,
                isDefault: isDefault,
                imageMemoryBytes: imageMemoryBytes,
                verifiedAt: verifiedAt,
                detectedAs: detectedAs,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required String model,
                required String language,
                required String transport,
                Value<String> transportParamsJson = const Value.absent(),
                required int dpi,
                required int maxWidthDots,
                Value<bool> isDefault = const Value.absent(),
                Value<int> imageMemoryBytes = const Value.absent(),
                Value<DateTime?> verifiedAt = const Value.absent(),
                Value<String?> detectedAs = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrintersCompanion.insert(
                id: id,
                displayName: displayName,
                model: model,
                language: language,
                transport: transport,
                transportParamsJson: transportParamsJson,
                dpi: dpi,
                maxWidthDots: maxWidthDots,
                isDefault: isDefault,
                imageMemoryBytes: imageMemoryBytes,
                verifiedAt: verifiedAt,
                detectedAs: detectedAs,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrintersTable, Printer>(table),
                  $$PrintersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({printerProfilesRefs = false, printJobsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (printerProfilesRefs) db.printerProfiles,
                    if (printJobsRefs) db.printJobs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (printerProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Printer,
                          $PrintersTable,
                          PrinterProfile,
                          $PrinterProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$PrintersTableReferences
                              ._printerProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PrintersTableReferences(
                                db,
                                table,
                                p0,
                              ).printerProfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'printer_id',
                          typedResults: items,
                        ),
                      if (printJobsRefs)
                        await $_getPrefetchedDataByColumns<
                          Printer,
                          $PrintersTable,
                          PrintJob,
                          $PrintJobsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PrintersTableReferences
                              ._printJobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PrintersTableReferences(
                                db,
                                table,
                                p0,
                              ).printJobsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'printer_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PrintersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrintersTable,
      Printer,
      $$PrintersTableFilterComposer,
      $$PrintersTableOrderingComposer,
      $$PrintersTableAnnotationComposer,
      $$PrintersTableCreateCompanionBuilder,
      $$PrintersTableUpdateCompanionBuilder,
      (Printer, $$PrintersTableReferences),
      Printer,
      PrefetchHooks Function({bool printerProfilesRefs, bool printJobsRefs})
    >;
typedef $$PrinterProfilesTableCreateCompanionBuilder =
    PrinterProfilesCompanion Function({
      required String id,
      required String printerId,
      required String name,
      required String media,
      required int widthUm,
      required int heightUm,
      required int gapUm,
      required int speed,
      required int density,
      required String direction,
      Value<int> offsetXDots,
      Value<int> offsetYDots,
      Value<DateTime?> calibratedAt,
      Value<String?> stockPresetId,
      Value<int> rowid,
    });
typedef $$PrinterProfilesTableUpdateCompanionBuilder =
    PrinterProfilesCompanion Function({
      Value<String> id,
      Value<String> printerId,
      Value<String> name,
      Value<String> media,
      Value<int> widthUm,
      Value<int> heightUm,
      Value<int> gapUm,
      Value<int> speed,
      Value<int> density,
      Value<String> direction,
      Value<int> offsetXDots,
      Value<int> offsetYDots,
      Value<DateTime?> calibratedAt,
      Value<String?> stockPresetId,
      Value<int> rowid,
    });

final class $$PrinterProfilesTableReferences
    extends
        BaseReferences<_$AppDatabase, $PrinterProfilesTable, PrinterProfile> {
  $$PrinterProfilesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PrintersTable _printerIdTable(_$AppDatabase db) =>
      db.printers.createAlias('printer_profiles__printer_id__printers__id');

  $$PrintersTableProcessedTableManager get printerId {
    final $_column = $_itemColumn<String>('printer_id')!;

    final manager = $$PrintersTableTableManager(
      $_db,
      $_db.printers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_printerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PrinterProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $PrinterProfilesTable> {
  $$PrinterProfilesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get widthUm => $composableBuilder(
    column: $table.widthUm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get heightUm => $composableBuilder(
    column: $table.heightUm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gapUm => $composableBuilder(
    column: $table.gapUm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetXDots => $composableBuilder(
    column: $table.offsetXDots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetYDots => $composableBuilder(
    column: $table.offsetYDots,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get calibratedAt => $composableBuilder(
    column: $table.calibratedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stockPresetId => $composableBuilder(
    column: $table.stockPresetId,
    builder: (column) => ColumnFilters(column),
  );

  $$PrintersTableFilterComposer get printerId {
    final $$PrintersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printerId,
      referencedTable: $db.printers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintersTableFilterComposer(
            $db: $db,
            $table: $db.printers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrinterProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PrinterProfilesTable> {
  $$PrinterProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get media => $composableBuilder(
    column: $table.media,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get widthUm => $composableBuilder(
    column: $table.widthUm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get heightUm => $composableBuilder(
    column: $table.heightUm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gapUm => $composableBuilder(
    column: $table.gapUm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get speed => $composableBuilder(
    column: $table.speed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetXDots => $composableBuilder(
    column: $table.offsetXDots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetYDots => $composableBuilder(
    column: $table.offsetYDots,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get calibratedAt => $composableBuilder(
    column: $table.calibratedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stockPresetId => $composableBuilder(
    column: $table.stockPresetId,
    builder: (column) => ColumnOrderings(column),
  );

  $$PrintersTableOrderingComposer get printerId {
    final $$PrintersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printerId,
      referencedTable: $db.printers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintersTableOrderingComposer(
            $db: $db,
            $table: $db.printers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrinterProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrinterProfilesTable> {
  $$PrinterProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get media =>
      $composableBuilder(column: $table.media, builder: (column) => column);

  GeneratedColumn<int> get widthUm =>
      $composableBuilder(column: $table.widthUm, builder: (column) => column);

  GeneratedColumn<int> get heightUm =>
      $composableBuilder(column: $table.heightUm, builder: (column) => column);

  GeneratedColumn<int> get gapUm =>
      $composableBuilder(column: $table.gapUm, builder: (column) => column);

  GeneratedColumn<int> get speed =>
      $composableBuilder(column: $table.speed, builder: (column) => column);

  GeneratedColumn<int> get density =>
      $composableBuilder(column: $table.density, builder: (column) => column);

  GeneratedColumn<String> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<int> get offsetXDots => $composableBuilder(
    column: $table.offsetXDots,
    builder: (column) => column,
  );

  GeneratedColumn<int> get offsetYDots => $composableBuilder(
    column: $table.offsetYDots,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get calibratedAt => $composableBuilder(
    column: $table.calibratedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stockPresetId => $composableBuilder(
    column: $table.stockPresetId,
    builder: (column) => column,
  );

  $$PrintersTableAnnotationComposer get printerId {
    final $$PrintersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printerId,
      referencedTable: $db.printers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintersTableAnnotationComposer(
            $db: $db,
            $table: $db.printers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrinterProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrinterProfilesTable,
          PrinterProfile,
          $$PrinterProfilesTableFilterComposer,
          $$PrinterProfilesTableOrderingComposer,
          $$PrinterProfilesTableAnnotationComposer,
          $$PrinterProfilesTableCreateCompanionBuilder,
          $$PrinterProfilesTableUpdateCompanionBuilder,
          (PrinterProfile, $$PrinterProfilesTableReferences),
          PrinterProfile,
          PrefetchHooks Function({bool printerId})
        > {
  $$PrinterProfilesTableTableManager(
    _$AppDatabase db,
    $PrinterProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrinterProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrinterProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrinterProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> printerId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> media = const Value.absent(),
                Value<int> widthUm = const Value.absent(),
                Value<int> heightUm = const Value.absent(),
                Value<int> gapUm = const Value.absent(),
                Value<int> speed = const Value.absent(),
                Value<int> density = const Value.absent(),
                Value<String> direction = const Value.absent(),
                Value<int> offsetXDots = const Value.absent(),
                Value<int> offsetYDots = const Value.absent(),
                Value<DateTime?> calibratedAt = const Value.absent(),
                Value<String?> stockPresetId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrinterProfilesCompanion(
                id: id,
                printerId: printerId,
                name: name,
                media: media,
                widthUm: widthUm,
                heightUm: heightUm,
                gapUm: gapUm,
                speed: speed,
                density: density,
                direction: direction,
                offsetXDots: offsetXDots,
                offsetYDots: offsetYDots,
                calibratedAt: calibratedAt,
                stockPresetId: stockPresetId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String printerId,
                required String name,
                required String media,
                required int widthUm,
                required int heightUm,
                required int gapUm,
                required int speed,
                required int density,
                required String direction,
                Value<int> offsetXDots = const Value.absent(),
                Value<int> offsetYDots = const Value.absent(),
                Value<DateTime?> calibratedAt = const Value.absent(),
                Value<String?> stockPresetId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrinterProfilesCompanion.insert(
                id: id,
                printerId: printerId,
                name: name,
                media: media,
                widthUm: widthUm,
                heightUm: heightUm,
                gapUm: gapUm,
                speed: speed,
                density: density,
                direction: direction,
                offsetXDots: offsetXDots,
                offsetYDots: offsetYDots,
                calibratedAt: calibratedAt,
                stockPresetId: stockPresetId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrinterProfilesTable, PrinterProfile>(table),
                  $$PrinterProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({printerId = false}) {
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
                    if (printerId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.printerId,
                                referencedTable:
                                    $$PrinterProfilesTableReferences
                                        ._printerIdTable(db),
                                referencedColumn:
                                    $$PrinterProfilesTableReferences
                                        ._printerIdTable(db)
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

typedef $$PrinterProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrinterProfilesTable,
      PrinterProfile,
      $$PrinterProfilesTableFilterComposer,
      $$PrinterProfilesTableOrderingComposer,
      $$PrinterProfilesTableAnnotationComposer,
      $$PrinterProfilesTableCreateCompanionBuilder,
      $$PrinterProfilesTableUpdateCompanionBuilder,
      (PrinterProfile, $$PrinterProfilesTableReferences),
      PrinterProfile,
      PrefetchHooks Function({bool printerId})
    >;
typedef $$DataSourcesTableCreateCompanionBuilder =
    DataSourcesCompanion Function({
      required String id,
      required String name,
      required String type,
      Value<String> configJson,
      Value<String> columnMapJson,
      Value<DateTime?> importedAt,
      Value<int> rowid,
    });
typedef $$DataSourcesTableUpdateCompanionBuilder =
    DataSourcesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> type,
      Value<String> configJson,
      Value<String> columnMapJson,
      Value<DateTime?> importedAt,
      Value<int> rowid,
    });

final class $$DataSourcesTableReferences
    extends BaseReferences<_$AppDatabase, $DataSourcesTable, DataSource> {
  $$DataSourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DataRecordsTable, List<DataRecord>>
  _dataRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dataRecords,
    aliasName: 'data_sources__id__data_records__source_id',
  );

  $$DataRecordsTableProcessedTableManager get dataRecordsRefs {
    final manager = $$DataRecordsTableTableManager(
      $_db,
      $_db.dataRecords,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dataRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrintJobsTable, List<PrintJob>>
  _printJobsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.printJobs,
    aliasName: 'data_sources__id__print_jobs__source_id',
  );

  $$PrintJobsTableProcessedTableManager get printJobsRefs {
    final manager = $$PrintJobsTableTableManager(
      $_db,
      $_db.printJobs,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printJobsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DataSourcesTableFilterComposer
    extends Composer<_$AppDatabase, $DataSourcesTable> {
  $$DataSourcesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get columnMapJson => $composableBuilder(
    column: $table.columnMapJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> dataRecordsRefs(
    Expression<bool> Function($$DataRecordsTableFilterComposer f) f,
  ) {
    final $$DataRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dataRecords,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataRecordsTableFilterComposer(
            $db: $db,
            $table: $db.dataRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> printJobsRefs(
    Expression<bool> Function($$PrintJobsTableFilterComposer f) f,
  ) {
    final $$PrintJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableFilterComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DataSourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $DataSourcesTable> {
  $$DataSourcesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get columnMapJson => $composableBuilder(
    column: $table.columnMapJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DataSourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DataSourcesTable> {
  $$DataSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
    column: $table.configJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get columnMapJson => $composableBuilder(
    column: $table.columnMapJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get importedAt => $composableBuilder(
    column: $table.importedAt,
    builder: (column) => column,
  );

  Expression<T> dataRecordsRefs<T extends Object>(
    Expression<T> Function($$DataRecordsTableAnnotationComposer a) f,
  ) {
    final $$DataRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dataRecords,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.dataRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> printJobsRefs<T extends Object>(
    Expression<T> Function($$PrintJobsTableAnnotationComposer a) f,
  ) {
    final $$PrintJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DataSourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DataSourcesTable,
          DataSource,
          $$DataSourcesTableFilterComposer,
          $$DataSourcesTableOrderingComposer,
          $$DataSourcesTableAnnotationComposer,
          $$DataSourcesTableCreateCompanionBuilder,
          $$DataSourcesTableUpdateCompanionBuilder,
          (DataSource, $$DataSourcesTableReferences),
          DataSource,
          PrefetchHooks Function({bool dataRecordsRefs, bool printJobsRefs})
        > {
  $$DataSourcesTableTableManager(_$AppDatabase db, $DataSourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DataSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DataSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DataSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> configJson = const Value.absent(),
                Value<String> columnMapJson = const Value.absent(),
                Value<DateTime?> importedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DataSourcesCompanion(
                id: id,
                name: name,
                type: type,
                configJson: configJson,
                columnMapJson: columnMapJson,
                importedAt: importedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String type,
                Value<String> configJson = const Value.absent(),
                Value<String> columnMapJson = const Value.absent(),
                Value<DateTime?> importedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DataSourcesCompanion.insert(
                id: id,
                name: name,
                type: type,
                configJson: configJson,
                columnMapJson: columnMapJson,
                importedAt: importedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DataSourcesTable, DataSource>(table),
                  $$DataSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({dataRecordsRefs = false, printJobsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (dataRecordsRefs) db.dataRecords,
                    if (printJobsRefs) db.printJobs,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (dataRecordsRefs)
                        await $_getPrefetchedDataByColumns<
                          DataSource,
                          $DataSourcesTable,
                          DataRecord,
                          $DataRecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DataSourcesTableReferences
                              ._dataRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DataSourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).dataRecordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                      if (printJobsRefs)
                        await $_getPrefetchedDataByColumns<
                          DataSource,
                          $DataSourcesTable,
                          PrintJob,
                          $PrintJobsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DataSourcesTableReferences
                              ._printJobsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DataSourcesTableReferences(
                                db,
                                table,
                                p0,
                              ).printJobsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DataSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DataSourcesTable,
      DataSource,
      $$DataSourcesTableFilterComposer,
      $$DataSourcesTableOrderingComposer,
      $$DataSourcesTableAnnotationComposer,
      $$DataSourcesTableCreateCompanionBuilder,
      $$DataSourcesTableUpdateCompanionBuilder,
      (DataSource, $$DataSourcesTableReferences),
      DataSource,
      PrefetchHooks Function({bool dataRecordsRefs, bool printJobsRefs})
    >;
typedef $$DataRecordsTableCreateCompanionBuilder =
    DataRecordsCompanion Function({
      Value<int> id,
      required String sourceId,
      required int rowNo,
      required String payloadJson,
      Value<bool> valid,
      Value<String> errorsJson,
    });
typedef $$DataRecordsTableUpdateCompanionBuilder =
    DataRecordsCompanion Function({
      Value<int> id,
      Value<String> sourceId,
      Value<int> rowNo,
      Value<String> payloadJson,
      Value<bool> valid,
      Value<String> errorsJson,
    });

final class $$DataRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $DataRecordsTable, DataRecord> {
  $$DataRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DataSourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.dataSources.createAlias('data_records__source_id__data_sources__id');

  $$DataSourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$DataSourcesTableTableManager(
      $_db,
      $_db.dataSources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PrintJobItemsTable, List<PrintJobItem>>
  _printJobItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.printJobItems,
    aliasName: 'data_records__id__print_job_items__record_id',
  );

  $$PrintJobItemsTableProcessedTableManager get printJobItemsRefs {
    final manager = $$PrintJobItemsTableTableManager(
      $_db,
      $_db.printJobItems,
    ).filter((f) => f.recordId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_printJobItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DataRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DataRecordsTable> {
  $$DataRecordsTableFilterComposer({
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

  ColumnFilters<int> get rowNo => $composableBuilder(
    column: $table.rowNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get valid => $composableBuilder(
    column: $table.valid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorsJson => $composableBuilder(
    column: $table.errorsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$DataSourcesTableFilterComposer get sourceId {
    final $$DataSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dataSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataSourcesTableFilterComposer(
            $db: $db,
            $table: $db.dataSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> printJobItemsRefs(
    Expression<bool> Function($$PrintJobItemsTableFilterComposer f) f,
  ) {
    final $$PrintJobItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobItems,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobItemsTableFilterComposer(
            $db: $db,
            $table: $db.printJobItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DataRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DataRecordsTable> {
  $$DataRecordsTableOrderingComposer({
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

  ColumnOrderings<int> get rowNo => $composableBuilder(
    column: $table.rowNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get valid => $composableBuilder(
    column: $table.valid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorsJson => $composableBuilder(
    column: $table.errorsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$DataSourcesTableOrderingComposer get sourceId {
    final $$DataSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dataSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.dataSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DataRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DataRecordsTable> {
  $$DataRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get rowNo =>
      $composableBuilder(column: $table.rowNo, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get valid =>
      $composableBuilder(column: $table.valid, builder: (column) => column);

  GeneratedColumn<String> get errorsJson => $composableBuilder(
    column: $table.errorsJson,
    builder: (column) => column,
  );

  $$DataSourcesTableAnnotationComposer get sourceId {
    final $$DataSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dataSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.dataSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> printJobItemsRefs<T extends Object>(
    Expression<T> Function($$PrintJobItemsTableAnnotationComposer a) f,
  ) {
    final $$PrintJobItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobItems,
      getReferencedColumn: (t) => t.recordId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.printJobItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DataRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DataRecordsTable,
          DataRecord,
          $$DataRecordsTableFilterComposer,
          $$DataRecordsTableOrderingComposer,
          $$DataRecordsTableAnnotationComposer,
          $$DataRecordsTableCreateCompanionBuilder,
          $$DataRecordsTableUpdateCompanionBuilder,
          (DataRecord, $$DataRecordsTableReferences),
          DataRecord,
          PrefetchHooks Function({bool sourceId, bool printJobItemsRefs})
        > {
  $$DataRecordsTableTableManager(_$AppDatabase db, $DataRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DataRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DataRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DataRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<int> rowNo = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<bool> valid = const Value.absent(),
                Value<String> errorsJson = const Value.absent(),
              }) => DataRecordsCompanion(
                id: id,
                sourceId: sourceId,
                rowNo: rowNo,
                payloadJson: payloadJson,
                valid: valid,
                errorsJson: errorsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String sourceId,
                required int rowNo,
                required String payloadJson,
                Value<bool> valid = const Value.absent(),
                Value<String> errorsJson = const Value.absent(),
              }) => DataRecordsCompanion.insert(
                id: id,
                sourceId: sourceId,
                rowNo: rowNo,
                payloadJson: payloadJson,
                valid: valid,
                errorsJson: errorsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DataRecordsTable, DataRecord>(table),
                  $$DataRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sourceId = false, printJobItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (printJobItemsRefs) db.printJobItems,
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
                        if (sourceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sourceId,
                                    referencedTable:
                                        $$DataRecordsTableReferences
                                            ._sourceIdTable(db),
                                    referencedColumn:
                                        $$DataRecordsTableReferences
                                            ._sourceIdTable(db)
                                            .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (printJobItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          DataRecord,
                          $DataRecordsTable,
                          PrintJobItem,
                          $PrintJobItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DataRecordsTableReferences
                              ._printJobItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DataRecordsTableReferences(
                                db,
                                table,
                                p0,
                              ).printJobItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'record_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DataRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DataRecordsTable,
      DataRecord,
      $$DataRecordsTableFilterComposer,
      $$DataRecordsTableOrderingComposer,
      $$DataRecordsTableAnnotationComposer,
      $$DataRecordsTableCreateCompanionBuilder,
      $$DataRecordsTableUpdateCompanionBuilder,
      (DataRecord, $$DataRecordsTableReferences),
      DataRecord,
      PrefetchHooks Function({bool sourceId, bool printJobItemsRefs})
    >;
typedef $$ProductsTableCreateCompanionBuilder =
    ProductsCompanion Function({
      required String id,
      required String sku,
      required String nameAr,
      Value<String?> nameEn,
      required int priceMinor,
      required String currency,
      Value<String?> unit,
      Value<String?> barcode,
      Value<String> source,
      Value<String?> externalRef,
      Value<int?> expiryDays,
      Value<String?> notes,
      Value<String?> imageAssetId,
      Value<DateTime?> updatedAt,
      Value<String?> defaultTemplateId,
      Value<int> rowid,
    });
typedef $$ProductsTableUpdateCompanionBuilder =
    ProductsCompanion Function({
      Value<String> id,
      Value<String> sku,
      Value<String> nameAr,
      Value<String?> nameEn,
      Value<int> priceMinor,
      Value<String> currency,
      Value<String?> unit,
      Value<String?> barcode,
      Value<String> source,
      Value<String?> externalRef,
      Value<int?> expiryDays,
      Value<String?> notes,
      Value<String?> imageAssetId,
      Value<DateTime?> updatedAt,
      Value<String?> defaultTemplateId,
      Value<int> rowid,
    });

final class $$ProductsTableReferences
    extends BaseReferences<_$AppDatabase, $ProductsTable, Product> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductBatchesTable, List<ProductBatche>>
  _productBatchesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.productBatches,
    aliasName: 'products__id__product_batches__product_id',
  );

  $$ProductBatchesTableProcessedTableManager get productBatchesRefs {
    final manager = $$ProductBatchesTableTableManager(
      $_db,
      $_db.productBatches,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productBatchesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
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

  ColumnFilters<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expiryDays => $composableBuilder(
    column: $table.expiryDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageAssetId => $composableBuilder(
    column: $table.imageAssetId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultTemplateId => $composableBuilder(
    column: $table.defaultTemplateId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productBatchesRefs(
    Expression<bool> Function($$ProductBatchesTableFilterComposer f) f,
  ) {
    final $$ProductBatchesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableFilterComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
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

  ColumnOrderings<String> get sku => $composableBuilder(
    column: $table.sku,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameAr => $composableBuilder(
    column: $table.nameAr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expiryDays => $composableBuilder(
    column: $table.expiryDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageAssetId => $composableBuilder(
    column: $table.imageAssetId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultTemplateId => $composableBuilder(
    column: $table.defaultTemplateId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sku =>
      $composableBuilder(column: $table.sku, builder: (column) => column);

  GeneratedColumn<String> get nameAr =>
      $composableBuilder(column: $table.nameAr, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalRef => $composableBuilder(
    column: $table.externalRef,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expiryDays => $composableBuilder(
    column: $table.expiryDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get imageAssetId => $composableBuilder(
    column: $table.imageAssetId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get defaultTemplateId => $composableBuilder(
    column: $table.defaultTemplateId,
    builder: (column) => column,
  );

  Expression<T> productBatchesRefs<T extends Object>(
    Expression<T> Function($$ProductBatchesTableAnnotationComposer a) f,
  ) {
    final $$ProductBatchesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productBatches,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductBatchesTableAnnotationComposer(
            $db: $db,
            $table: $db.productBatches,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, $$ProductsTableReferences),
          Product,
          PrefetchHooks Function({bool productBatchesRefs})
        > {
  $$ProductsTableTableManager(_$AppDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sku = const Value.absent(),
                Value<String> nameAr = const Value.absent(),
                Value<String?> nameEn = const Value.absent(),
                Value<int> priceMinor = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> unit = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalRef = const Value.absent(),
                Value<int?> expiryDays = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> imageAssetId = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> defaultTemplateId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                sku: sku,
                nameAr: nameAr,
                nameEn: nameEn,
                priceMinor: priceMinor,
                currency: currency,
                unit: unit,
                barcode: barcode,
                source: source,
                externalRef: externalRef,
                expiryDays: expiryDays,
                notes: notes,
                imageAssetId: imageAssetId,
                updatedAt: updatedAt,
                defaultTemplateId: defaultTemplateId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sku,
                required String nameAr,
                Value<String?> nameEn = const Value.absent(),
                required int priceMinor,
                required String currency,
                Value<String?> unit = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalRef = const Value.absent(),
                Value<int?> expiryDays = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> imageAssetId = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> defaultTemplateId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                sku: sku,
                nameAr: nameAr,
                nameEn: nameEn,
                priceMinor: priceMinor,
                currency: currency,
                unit: unit,
                barcode: barcode,
                source: source,
                externalRef: externalRef,
                expiryDays: expiryDays,
                notes: notes,
                imageAssetId: imageAssetId,
                updatedAt: updatedAt,
                defaultTemplateId: defaultTemplateId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, Product>(table),
                  $$ProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productBatchesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (productBatchesRefs) db.productBatches,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (productBatchesRefs)
                    await $_getPrefetchedDataByColumns<
                      Product,
                      $ProductsTable,
                      ProductBatche,
                      $ProductBatchesTable
                    >(
                      currentTable: table,
                      referencedTable: $$ProductsTableReferences
                          ._productBatchesRefsTable(db),
                      managerFromTypedResult: (p0) => $$ProductsTableReferences(
                        db,
                        table,
                        p0,
                      ).productBatchesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'product_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, $$ProductsTableReferences),
      Product,
      PrefetchHooks Function({bool productBatchesRefs})
    >;
typedef $$ProductBatchesTableCreateCompanionBuilder =
    ProductBatchesCompanion Function({
      required String id,
      required String productId,
      Value<String?> batchNo,
      required DateTime expiry,
      Value<int?> quantity,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$ProductBatchesTableUpdateCompanionBuilder =
    ProductBatchesCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String?> batchNo,
      Value<DateTime> expiry,
      Value<int?> quantity,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ProductBatchesTableReferences
    extends BaseReferences<_$AppDatabase, $ProductBatchesTable, ProductBatche> {
  $$ProductBatchesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$AppDatabase db) =>
      db.products.createAlias('product_batches__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProductBatchesTableFilterComposer
    extends Composer<_$AppDatabase, $ProductBatchesTable> {
  $$ProductBatchesTableFilterComposer({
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

  ColumnFilters<String> get batchNo => $composableBuilder(
    column: $table.batchNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiry => $composableBuilder(
    column: $table.expiry,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductBatchesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProductBatchesTable> {
  $$ProductBatchesTableOrderingComposer({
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

  ColumnOrderings<String> get batchNo => $composableBuilder(
    column: $table.batchNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiry => $composableBuilder(
    column: $table.expiry,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductBatchesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProductBatchesTable> {
  $$ProductBatchesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get batchNo =>
      $composableBuilder(column: $table.batchNo, builder: (column) => column);

  GeneratedColumn<DateTime> get expiry =>
      $composableBuilder(column: $table.expiry, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductBatchesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProductBatchesTable,
          ProductBatche,
          $$ProductBatchesTableFilterComposer,
          $$ProductBatchesTableOrderingComposer,
          $$ProductBatchesTableAnnotationComposer,
          $$ProductBatchesTableCreateCompanionBuilder,
          $$ProductBatchesTableUpdateCompanionBuilder,
          (ProductBatche, $$ProductBatchesTableReferences),
          ProductBatche,
          PrefetchHooks Function({bool productId})
        > {
  $$ProductBatchesTableTableManager(
    _$AppDatabase db,
    $ProductBatchesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductBatchesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductBatchesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductBatchesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String?> batchNo = const Value.absent(),
                Value<DateTime> expiry = const Value.absent(),
                Value<int?> quantity = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductBatchesCompanion(
                id: id,
                productId: productId,
                batchNo: batchNo,
                expiry: expiry,
                quantity: quantity,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                Value<String?> batchNo = const Value.absent(),
                required DateTime expiry,
                Value<int?> quantity = const Value.absent(),
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => ProductBatchesCompanion.insert(
                id: id,
                productId: productId,
                batchNo: batchNo,
                expiry: expiry,
                quantity: quantity,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductBatchesTable, ProductBatche>(table),
                  $$ProductBatchesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({productId = false}) {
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
                    if (productId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.productId,
                                referencedTable: $$ProductBatchesTableReferences
                                    ._productIdTable(db),
                                referencedColumn:
                                    $$ProductBatchesTableReferences
                                        ._productIdTable(db)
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

typedef $$ProductBatchesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProductBatchesTable,
      ProductBatche,
      $$ProductBatchesTableFilterComposer,
      $$ProductBatchesTableOrderingComposer,
      $$ProductBatchesTableAnnotationComposer,
      $$ProductBatchesTableCreateCompanionBuilder,
      $$ProductBatchesTableUpdateCompanionBuilder,
      (ProductBatche, $$ProductBatchesTableReferences),
      ProductBatche,
      PrefetchHooks Function({bool productId})
    >;
typedef $$PrintJobsTableCreateCompanionBuilder =
    PrintJobsCompanion Function({
      required String id,
      required String designId,
      required int revisionNo,
      Value<String?> printerId,
      required String profileSnapshotJson,
      Value<String?> sourceId,
      required int recordCount,
      required int copies,
      Value<String?> pathUsed,
      Value<String?> payloadSha256,
      required String status,
      Value<String?> error,
      required DateTime createdAt,
      Value<DateTime?> finishedAt,
      Value<int> rowid,
    });
typedef $$PrintJobsTableUpdateCompanionBuilder =
    PrintJobsCompanion Function({
      Value<String> id,
      Value<String> designId,
      Value<int> revisionNo,
      Value<String?> printerId,
      Value<String> profileSnapshotJson,
      Value<String?> sourceId,
      Value<int> recordCount,
      Value<int> copies,
      Value<String?> pathUsed,
      Value<String?> payloadSha256,
      Value<String> status,
      Value<String?> error,
      Value<DateTime> createdAt,
      Value<DateTime?> finishedAt,
      Value<int> rowid,
    });

final class $$PrintJobsTableReferences
    extends BaseReferences<_$AppDatabase, $PrintJobsTable, PrintJob> {
  $$PrintJobsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DesignsTable _designIdTable(_$AppDatabase db) =>
      db.designs.createAlias('print_jobs__design_id__designs__id');

  $$DesignsTableProcessedTableManager get designId {
    final $_column = $_itemColumn<String>('design_id')!;

    final manager = $$DesignsTableTableManager(
      $_db,
      $_db.designs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_designIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PrintersTable _printerIdTable(_$AppDatabase db) =>
      db.printers.createAlias('print_jobs__printer_id__printers__id');

  $$PrintersTableProcessedTableManager? get printerId {
    final $_column = $_itemColumn<String>('printer_id');
    if ($_column == null) return null;
    final manager = $$PrintersTableTableManager(
      $_db,
      $_db.printers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_printerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DataSourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.dataSources.createAlias('print_jobs__source_id__data_sources__id');

  $$DataSourcesTableProcessedTableManager? get sourceId {
    final $_column = $_itemColumn<String>('source_id');
    if ($_column == null) return null;
    final manager = $$DataSourcesTableTableManager(
      $_db,
      $_db.dataSources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PrintJobItemsTable, List<PrintJobItem>>
  _printJobItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.printJobItems,
    aliasName: 'print_jobs__id__print_job_items__job_id',
  );

  $$PrintJobItemsTableProcessedTableManager get printJobItemsRefs {
    final manager = $$PrintJobItemsTableTableManager(
      $_db,
      $_db.printJobItems,
    ).filter((f) => f.jobId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_printJobItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PrintJobsTableFilterComposer
    extends Composer<_$AppDatabase, $PrintJobsTable> {
  $$PrintJobsTableFilterComposer({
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

  ColumnFilters<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profileSnapshotJson => $composableBuilder(
    column: $table.profileSnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get copies => $composableBuilder(
    column: $table.copies,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pathUsed => $composableBuilder(
    column: $table.pathUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DesignsTableFilterComposer get designId {
    final $$DesignsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableFilterComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PrintersTableFilterComposer get printerId {
    final $$PrintersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printerId,
      referencedTable: $db.printers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintersTableFilterComposer(
            $db: $db,
            $table: $db.printers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DataSourcesTableFilterComposer get sourceId {
    final $$DataSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dataSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataSourcesTableFilterComposer(
            $db: $db,
            $table: $db.dataSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> printJobItemsRefs(
    Expression<bool> Function($$PrintJobItemsTableFilterComposer f) f,
  ) {
    final $$PrintJobItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobItems,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobItemsTableFilterComposer(
            $db: $db,
            $table: $db.printJobItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PrintJobsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrintJobsTable> {
  $$PrintJobsTableOrderingComposer({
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

  ColumnOrderings<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profileSnapshotJson => $composableBuilder(
    column: $table.profileSnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get copies => $composableBuilder(
    column: $table.copies,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pathUsed => $composableBuilder(
    column: $table.pathUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DesignsTableOrderingComposer get designId {
    final $$DesignsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableOrderingComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PrintersTableOrderingComposer get printerId {
    final $$PrintersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printerId,
      referencedTable: $db.printers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintersTableOrderingComposer(
            $db: $db,
            $table: $db.printers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DataSourcesTableOrderingComposer get sourceId {
    final $$DataSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dataSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.dataSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrintJobsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrintJobsTable> {
  $$PrintJobsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNo => $composableBuilder(
    column: $table.revisionNo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profileSnapshotJson => $composableBuilder(
    column: $table.profileSnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordCount => $composableBuilder(
    column: $table.recordCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get copies =>
      $composableBuilder(column: $table.copies, builder: (column) => column);

  GeneratedColumn<String> get pathUsed =>
      $composableBuilder(column: $table.pathUsed, builder: (column) => column);

  GeneratedColumn<String> get payloadSha256 => $composableBuilder(
    column: $table.payloadSha256,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  $$DesignsTableAnnotationComposer get designId {
    final $$DesignsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.designId,
      referencedTable: $db.designs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DesignsTableAnnotationComposer(
            $db: $db,
            $table: $db.designs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PrintersTableAnnotationComposer get printerId {
    final $$PrintersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.printerId,
      referencedTable: $db.printers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintersTableAnnotationComposer(
            $db: $db,
            $table: $db.printers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DataSourcesTableAnnotationComposer get sourceId {
    final $$DataSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.dataSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.dataSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> printJobItemsRefs<T extends Object>(
    Expression<T> Function($$PrintJobItemsTableAnnotationComposer a) f,
  ) {
    final $$PrintJobItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.printJobItems,
      getReferencedColumn: (t) => t.jobId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.printJobItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PrintJobsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrintJobsTable,
          PrintJob,
          $$PrintJobsTableFilterComposer,
          $$PrintJobsTableOrderingComposer,
          $$PrintJobsTableAnnotationComposer,
          $$PrintJobsTableCreateCompanionBuilder,
          $$PrintJobsTableUpdateCompanionBuilder,
          (PrintJob, $$PrintJobsTableReferences),
          PrintJob,
          PrefetchHooks Function({
            bool designId,
            bool printerId,
            bool sourceId,
            bool printJobItemsRefs,
          })
        > {
  $$PrintJobsTableTableManager(_$AppDatabase db, $PrintJobsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrintJobsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrintJobsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrintJobsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> designId = const Value.absent(),
                Value<int> revisionNo = const Value.absent(),
                Value<String?> printerId = const Value.absent(),
                Value<String> profileSnapshotJson = const Value.absent(),
                Value<String?> sourceId = const Value.absent(),
                Value<int> recordCount = const Value.absent(),
                Value<int> copies = const Value.absent(),
                Value<String?> pathUsed = const Value.absent(),
                Value<String?> payloadSha256 = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> error = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrintJobsCompanion(
                id: id,
                designId: designId,
                revisionNo: revisionNo,
                printerId: printerId,
                profileSnapshotJson: profileSnapshotJson,
                sourceId: sourceId,
                recordCount: recordCount,
                copies: copies,
                pathUsed: pathUsed,
                payloadSha256: payloadSha256,
                status: status,
                error: error,
                createdAt: createdAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String designId,
                required int revisionNo,
                Value<String?> printerId = const Value.absent(),
                required String profileSnapshotJson,
                Value<String?> sourceId = const Value.absent(),
                required int recordCount,
                required int copies,
                Value<String?> pathUsed = const Value.absent(),
                Value<String?> payloadSha256 = const Value.absent(),
                required String status,
                Value<String?> error = const Value.absent(),
                required DateTime createdAt,
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PrintJobsCompanion.insert(
                id: id,
                designId: designId,
                revisionNo: revisionNo,
                printerId: printerId,
                profileSnapshotJson: profileSnapshotJson,
                sourceId: sourceId,
                recordCount: recordCount,
                copies: copies,
                pathUsed: pathUsed,
                payloadSha256: payloadSha256,
                status: status,
                error: error,
                createdAt: createdAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrintJobsTable, PrintJob>(table),
                  $$PrintJobsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                designId = false,
                printerId = false,
                sourceId = false,
                printJobItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (printJobItemsRefs) db.printJobItems,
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
                        if (designId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.designId,
                                    referencedTable: $$PrintJobsTableReferences
                                        ._designIdTable(db),
                                    referencedColumn: $$PrintJobsTableReferences
                                        ._designIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (printerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.printerId,
                                    referencedTable: $$PrintJobsTableReferences
                                        ._printerIdTable(db),
                                    referencedColumn: $$PrintJobsTableReferences
                                        ._printerIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (sourceId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.sourceId,
                                    referencedTable: $$PrintJobsTableReferences
                                        ._sourceIdTable(db),
                                    referencedColumn: $$PrintJobsTableReferences
                                        ._sourceIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (printJobItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          PrintJob,
                          $PrintJobsTable,
                          PrintJobItem,
                          $PrintJobItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PrintJobsTableReferences
                              ._printJobItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PrintJobsTableReferences(
                                db,
                                table,
                                p0,
                              ).printJobItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'job_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PrintJobsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrintJobsTable,
      PrintJob,
      $$PrintJobsTableFilterComposer,
      $$PrintJobsTableOrderingComposer,
      $$PrintJobsTableAnnotationComposer,
      $$PrintJobsTableCreateCompanionBuilder,
      $$PrintJobsTableUpdateCompanionBuilder,
      (PrintJob, $$PrintJobsTableReferences),
      PrintJob,
      PrefetchHooks Function({
        bool designId,
        bool printerId,
        bool sourceId,
        bool printJobItemsRefs,
      })
    >;
typedef $$PrintJobItemsTableCreateCompanionBuilder =
    PrintJobItemsCompanion Function({
      Value<int> id,
      required String jobId,
      Value<int?> recordId,
      required String status,
    });
typedef $$PrintJobItemsTableUpdateCompanionBuilder =
    PrintJobItemsCompanion Function({
      Value<int> id,
      Value<String> jobId,
      Value<int?> recordId,
      Value<String> status,
    });

final class $$PrintJobItemsTableReferences
    extends BaseReferences<_$AppDatabase, $PrintJobItemsTable, PrintJobItem> {
  $$PrintJobItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PrintJobsTable _jobIdTable(_$AppDatabase db) =>
      db.printJobs.createAlias('print_job_items__job_id__print_jobs__id');

  $$PrintJobsTableProcessedTableManager get jobId {
    final $_column = $_itemColumn<String>('job_id')!;

    final manager = $$PrintJobsTableTableManager(
      $_db,
      $_db.printJobs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_jobIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DataRecordsTable _recordIdTable(_$AppDatabase db) => db.dataRecords
      .createAlias('print_job_items__record_id__data_records__id');

  $$DataRecordsTableProcessedTableManager? get recordId {
    final $_column = $_itemColumn<int>('record_id');
    if ($_column == null) return null;
    final manager = $$DataRecordsTableTableManager(
      $_db,
      $_db.dataRecords,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recordIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PrintJobItemsTableFilterComposer
    extends Composer<_$AppDatabase, $PrintJobItemsTable> {
  $$PrintJobItemsTableFilterComposer({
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

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  $$PrintJobsTableFilterComposer get jobId {
    final $$PrintJobsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableFilterComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DataRecordsTableFilterComposer get recordId {
    final $$DataRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.dataRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataRecordsTableFilterComposer(
            $db: $db,
            $table: $db.dataRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrintJobItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $PrintJobItemsTable> {
  $$PrintJobItemsTableOrderingComposer({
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

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  $$PrintJobsTableOrderingComposer get jobId {
    final $$PrintJobsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableOrderingComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DataRecordsTableOrderingComposer get recordId {
    final $$DataRecordsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.dataRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataRecordsTableOrderingComposer(
            $db: $db,
            $table: $db.dataRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrintJobItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PrintJobItemsTable> {
  $$PrintJobItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  $$PrintJobsTableAnnotationComposer get jobId {
    final $$PrintJobsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.jobId,
      referencedTable: $db.printJobs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintJobsTableAnnotationComposer(
            $db: $db,
            $table: $db.printJobs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DataRecordsTableAnnotationComposer get recordId {
    final $$DataRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.recordId,
      referencedTable: $db.dataRecords,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DataRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.dataRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrintJobItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PrintJobItemsTable,
          PrintJobItem,
          $$PrintJobItemsTableFilterComposer,
          $$PrintJobItemsTableOrderingComposer,
          $$PrintJobItemsTableAnnotationComposer,
          $$PrintJobItemsTableCreateCompanionBuilder,
          $$PrintJobItemsTableUpdateCompanionBuilder,
          (PrintJobItem, $$PrintJobItemsTableReferences),
          PrintJobItem,
          PrefetchHooks Function({bool jobId, bool recordId})
        > {
  $$PrintJobItemsTableTableManager(_$AppDatabase db, $PrintJobItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrintJobItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrintJobItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrintJobItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> jobId = const Value.absent(),
                Value<int?> recordId = const Value.absent(),
                Value<String> status = const Value.absent(),
              }) => PrintJobItemsCompanion(
                id: id,
                jobId: jobId,
                recordId: recordId,
                status: status,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String jobId,
                Value<int?> recordId = const Value.absent(),
                required String status,
              }) => PrintJobItemsCompanion.insert(
                id: id,
                jobId: jobId,
                recordId: recordId,
                status: status,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrintJobItemsTable, PrintJobItem>(table),
                  $$PrintJobItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({jobId = false, recordId = false}) {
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
                    if (jobId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.jobId,
                                referencedTable: $$PrintJobItemsTableReferences
                                    ._jobIdTable(db),
                                referencedColumn: $$PrintJobItemsTableReferences
                                    ._jobIdTable(db)
                                    .id,
                              )
                              as T;
                    }
                    if (recordId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.recordId,
                                referencedTable: $$PrintJobItemsTableReferences
                                    ._recordIdTable(db),
                                referencedColumn: $$PrintJobItemsTableReferences
                                    ._recordIdTable(db)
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

typedef $$PrintJobItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PrintJobItemsTable,
      PrintJobItem,
      $$PrintJobItemsTableFilterComposer,
      $$PrintJobItemsTableOrderingComposer,
      $$PrintJobItemsTableAnnotationComposer,
      $$PrintJobItemsTableCreateCompanionBuilder,
      $$PrintJobItemsTableUpdateCompanionBuilder,
      (PrintJobItem, $$PrintJobItemsTableReferences),
      PrintJobItem,
      PrefetchHooks Function({bool jobId, bool recordId})
    >;
typedef $$AuditLogTableCreateCompanionBuilder =
    AuditLogCompanion Function({
      Value<int> id,
      required DateTime at,
      required String actor,
      required String action,
      required String entity,
      Value<String?> entityId,
      Value<String> detailsJson,
    });
typedef $$AuditLogTableUpdateCompanionBuilder =
    AuditLogCompanion Function({
      Value<int> id,
      Value<DateTime> at,
      Value<String> actor,
      Value<String> action,
      Value<String> entity,
      Value<String?> entityId,
      Value<String> detailsJson,
    });

class $$AuditLogTableFilterComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableFilterComposer({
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

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditLogTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableOrderingComposer({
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

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get actor => $composableBuilder(
    column: $table.actor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entity => $composableBuilder(
    column: $table.entity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entityId => $composableBuilder(
    column: $table.entityId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditLogTable> {
  $$AuditLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get actor =>
      $composableBuilder(column: $table.actor, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get entity =>
      $composableBuilder(column: $table.entity, builder: (column) => column);

  GeneratedColumn<String> get entityId =>
      $composableBuilder(column: $table.entityId, builder: (column) => column);

  GeneratedColumn<String> get detailsJson => $composableBuilder(
    column: $table.detailsJson,
    builder: (column) => column,
  );
}

class $$AuditLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditLogTable,
          AuditLogData,
          $$AuditLogTableFilterComposer,
          $$AuditLogTableOrderingComposer,
          $$AuditLogTableAnnotationComposer,
          $$AuditLogTableCreateCompanionBuilder,
          $$AuditLogTableUpdateCompanionBuilder,
          (
            AuditLogData,
            BaseReferences<_$AppDatabase, $AuditLogTable, AuditLogData>,
          ),
          AuditLogData,
          PrefetchHooks Function()
        > {
  $$AuditLogTableTableManager(_$AppDatabase db, $AuditLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<String> actor = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<String> entity = const Value.absent(),
                Value<String?> entityId = const Value.absent(),
                Value<String> detailsJson = const Value.absent(),
              }) => AuditLogCompanion(
                id: id,
                at: at,
                actor: actor,
                action: action,
                entity: entity,
                entityId: entityId,
                detailsJson: detailsJson,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime at,
                required String actor,
                required String action,
                required String entity,
                Value<String?> entityId = const Value.absent(),
                Value<String> detailsJson = const Value.absent(),
              }) => AuditLogCompanion.insert(
                id: id,
                at: at,
                actor: actor,
                action: action,
                entity: entity,
                entityId: entityId,
                detailsJson: detailsJson,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AuditLogTable, AuditLogData>(table),
                  BaseReferences<_$AppDatabase, $AuditLogTable, AuditLogData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditLogTable,
      AuditLogData,
      $$AuditLogTableFilterComposer,
      $$AuditLogTableOrderingComposer,
      $$AuditLogTableAnnotationComposer,
      $$AuditLogTableCreateCompanionBuilder,
      $$AuditLogTableUpdateCompanionBuilder,
      (
        AuditLogData,
        BaseReferences<_$AppDatabase, $AuditLogTable, AuditLogData>,
      ),
      AuditLogData,
      PrefetchHooks Function()
    >;
typedef $$ConsentsTableCreateCompanionBuilder =
    ConsentsCompanion Function({
      Value<int> id,
      required String scope,
      required bool granted,
      required DateTime at,
    });
typedef $$ConsentsTableUpdateCompanionBuilder =
    ConsentsCompanion Function({
      Value<int> id,
      Value<String> scope,
      Value<bool> granted,
      Value<DateTime> at,
    });

class $$ConsentsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableFilterComposer({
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

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableOrderingComposer({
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

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get granted => $composableBuilder(
    column: $table.granted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);

  GeneratedColumn<bool> get granted =>
      $composableBuilder(column: $table.granted, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);
}

class $$ConsentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsentsTable,
          Consent,
          $$ConsentsTableFilterComposer,
          $$ConsentsTableOrderingComposer,
          $$ConsentsTableAnnotationComposer,
          $$ConsentsTableCreateCompanionBuilder,
          $$ConsentsTableUpdateCompanionBuilder,
          (Consent, BaseReferences<_$AppDatabase, $ConsentsTable, Consent>),
          Consent,
          PrefetchHooks Function()
        > {
  $$ConsentsTableTableManager(_$AppDatabase db, $ConsentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> scope = const Value.absent(),
                Value<bool> granted = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
              }) => ConsentsCompanion(
                id: id,
                scope: scope,
                granted: granted,
                at: at,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String scope,
                required bool granted,
                required DateTime at,
              }) => ConsentsCompanion.insert(
                id: id,
                scope: scope,
                granted: granted,
                at: at,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsentsTable, Consent>(table),
                  BaseReferences<_$AppDatabase, $ConsentsTable, Consent>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConsentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsentsTable,
      Consent,
      $$ConsentsTableFilterComposer,
      $$ConsentsTableOrderingComposer,
      $$ConsentsTableAnnotationComposer,
      $$ConsentsTableCreateCompanionBuilder,
      $$ConsentsTableUpdateCompanionBuilder,
      (Consent, BaseReferences<_$AppDatabase, $ConsentsTable, Consent>),
      Consent,
      PrefetchHooks Function()
    >;
typedef $$IntegrationLinksTableCreateCompanionBuilder =
    IntegrationLinksCompanion Function({
      Value<int> id,
      required String system,
      required String externalId,
      required String localEntity,
      required String localId,
      Value<DateTime?> syncedAt,
    });
typedef $$IntegrationLinksTableUpdateCompanionBuilder =
    IntegrationLinksCompanion Function({
      Value<int> id,
      Value<String> system,
      Value<String> externalId,
      Value<String> localEntity,
      Value<String> localId,
      Value<DateTime?> syncedAt,
    });

class $$IntegrationLinksTableFilterComposer
    extends Composer<_$AppDatabase, $IntegrationLinksTable> {
  $$IntegrationLinksTableFilterComposer({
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

  ColumnFilters<String> get system => $composableBuilder(
    column: $table.system,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localEntity => $composableBuilder(
    column: $table.localEntity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IntegrationLinksTableOrderingComposer
    extends Composer<_$AppDatabase, $IntegrationLinksTable> {
  $$IntegrationLinksTableOrderingComposer({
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

  ColumnOrderings<String> get system => $composableBuilder(
    column: $table.system,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localEntity => $composableBuilder(
    column: $table.localEntity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
    column: $table.syncedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IntegrationLinksTableAnnotationComposer
    extends Composer<_$AppDatabase, $IntegrationLinksTable> {
  $$IntegrationLinksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get system =>
      $composableBuilder(column: $table.system, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localEntity => $composableBuilder(
    column: $table.localEntity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$IntegrationLinksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $IntegrationLinksTable,
          IntegrationLink,
          $$IntegrationLinksTableFilterComposer,
          $$IntegrationLinksTableOrderingComposer,
          $$IntegrationLinksTableAnnotationComposer,
          $$IntegrationLinksTableCreateCompanionBuilder,
          $$IntegrationLinksTableUpdateCompanionBuilder,
          (
            IntegrationLink,
            BaseReferences<
              _$AppDatabase,
              $IntegrationLinksTable,
              IntegrationLink
            >,
          ),
          IntegrationLink,
          PrefetchHooks Function()
        > {
  $$IntegrationLinksTableTableManager(
    _$AppDatabase db,
    $IntegrationLinksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IntegrationLinksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IntegrationLinksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IntegrationLinksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> system = const Value.absent(),
                Value<String> externalId = const Value.absent(),
                Value<String> localEntity = const Value.absent(),
                Value<String> localId = const Value.absent(),
                Value<DateTime?> syncedAt = const Value.absent(),
              }) => IntegrationLinksCompanion(
                id: id,
                system: system,
                externalId: externalId,
                localEntity: localEntity,
                localId: localId,
                syncedAt: syncedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String system,
                required String externalId,
                required String localEntity,
                required String localId,
                Value<DateTime?> syncedAt = const Value.absent(),
              }) => IntegrationLinksCompanion.insert(
                id: id,
                system: system,
                externalId: externalId,
                localEntity: localEntity,
                localId: localId,
                syncedAt: syncedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IntegrationLinksTable, IntegrationLink>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $IntegrationLinksTable,
                    IntegrationLink
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IntegrationLinksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $IntegrationLinksTable,
      IntegrationLink,
      $$IntegrationLinksTableFilterComposer,
      $$IntegrationLinksTableOrderingComposer,
      $$IntegrationLinksTableAnnotationComposer,
      $$IntegrationLinksTableCreateCompanionBuilder,
      $$IntegrationLinksTableUpdateCompanionBuilder,
      (
        IntegrationLink,
        BaseReferences<_$AppDatabase, $IntegrationLinksTable, IntegrationLink>,
      ),
      IntegrationLink,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String valueJson,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> valueJson,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valueJson => $composableBuilder(
    column: $table.valueJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> valueJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String valueJson,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                valueJson: valueJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$TemplateCategoriesTableTableManager get templateCategories =>
      $$TemplateCategoriesTableTableManager(_db, _db.templateCategories);
  $$DesignsTableTableManager get designs =>
      $$DesignsTableTableManager(_db, _db.designs);
  $$DesignRevisionsTableTableManager get designRevisions =>
      $$DesignRevisionsTableTableManager(_db, _db.designRevisions);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$PrintersTableTableManager get printers =>
      $$PrintersTableTableManager(_db, _db.printers);
  $$PrinterProfilesTableTableManager get printerProfiles =>
      $$PrinterProfilesTableTableManager(_db, _db.printerProfiles);
  $$DataSourcesTableTableManager get dataSources =>
      $$DataSourcesTableTableManager(_db, _db.dataSources);
  $$DataRecordsTableTableManager get dataRecords =>
      $$DataRecordsTableTableManager(_db, _db.dataRecords);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductBatchesTableTableManager get productBatches =>
      $$ProductBatchesTableTableManager(_db, _db.productBatches);
  $$PrintJobsTableTableManager get printJobs =>
      $$PrintJobsTableTableManager(_db, _db.printJobs);
  $$PrintJobItemsTableTableManager get printJobItems =>
      $$PrintJobItemsTableTableManager(_db, _db.printJobItems);
  $$AuditLogTableTableManager get auditLog =>
      $$AuditLogTableTableManager(_db, _db.auditLog);
  $$ConsentsTableTableManager get consents =>
      $$ConsentsTableTableManager(_db, _db.consents);
  $$IntegrationLinksTableTableManager get integrationLinks =>
      $$IntegrationLinksTableTableManager(_db, _db.integrationLinks);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
