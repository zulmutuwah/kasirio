// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'data_kasirio.dart';

// ignore_for_file: type=lint
class $TabelUsahaTable extends TabelUsaha
    with TableInfo<$TabelUsahaTable, Usaha> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelUsahaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelUsahaTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelUsahaTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelUsahaTable.$converterdihapusPadan);
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisUsaha?, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<JenisUsaha?>($TabelUsahaTable.$converterjenisn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    nama,
    jenis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usaha';
  @override
  VerificationContext validateIntegrity(
    Insertable<Usaha> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Usaha map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Usaha(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelUsahaTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelUsahaTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelUsahaTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jenis: $TabelUsahaTable.$converterjenisn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        ),
      ),
    );
  }

  @override
  $TabelUsahaTable createAlias(String alias) {
    return $TabelUsahaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<JenisUsaha, String> $converterjenis = const PengubahKode(
    JenisUsaha.values,
    cadangan: JenisUsaha.lainnya,
  );
  static TypeConverter<JenisUsaha?, String?> $converterjenisn =
      NullAwareTypeConverter.wrap($converterjenis);
  @override
  bool get isStrict => true;
}

class Usaha extends DataClass implements Insertable<Usaha> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String nama;
  final JenisUsaha? jenis;
  const Usaha({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.nama,
    this.jenis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelUsahaTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelUsahaTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelUsahaTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || jenis != null) {
      map['jenis'] = Variable<String>(
        $TabelUsahaTable.$converterjenisn.toSql(jenis),
      );
    }
    return map;
  }

  TabelUsahaCompanion toCompanion(bool nullToAbsent) {
    return TabelUsahaCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      nama: Value(nama),
      jenis: jenis == null && nullToAbsent
          ? const Value.absent()
          : Value(jenis),
    );
  }

  factory Usaha.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Usaha(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      nama: serializer.fromJson<String>(json['nama']),
      jenis: serializer.fromJson<JenisUsaha?>(json['jenis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'nama': serializer.toJson<String>(nama),
      'jenis': serializer.toJson<JenisUsaha?>(jenis),
    };
  }

  Usaha copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? nama,
    Value<JenisUsaha?> jenis = const Value.absent(),
  }) => Usaha(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    nama: nama ?? this.nama,
    jenis: jenis.present ? jenis.value : this.jenis,
  );
  Usaha copyWithCompanion(TabelUsahaCompanion data) {
    return Usaha(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      nama: data.nama.present ? data.nama.value : this.nama,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Usaha(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('nama: $nama, ')
          ..write('jenis: $jenis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, dibuatPada, diubahPada, dihapusPada, nama, jenis);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Usaha &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.nama == this.nama &&
          other.jenis == this.jenis);
}

class TabelUsahaCompanion extends UpdateCompanion<Usaha> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> nama;
  final Value<JenisUsaha?> jenis;
  final Value<int> rowid;
  const TabelUsahaCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.nama = const Value.absent(),
    this.jenis = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelUsahaCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String nama,
    this.jenis = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       nama = Value(nama);
  static Insertable<Usaha> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? nama,
    Expression<String>? jenis,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (nama != null) 'nama': nama,
      if (jenis != null) 'jenis': jenis,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelUsahaCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? nama,
    Value<JenisUsaha?>? jenis,
    Value<int>? rowid,
  }) {
    return TabelUsahaCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      nama: nama ?? this.nama,
      jenis: jenis ?? this.jenis,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelUsahaTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelUsahaTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelUsahaTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelUsahaTable.$converterjenisn.toSql(jenis.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelUsahaCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('nama: $nama, ')
          ..write('jenis: $jenis, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelTokoTable extends TabelToko with TableInfo<$TabelTokoTable, Toko> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelTokoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelTokoTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelTokoTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelTokoTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teleponMeta = const VerificationMeta(
    'telepon',
  );
  @override
  late final GeneratedColumn<String> telepon = GeneratedColumn<String>(
    'telepon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'alamat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kotaMeta = const VerificationMeta('kota');
  @override
  late final GeneratedColumn<String> kota = GeneratedColumn<String>(
    'kota',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mottoMeta = const VerificationMeta('motto');
  @override
  late final GeneratedColumn<String> motto = GeneratedColumn<String>(
    'motto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _penanggungJawabMeta = const VerificationMeta(
    'penanggungJawab',
  );
  @override
  late final GeneratedColumn<String> penanggungJawab = GeneratedColumn<String>(
    'penanggung_jawab',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    nama,
    telepon,
    alamat,
    kota,
    motto,
    penanggungJawab,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'toko';
  @override
  VerificationContext validateIntegrity(
    Insertable<Toko> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('telepon')) {
      context.handle(
        _teleponMeta,
        telepon.isAcceptableOrUnknown(data['telepon']!, _teleponMeta),
      );
    }
    if (data.containsKey('alamat')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['alamat']!, _alamatMeta),
      );
    }
    if (data.containsKey('kota')) {
      context.handle(
        _kotaMeta,
        kota.isAcceptableOrUnknown(data['kota']!, _kotaMeta),
      );
    }
    if (data.containsKey('motto')) {
      context.handle(
        _mottoMeta,
        motto.isAcceptableOrUnknown(data['motto']!, _mottoMeta),
      );
    }
    if (data.containsKey('penanggung_jawab')) {
      context.handle(
        _penanggungJawabMeta,
        penanggungJawab.isAcceptableOrUnknown(
          data['penanggung_jawab']!,
          _penanggungJawabMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Toko map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Toko(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelTokoTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelTokoTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelTokoTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      telepon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telepon'],
      ),
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat'],
      ),
      kota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kota'],
      ),
      motto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motto'],
      ),
      penanggungJawab: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}penanggung_jawab'],
      ),
    );
  }

  @override
  $TabelTokoTable createAlias(String alias) {
    return $TabelTokoTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Toko extends DataClass implements Insertable<Toko> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String nama;
  final String? telepon;
  final String? alamat;
  final String? kota;
  final String? motto;
  final String? penanggungJawab;
  const Toko({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.nama,
    this.telepon,
    this.alamat,
    this.kota,
    this.motto,
    this.penanggungJawab,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelTokoTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelTokoTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelTokoTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || telepon != null) {
      map['telepon'] = Variable<String>(telepon);
    }
    if (!nullToAbsent || alamat != null) {
      map['alamat'] = Variable<String>(alamat);
    }
    if (!nullToAbsent || kota != null) {
      map['kota'] = Variable<String>(kota);
    }
    if (!nullToAbsent || motto != null) {
      map['motto'] = Variable<String>(motto);
    }
    if (!nullToAbsent || penanggungJawab != null) {
      map['penanggung_jawab'] = Variable<String>(penanggungJawab);
    }
    return map;
  }

  TabelTokoCompanion toCompanion(bool nullToAbsent) {
    return TabelTokoCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      nama: Value(nama),
      telepon: telepon == null && nullToAbsent
          ? const Value.absent()
          : Value(telepon),
      alamat: alamat == null && nullToAbsent
          ? const Value.absent()
          : Value(alamat),
      kota: kota == null && nullToAbsent ? const Value.absent() : Value(kota),
      motto: motto == null && nullToAbsent
          ? const Value.absent()
          : Value(motto),
      penanggungJawab: penanggungJawab == null && nullToAbsent
          ? const Value.absent()
          : Value(penanggungJawab),
    );
  }

  factory Toko.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Toko(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      nama: serializer.fromJson<String>(json['nama']),
      telepon: serializer.fromJson<String?>(json['telepon']),
      alamat: serializer.fromJson<String?>(json['alamat']),
      kota: serializer.fromJson<String?>(json['kota']),
      motto: serializer.fromJson<String?>(json['motto']),
      penanggungJawab: serializer.fromJson<String?>(json['penanggungJawab']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'nama': serializer.toJson<String>(nama),
      'telepon': serializer.toJson<String?>(telepon),
      'alamat': serializer.toJson<String?>(alamat),
      'kota': serializer.toJson<String?>(kota),
      'motto': serializer.toJson<String?>(motto),
      'penanggungJawab': serializer.toJson<String?>(penanggungJawab),
    };
  }

  Toko copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? nama,
    Value<String?> telepon = const Value.absent(),
    Value<String?> alamat = const Value.absent(),
    Value<String?> kota = const Value.absent(),
    Value<String?> motto = const Value.absent(),
    Value<String?> penanggungJawab = const Value.absent(),
  }) => Toko(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    nama: nama ?? this.nama,
    telepon: telepon.present ? telepon.value : this.telepon,
    alamat: alamat.present ? alamat.value : this.alamat,
    kota: kota.present ? kota.value : this.kota,
    motto: motto.present ? motto.value : this.motto,
    penanggungJawab: penanggungJawab.present
        ? penanggungJawab.value
        : this.penanggungJawab,
  );
  Toko copyWithCompanion(TabelTokoCompanion data) {
    return Toko(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      nama: data.nama.present ? data.nama.value : this.nama,
      telepon: data.telepon.present ? data.telepon.value : this.telepon,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      kota: data.kota.present ? data.kota.value : this.kota,
      motto: data.motto.present ? data.motto.value : this.motto,
      penanggungJawab: data.penanggungJawab.present
          ? data.penanggungJawab.value
          : this.penanggungJawab,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Toko(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat, ')
          ..write('kota: $kota, ')
          ..write('motto: $motto, ')
          ..write('penanggungJawab: $penanggungJawab')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    nama,
    telepon,
    alamat,
    kota,
    motto,
    penanggungJawab,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Toko &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.nama == this.nama &&
          other.telepon == this.telepon &&
          other.alamat == this.alamat &&
          other.kota == this.kota &&
          other.motto == this.motto &&
          other.penanggungJawab == this.penanggungJawab);
}

class TabelTokoCompanion extends UpdateCompanion<Toko> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> nama;
  final Value<String?> telepon;
  final Value<String?> alamat;
  final Value<String?> kota;
  final Value<String?> motto;
  final Value<String?> penanggungJawab;
  final Value<int> rowid;
  const TabelTokoCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.nama = const Value.absent(),
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.kota = const Value.absent(),
    this.motto = const Value.absent(),
    this.penanggungJawab = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelTokoCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String nama,
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.kota = const Value.absent(),
    this.motto = const Value.absent(),
    this.penanggungJawab = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       nama = Value(nama);
  static Insertable<Toko> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? nama,
    Expression<String>? telepon,
    Expression<String>? alamat,
    Expression<String>? kota,
    Expression<String>? motto,
    Expression<String>? penanggungJawab,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (nama != null) 'nama': nama,
      if (telepon != null) 'telepon': telepon,
      if (alamat != null) 'alamat': alamat,
      if (kota != null) 'kota': kota,
      if (motto != null) 'motto': motto,
      if (penanggungJawab != null) 'penanggung_jawab': penanggungJawab,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelTokoCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? nama,
    Value<String?>? telepon,
    Value<String?>? alamat,
    Value<String?>? kota,
    Value<String?>? motto,
    Value<String?>? penanggungJawab,
    Value<int>? rowid,
  }) {
    return TabelTokoCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      alamat: alamat ?? this.alamat,
      kota: kota ?? this.kota,
      motto: motto ?? this.motto,
      penanggungJawab: penanggungJawab ?? this.penanggungJawab,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelTokoTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelTokoTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelTokoTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (telepon.present) {
      map['telepon'] = Variable<String>(telepon.value);
    }
    if (alamat.present) {
      map['alamat'] = Variable<String>(alamat.value);
    }
    if (kota.present) {
      map['kota'] = Variable<String>(kota.value);
    }
    if (motto.present) {
      map['motto'] = Variable<String>(motto.value);
    }
    if (penanggungJawab.present) {
      map['penanggung_jawab'] = Variable<String>(penanggungJawab.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelTokoCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat, ')
          ..write('kota: $kota, ')
          ..write('motto: $motto, ')
          ..write('penanggungJawab: $penanggungJawab, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPerangkatTable extends TabelPerangkat
    with TableInfo<$TabelPerangkatTable, Perangkat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPerangkatTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPerangkatTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPerangkatTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelPerangkatTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'kode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int>
  terakhirTerhubung = GeneratedColumn<int>(
    'terakhir_terhubung',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  ).withConverter<DateTime?>($TabelPerangkatTable.$converterterakhirTerhubungn);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    kode,
    nama,
    terakhirTerhubung,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perangkat';
  @override
  VerificationContext validateIntegrity(
    Insertable<Perangkat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('kode')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['kode']!, _kodeMeta),
      );
    } else if (isInserting) {
      context.missing(_kodeMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {tokoId, kode},
  ];
  @override
  Perangkat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Perangkat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelPerangkatTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPerangkatTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPerangkatTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      terakhirTerhubung: $TabelPerangkatTable.$converterterakhirTerhubungn
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}terakhir_terhubung'],
            ),
          ),
    );
  }

  @override
  $TabelPerangkatTable createAlias(String alias) {
    return $TabelPerangkatTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<DateTime, int> $converterterakhirTerhubung =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterterakhirTerhubungn =
      NullAwareTypeConverter.wrap($converterterakhirTerhubung);
  @override
  bool get isStrict => true;
}

class Perangkat extends DataClass implements Insertable<Perangkat> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;

  /// Bagian dari nomor nota, misalnya A1.
  final String kode;
  final String nama;
  final DateTime? terakhirTerhubung;
  const Perangkat({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.kode,
    required this.nama,
    this.terakhirTerhubung,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPerangkatTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPerangkatTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPerangkatTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['kode'] = Variable<String>(kode);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || terakhirTerhubung != null) {
      map['terakhir_terhubung'] = Variable<int>(
        $TabelPerangkatTable.$converterterakhirTerhubungn.toSql(
          terakhirTerhubung,
        ),
      );
    }
    return map;
  }

  TabelPerangkatCompanion toCompanion(bool nullToAbsent) {
    return TabelPerangkatCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      kode: Value(kode),
      nama: Value(nama),
      terakhirTerhubung: terakhirTerhubung == null && nullToAbsent
          ? const Value.absent()
          : Value(terakhirTerhubung),
    );
  }

  factory Perangkat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Perangkat(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      kode: serializer.fromJson<String>(json['kode']),
      nama: serializer.fromJson<String>(json['nama']),
      terakhirTerhubung: serializer.fromJson<DateTime?>(
        json['terakhirTerhubung'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'kode': serializer.toJson<String>(kode),
      'nama': serializer.toJson<String>(nama),
      'terakhirTerhubung': serializer.toJson<DateTime?>(terakhirTerhubung),
    };
  }

  Perangkat copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? kode,
    String? nama,
    Value<DateTime?> terakhirTerhubung = const Value.absent(),
  }) => Perangkat(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    kode: kode ?? this.kode,
    nama: nama ?? this.nama,
    terakhirTerhubung: terakhirTerhubung.present
        ? terakhirTerhubung.value
        : this.terakhirTerhubung,
  );
  Perangkat copyWithCompanion(TabelPerangkatCompanion data) {
    return Perangkat(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      kode: data.kode.present ? data.kode.value : this.kode,
      nama: data.nama.present ? data.nama.value : this.nama,
      terakhirTerhubung: data.terakhirTerhubung.present
          ? data.terakhirTerhubung.value
          : this.terakhirTerhubung,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Perangkat(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('kode: $kode, ')
          ..write('nama: $nama, ')
          ..write('terakhirTerhubung: $terakhirTerhubung')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    kode,
    nama,
    terakhirTerhubung,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Perangkat &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.kode == this.kode &&
          other.nama == this.nama &&
          other.terakhirTerhubung == this.terakhirTerhubung);
}

class TabelPerangkatCompanion extends UpdateCompanion<Perangkat> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> kode;
  final Value<String> nama;
  final Value<DateTime?> terakhirTerhubung;
  final Value<int> rowid;
  const TabelPerangkatCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.kode = const Value.absent(),
    this.nama = const Value.absent(),
    this.terakhirTerhubung = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPerangkatCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String kode,
    required String nama,
    this.terakhirTerhubung = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       kode = Value(kode),
       nama = Value(nama);
  static Insertable<Perangkat> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? kode,
    Expression<String>? nama,
    Expression<int>? terakhirTerhubung,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (kode != null) 'kode': kode,
      if (nama != null) 'nama': nama,
      if (terakhirTerhubung != null) 'terakhir_terhubung': terakhirTerhubung,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPerangkatCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? kode,
    Value<String>? nama,
    Value<DateTime?>? terakhirTerhubung,
    Value<int>? rowid,
  }) {
    return TabelPerangkatCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      kode: kode ?? this.kode,
      nama: nama ?? this.nama,
      terakhirTerhubung: terakhirTerhubung ?? this.terakhirTerhubung,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPerangkatTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPerangkatTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPerangkatTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (kode.present) {
      map['kode'] = Variable<String>(kode.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (terakhirTerhubung.present) {
      map['terakhir_terhubung'] = Variable<int>(
        $TabelPerangkatTable.$converterterakhirTerhubungn.toSql(
          terakhirTerhubung.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPerangkatCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('kode: $kode, ')
          ..write('nama: $nama, ')
          ..write('terakhirTerhubung: $terakhirTerhubung, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelStafTable extends TabelStaf with TableInfo<$TabelStafTable, Staf> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelStafTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelStafTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelStafTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelStafTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Peran, String> peran =
      GeneratedColumn<String>(
        'peran',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Peran>($TabelStafTable.$converterperan);
  static const VerificationMeta _aktifMeta = const VerificationMeta('aktif');
  @override
  late final GeneratedColumn<bool> aktif = GeneratedColumn<bool>(
    'aktif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aktif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kodePemulihanHashMeta = const VerificationMeta(
    'kodePemulihanHash',
  );
  @override
  late final GeneratedColumn<String> kodePemulihanHash =
      GeneratedColumn<String>(
        'kode_pemulihan_hash',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _kodePemulihanDipastikanMeta =
      const VerificationMeta('kodePemulihanDipastikan');
  @override
  late final GeneratedColumn<bool> kodePemulihanDipastikan =
      GeneratedColumn<bool>(
        'kode_pemulihan_dipastikan',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("kode_pemulihan_dipastikan" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    nama,
    peran,
    aktif,
    pinHash,
    kodePemulihanHash,
    kodePemulihanDipastikan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'staf';
  @override
  VerificationContext validateIntegrity(
    Insertable<Staf> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('aktif')) {
      context.handle(
        _aktifMeta,
        aktif.isAcceptableOrUnknown(data['aktif']!, _aktifMeta),
      );
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    }
    if (data.containsKey('kode_pemulihan_hash')) {
      context.handle(
        _kodePemulihanHashMeta,
        kodePemulihanHash.isAcceptableOrUnknown(
          data['kode_pemulihan_hash']!,
          _kodePemulihanHashMeta,
        ),
      );
    }
    if (data.containsKey('kode_pemulihan_dipastikan')) {
      context.handle(
        _kodePemulihanDipastikanMeta,
        kodePemulihanDipastikan.isAcceptableOrUnknown(
          data['kode_pemulihan_dipastikan']!,
          _kodePemulihanDipastikanMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Staf map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Staf(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelStafTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelStafTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelStafTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      peran: $TabelStafTable.$converterperan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}peran'],
        )!,
      ),
      aktif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aktif'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      ),
      kodePemulihanHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode_pemulihan_hash'],
      ),
      kodePemulihanDipastikan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kode_pemulihan_dipastikan'],
      )!,
    );
  }

  @override
  $TabelStafTable createAlias(String alias) {
    return $TabelStafTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<Peran, String> $converterperan = const PengubahKode(
    Peran.values,
    cadangan: Peran.kasir,
  );
  @override
  bool get isStrict => true;
}

class Staf extends DataClass implements Insertable<Staf> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String nama;

  /// Peran yang belum dikenal dibaca sebagai kasir, yang izinnya paling
  /// sedikit.
  final Peran peran;
  final bool aktif;

  /// Hash, tidak pernah angka aslinya. Kosong berarti belum punya PIN.
  final String? pinHash;

  /// Tidak dipakai lagi. Dibiarkan supaya data dan cadangan lama tetap terbuka
  /// tanpa mengubah susunan tabel.
  final String? kodePemulihanHash;
  final bool kodePemulihanDipastikan;
  const Staf({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.nama,
    required this.peran,
    required this.aktif,
    this.pinHash,
    this.kodePemulihanHash,
    required this.kodePemulihanDipastikan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelStafTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelStafTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelStafTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['nama'] = Variable<String>(nama);
    {
      map['peran'] = Variable<String>(
        $TabelStafTable.$converterperan.toSql(peran),
      );
    }
    map['aktif'] = Variable<bool>(aktif);
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    if (!nullToAbsent || kodePemulihanHash != null) {
      map['kode_pemulihan_hash'] = Variable<String>(kodePemulihanHash);
    }
    map['kode_pemulihan_dipastikan'] = Variable<bool>(kodePemulihanDipastikan);
    return map;
  }

  TabelStafCompanion toCompanion(bool nullToAbsent) {
    return TabelStafCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      nama: Value(nama),
      peran: Value(peran),
      aktif: Value(aktif),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      kodePemulihanHash: kodePemulihanHash == null && nullToAbsent
          ? const Value.absent()
          : Value(kodePemulihanHash),
      kodePemulihanDipastikan: Value(kodePemulihanDipastikan),
    );
  }

  factory Staf.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Staf(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      nama: serializer.fromJson<String>(json['nama']),
      peran: serializer.fromJson<Peran>(json['peran']),
      aktif: serializer.fromJson<bool>(json['aktif']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      kodePemulihanHash: serializer.fromJson<String?>(
        json['kodePemulihanHash'],
      ),
      kodePemulihanDipastikan: serializer.fromJson<bool>(
        json['kodePemulihanDipastikan'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'nama': serializer.toJson<String>(nama),
      'peran': serializer.toJson<Peran>(peran),
      'aktif': serializer.toJson<bool>(aktif),
      'pinHash': serializer.toJson<String?>(pinHash),
      'kodePemulihanHash': serializer.toJson<String?>(kodePemulihanHash),
      'kodePemulihanDipastikan': serializer.toJson<bool>(
        kodePemulihanDipastikan,
      ),
    };
  }

  Staf copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? nama,
    Peran? peran,
    bool? aktif,
    Value<String?> pinHash = const Value.absent(),
    Value<String?> kodePemulihanHash = const Value.absent(),
    bool? kodePemulihanDipastikan,
  }) => Staf(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    nama: nama ?? this.nama,
    peran: peran ?? this.peran,
    aktif: aktif ?? this.aktif,
    pinHash: pinHash.present ? pinHash.value : this.pinHash,
    kodePemulihanHash: kodePemulihanHash.present
        ? kodePemulihanHash.value
        : this.kodePemulihanHash,
    kodePemulihanDipastikan:
        kodePemulihanDipastikan ?? this.kodePemulihanDipastikan,
  );
  Staf copyWithCompanion(TabelStafCompanion data) {
    return Staf(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      nama: data.nama.present ? data.nama.value : this.nama,
      peran: data.peran.present ? data.peran.value : this.peran,
      aktif: data.aktif.present ? data.aktif.value : this.aktif,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      kodePemulihanHash: data.kodePemulihanHash.present
          ? data.kodePemulihanHash.value
          : this.kodePemulihanHash,
      kodePemulihanDipastikan: data.kodePemulihanDipastikan.present
          ? data.kodePemulihanDipastikan.value
          : this.kodePemulihanDipastikan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Staf(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama, ')
          ..write('peran: $peran, ')
          ..write('aktif: $aktif, ')
          ..write('pinHash: $pinHash, ')
          ..write('kodePemulihanHash: $kodePemulihanHash, ')
          ..write('kodePemulihanDipastikan: $kodePemulihanDipastikan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    nama,
    peran,
    aktif,
    pinHash,
    kodePemulihanHash,
    kodePemulihanDipastikan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Staf &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.nama == this.nama &&
          other.peran == this.peran &&
          other.aktif == this.aktif &&
          other.pinHash == this.pinHash &&
          other.kodePemulihanHash == this.kodePemulihanHash &&
          other.kodePemulihanDipastikan == this.kodePemulihanDipastikan);
}

class TabelStafCompanion extends UpdateCompanion<Staf> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> nama;
  final Value<Peran> peran;
  final Value<bool> aktif;
  final Value<String?> pinHash;
  final Value<String?> kodePemulihanHash;
  final Value<bool> kodePemulihanDipastikan;
  final Value<int> rowid;
  const TabelStafCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.nama = const Value.absent(),
    this.peran = const Value.absent(),
    this.aktif = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.kodePemulihanHash = const Value.absent(),
    this.kodePemulihanDipastikan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelStafCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String nama,
    required Peran peran,
    this.aktif = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.kodePemulihanHash = const Value.absent(),
    this.kodePemulihanDipastikan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       nama = Value(nama),
       peran = Value(peran);
  static Insertable<Staf> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? nama,
    Expression<String>? peran,
    Expression<bool>? aktif,
    Expression<String>? pinHash,
    Expression<String>? kodePemulihanHash,
    Expression<bool>? kodePemulihanDipastikan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (nama != null) 'nama': nama,
      if (peran != null) 'peran': peran,
      if (aktif != null) 'aktif': aktif,
      if (pinHash != null) 'pin_hash': pinHash,
      if (kodePemulihanHash != null) 'kode_pemulihan_hash': kodePemulihanHash,
      if (kodePemulihanDipastikan != null)
        'kode_pemulihan_dipastikan': kodePemulihanDipastikan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelStafCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? nama,
    Value<Peran>? peran,
    Value<bool>? aktif,
    Value<String?>? pinHash,
    Value<String?>? kodePemulihanHash,
    Value<bool>? kodePemulihanDipastikan,
    Value<int>? rowid,
  }) {
    return TabelStafCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      nama: nama ?? this.nama,
      peran: peran ?? this.peran,
      aktif: aktif ?? this.aktif,
      pinHash: pinHash ?? this.pinHash,
      kodePemulihanHash: kodePemulihanHash ?? this.kodePemulihanHash,
      kodePemulihanDipastikan:
          kodePemulihanDipastikan ?? this.kodePemulihanDipastikan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelStafTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelStafTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelStafTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (peran.present) {
      map['peran'] = Variable<String>(
        $TabelStafTable.$converterperan.toSql(peran.value),
      );
    }
    if (aktif.present) {
      map['aktif'] = Variable<bool>(aktif.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (kodePemulihanHash.present) {
      map['kode_pemulihan_hash'] = Variable<String>(kodePemulihanHash.value);
    }
    if (kodePemulihanDipastikan.present) {
      map['kode_pemulihan_dipastikan'] = Variable<bool>(
        kodePemulihanDipastikan.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelStafCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama, ')
          ..write('peran: $peran, ')
          ..write('aktif: $aktif, ')
          ..write('pinHash: $pinHash, ')
          ..write('kodePemulihanHash: $kodePemulihanHash, ')
          ..write('kodePemulihanDipastikan: $kodePemulihanDipastikan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelAktivitasTable extends TabelAktivitas
    with TableInfo<$TabelAktivitasTable, Aktivitas> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelAktivitasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _disetujuiOlehMeta = const VerificationMeta(
    'disetujuiOleh',
  );
  @override
  late final GeneratedColumn<String> disetujuiOleh = GeneratedColumn<String>(
    'disetujui_oleh',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _tindakanMeta = const VerificationMeta(
    'tindakan',
  );
  @override
  late final GeneratedColumn<String> tindakan = GeneratedColumn<String>(
    'tindakan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelAktivitasTable.$converterdibuatPada);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    disetujuiOleh,
    tindakan,
    keterangan,
    dibuatPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'aktivitas';
  @override
  VerificationContext validateIntegrity(
    Insertable<Aktivitas> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('disetujui_oleh')) {
      context.handle(
        _disetujuiOlehMeta,
        disetujuiOleh.isAcceptableOrUnknown(
          data['disetujui_oleh']!,
          _disetujuiOlehMeta,
        ),
      );
    }
    if (data.containsKey('tindakan')) {
      context.handle(
        _tindakanMeta,
        tindakan.isAcceptableOrUnknown(data['tindakan']!, _tindakanMeta),
      );
    } else if (isInserting) {
      context.missing(_tindakanMeta);
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Aktivitas map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Aktivitas(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      disetujuiOleh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disetujui_oleh'],
      ),
      tindakan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tindakan'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
      dibuatPada: $TabelAktivitasTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
    );
  }

  @override
  $TabelAktivitasTable createAlias(String alias) {
    return $TabelAktivitasTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class Aktivitas extends DataClass implements Insertable<Aktivitas> {
  final String id;
  final String usahaId;
  final String tokoId;
  final String perangkatId;
  final String stafId;
  final String? disetujuiOleh;
  final String tindakan;
  final String? keterangan;
  final DateTime dibuatPada;
  const Aktivitas({
    required this.id,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    required this.stafId,
    this.disetujuiOleh,
    required this.tindakan,
    this.keterangan,
    required this.dibuatPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['staf_id'] = Variable<String>(stafId);
    if (!nullToAbsent || disetujuiOleh != null) {
      map['disetujui_oleh'] = Variable<String>(disetujuiOleh);
    }
    map['tindakan'] = Variable<String>(tindakan);
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelAktivitasTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    return map;
  }

  TabelAktivitasCompanion toCompanion(bool nullToAbsent) {
    return TabelAktivitasCompanion(
      id: Value(id),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      stafId: Value(stafId),
      disetujuiOleh: disetujuiOleh == null && nullToAbsent
          ? const Value.absent()
          : Value(disetujuiOleh),
      tindakan: Value(tindakan),
      keterangan: keterangan == null && nullToAbsent
          ? const Value.absent()
          : Value(keterangan),
      dibuatPada: Value(dibuatPada),
    );
  }

  factory Aktivitas.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Aktivitas(
      id: serializer.fromJson<String>(json['id']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      stafId: serializer.fromJson<String>(json['stafId']),
      disetujuiOleh: serializer.fromJson<String?>(json['disetujuiOleh']),
      tindakan: serializer.fromJson<String>(json['tindakan']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'stafId': serializer.toJson<String>(stafId),
      'disetujuiOleh': serializer.toJson<String?>(disetujuiOleh),
      'tindakan': serializer.toJson<String>(tindakan),
      'keterangan': serializer.toJson<String?>(keterangan),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
    };
  }

  Aktivitas copyWith({
    String? id,
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    String? stafId,
    Value<String?> disetujuiOleh = const Value.absent(),
    String? tindakan,
    Value<String?> keterangan = const Value.absent(),
    DateTime? dibuatPada,
  }) => Aktivitas(
    id: id ?? this.id,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    stafId: stafId ?? this.stafId,
    disetujuiOleh: disetujuiOleh.present
        ? disetujuiOleh.value
        : this.disetujuiOleh,
    tindakan: tindakan ?? this.tindakan,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
    dibuatPada: dibuatPada ?? this.dibuatPada,
  );
  Aktivitas copyWithCompanion(TabelAktivitasCompanion data) {
    return Aktivitas(
      id: data.id.present ? data.id.value : this.id,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      disetujuiOleh: data.disetujuiOleh.present
          ? data.disetujuiOleh.value
          : this.disetujuiOleh,
      tindakan: data.tindakan.present ? data.tindakan.value : this.tindakan,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Aktivitas(')
          ..write('id: $id, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('disetujuiOleh: $disetujuiOleh, ')
          ..write('tindakan: $tindakan, ')
          ..write('keterangan: $keterangan, ')
          ..write('dibuatPada: $dibuatPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    disetujuiOleh,
    tindakan,
    keterangan,
    dibuatPada,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Aktivitas &&
          other.id == this.id &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.stafId == this.stafId &&
          other.disetujuiOleh == this.disetujuiOleh &&
          other.tindakan == this.tindakan &&
          other.keterangan == this.keterangan &&
          other.dibuatPada == this.dibuatPada);
}

class TabelAktivitasCompanion extends UpdateCompanion<Aktivitas> {
  final Value<String> id;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String> stafId;
  final Value<String?> disetujuiOleh;
  final Value<String> tindakan;
  final Value<String?> keterangan;
  final Value<DateTime> dibuatPada;
  final Value<int> rowid;
  const TabelAktivitasCompanion({
    this.id = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.disetujuiOleh = const Value.absent(),
    this.tindakan = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelAktivitasCompanion.insert({
    required String id,
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    required String stafId,
    this.disetujuiOleh = const Value.absent(),
    required String tindakan,
    this.keterangan = const Value.absent(),
    required DateTime dibuatPada,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       stafId = Value(stafId),
       tindakan = Value(tindakan),
       dibuatPada = Value(dibuatPada);
  static Insertable<Aktivitas> custom({
    Expression<String>? id,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? stafId,
    Expression<String>? disetujuiOleh,
    Expression<String>? tindakan,
    Expression<String>? keterangan,
    Expression<int>? dibuatPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (stafId != null) 'staf_id': stafId,
      if (disetujuiOleh != null) 'disetujui_oleh': disetujuiOleh,
      if (tindakan != null) 'tindakan': tindakan,
      if (keterangan != null) 'keterangan': keterangan,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelAktivitasCompanion copyWith({
    Value<String>? id,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String>? stafId,
    Value<String?>? disetujuiOleh,
    Value<String>? tindakan,
    Value<String?>? keterangan,
    Value<DateTime>? dibuatPada,
    Value<int>? rowid,
  }) {
    return TabelAktivitasCompanion(
      id: id ?? this.id,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      stafId: stafId ?? this.stafId,
      disetujuiOleh: disetujuiOleh ?? this.disetujuiOleh,
      tindakan: tindakan ?? this.tindakan,
      keterangan: keterangan ?? this.keterangan,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (disetujuiOleh.present) {
      map['disetujui_oleh'] = Variable<String>(disetujuiOleh.value);
    }
    if (tindakan.present) {
      map['tindakan'] = Variable<String>(tindakan.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelAktivitasTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelAktivitasCompanion(')
          ..write('id: $id, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('disetujuiOleh: $disetujuiOleh, ')
          ..write('tindakan: $tindakan, ')
          ..write('keterangan: $keterangan, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelKategoriTable extends TabelKategori
    with TableInfo<$TabelKategoriTable, Kategori> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelKategoriTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelKategoriTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelKategoriTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelKategoriTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    nama,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kategori';
  @override
  VerificationContext validateIntegrity(
    Insertable<Kategori> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Kategori map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Kategori(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelKategoriTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelKategoriTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelKategoriTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
    );
  }

  @override
  $TabelKategoriTable createAlias(String alias) {
    return $TabelKategoriTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Kategori extends DataClass implements Insertable<Kategori> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String nama;
  const Kategori({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.nama,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelKategoriTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelKategoriTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelKategoriTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['nama'] = Variable<String>(nama);
    return map;
  }

  TabelKategoriCompanion toCompanion(bool nullToAbsent) {
    return TabelKategoriCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      nama: Value(nama),
    );
  }

  factory Kategori.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Kategori(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      nama: serializer.fromJson<String>(json['nama']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'nama': serializer.toJson<String>(nama),
    };
  }

  Kategori copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? nama,
  }) => Kategori(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    nama: nama ?? this.nama,
  );
  Kategori copyWithCompanion(TabelKategoriCompanion data) {
    return Kategori(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      nama: data.nama.present ? data.nama.value : this.nama,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Kategori(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, dibuatPada, diubahPada, dihapusPada, usahaId, nama);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Kategori &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.nama == this.nama);
}

class TabelKategoriCompanion extends UpdateCompanion<Kategori> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> nama;
  final Value<int> rowid;
  const TabelKategoriCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.nama = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelKategoriCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String nama,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       nama = Value(nama);
  static Insertable<Kategori> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? nama,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (nama != null) 'nama': nama,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelKategoriCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? nama,
    Value<int>? rowid,
  }) {
    return TabelKategoriCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      nama: nama ?? this.nama,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelKategoriTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelKategoriTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelKategoriTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelKategoriCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelBarangTable extends TabelBarang
    with TableInfo<$TabelBarangTable, Barang> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelBarangTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelBarangTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelBarangTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelBarangTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<String> kategoriId = GeneratedColumn<String>(
    'kategori_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kategori (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'kode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaBeliMeta = const VerificationMeta(
    'hargaBeli',
  );
  @override
  late final GeneratedColumn<int> hargaBeli = GeneratedColumn<int>(
    'harga_beli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hargaJualMeta = const VerificationMeta(
    'hargaJual',
  );
  @override
  late final GeneratedColumn<int> hargaJual = GeneratedColumn<int>(
    'harga_jual',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stokDihitungMeta = const VerificationMeta(
    'stokDihitung',
  );
  @override
  late final GeneratedColumn<bool> stokDihitung = GeneratedColumn<bool>(
    'stok_dihitung',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stok_dihitung" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _stokMinimumMeta = const VerificationMeta(
    'stokMinimum',
  );
  @override
  late final GeneratedColumn<int> stokMinimum = GeneratedColumn<int>(
    'stok_minimum',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonPersenMeta = const VerificationMeta(
    'diskonPersen',
  );
  @override
  late final GeneratedColumn<int> diskonPersen = GeneratedColumn<int>(
    'diskon_persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonRupiahMeta = const VerificationMeta(
    'diskonRupiah',
  );
  @override
  late final GeneratedColumn<int> diskonRupiah = GeneratedColumn<int>(
    'diskon_rupiah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rakMeta = const VerificationMeta('rak');
  @override
  late final GeneratedColumn<String> rak = GeneratedColumn<String>(
    'rak',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _beratGramMeta = const VerificationMeta(
    'beratGram',
  );
  @override
  late final GeneratedColumn<int> beratGram = GeneratedColumn<int>(
    'berat_gram',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tampilDiKasirMeta = const VerificationMeta(
    'tampilDiKasir',
  );
  @override
  late final GeneratedColumn<bool> tampilDiKasir = GeneratedColumn<bool>(
    'tampil_di_kasir',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tampil_di_kasir" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    kategoriId,
    nama,
    kode,
    satuan,
    hargaBeli,
    hargaJual,
    stokDihitung,
    stokMinimum,
    diskonPersen,
    diskonRupiah,
    rak,
    beratGram,
    keterangan,
    tampilDiKasir,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'barang';
  @override
  VerificationContext validateIntegrity(
    Insertable<Barang> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('kode')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['kode']!, _kodeMeta),
      );
    } else if (isInserting) {
      context.missing(_kodeMeta);
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    } else if (isInserting) {
      context.missing(_satuanMeta);
    }
    if (data.containsKey('harga_beli')) {
      context.handle(
        _hargaBeliMeta,
        hargaBeli.isAcceptableOrUnknown(data['harga_beli']!, _hargaBeliMeta),
      );
    }
    if (data.containsKey('harga_jual')) {
      context.handle(
        _hargaJualMeta,
        hargaJual.isAcceptableOrUnknown(data['harga_jual']!, _hargaJualMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaJualMeta);
    }
    if (data.containsKey('stok_dihitung')) {
      context.handle(
        _stokDihitungMeta,
        stokDihitung.isAcceptableOrUnknown(
          data['stok_dihitung']!,
          _stokDihitungMeta,
        ),
      );
    }
    if (data.containsKey('stok_minimum')) {
      context.handle(
        _stokMinimumMeta,
        stokMinimum.isAcceptableOrUnknown(
          data['stok_minimum']!,
          _stokMinimumMeta,
        ),
      );
    }
    if (data.containsKey('diskon_persen')) {
      context.handle(
        _diskonPersenMeta,
        diskonPersen.isAcceptableOrUnknown(
          data['diskon_persen']!,
          _diskonPersenMeta,
        ),
      );
    }
    if (data.containsKey('diskon_rupiah')) {
      context.handle(
        _diskonRupiahMeta,
        diskonRupiah.isAcceptableOrUnknown(
          data['diskon_rupiah']!,
          _diskonRupiahMeta,
        ),
      );
    }
    if (data.containsKey('rak')) {
      context.handle(
        _rakMeta,
        rak.isAcceptableOrUnknown(data['rak']!, _rakMeta),
      );
    }
    if (data.containsKey('berat_gram')) {
      context.handle(
        _beratGramMeta,
        beratGram.isAcceptableOrUnknown(data['berat_gram']!, _beratGramMeta),
      );
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('tampil_di_kasir')) {
      context.handle(
        _tampilDiKasirMeta,
        tampilDiKasir.isAcceptableOrUnknown(
          data['tampil_di_kasir']!,
          _tampilDiKasirMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Barang map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Barang(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelBarangTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelBarangTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelBarangTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori_id'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode'],
      )!,
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      )!,
      hargaBeli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_beli'],
      )!,
      hargaJual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_jual'],
      )!,
      stokDihitung: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stok_dihitung'],
      )!,
      stokMinimum: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stok_minimum'],
      ),
      diskonPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_persen'],
      ),
      diskonRupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_rupiah'],
      ),
      rak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rak'],
      ),
      beratGram: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}berat_gram'],
      ),
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
      tampilDiKasir: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tampil_di_kasir'],
      )!,
    );
  }

  @override
  $TabelBarangTable createAlias(String alias) {
    return $TabelBarangTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Barang extends DataClass implements Insertable<Barang> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String? kategoriId;
  final String nama;

  /// Kode atau barcode. Dibuat aplikasi kalau tidak diisi.
  final String kode;
  final String satuan;

  /// Rupiah per satuan. Dipakai untuk stok yang belum punya lapisan.
  final int hargaBeli;
  final int hargaJual;

  /// Kalau tidak, barang selalu bisa dijual dan tidak punya riwayat stok.
  final bool stokDihitung;

  /// Per seribu. Kosong berarti tidak perlu diingatkan.
  final int? stokMinimum;

  /// Diskon tetap: perseratus persen, atau rupiah per satuan.
  final int? diskonPersen;
  final int? diskonRupiah;
  final String? rak;
  final int? beratGram;
  final String? keterangan;
  final bool tampilDiKasir;
  const Barang({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    this.kategoriId,
    required this.nama,
    required this.kode,
    required this.satuan,
    required this.hargaBeli,
    required this.hargaJual,
    required this.stokDihitung,
    this.stokMinimum,
    this.diskonPersen,
    this.diskonRupiah,
    this.rak,
    this.beratGram,
    this.keterangan,
    required this.tampilDiKasir,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelBarangTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelBarangTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelBarangTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    if (!nullToAbsent || kategoriId != null) {
      map['kategori_id'] = Variable<String>(kategoriId);
    }
    map['nama'] = Variable<String>(nama);
    map['kode'] = Variable<String>(kode);
    map['satuan'] = Variable<String>(satuan);
    map['harga_beli'] = Variable<int>(hargaBeli);
    map['harga_jual'] = Variable<int>(hargaJual);
    map['stok_dihitung'] = Variable<bool>(stokDihitung);
    if (!nullToAbsent || stokMinimum != null) {
      map['stok_minimum'] = Variable<int>(stokMinimum);
    }
    if (!nullToAbsent || diskonPersen != null) {
      map['diskon_persen'] = Variable<int>(diskonPersen);
    }
    if (!nullToAbsent || diskonRupiah != null) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah);
    }
    if (!nullToAbsent || rak != null) {
      map['rak'] = Variable<String>(rak);
    }
    if (!nullToAbsent || beratGram != null) {
      map['berat_gram'] = Variable<int>(beratGram);
    }
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    map['tampil_di_kasir'] = Variable<bool>(tampilDiKasir);
    return map;
  }

  TabelBarangCompanion toCompanion(bool nullToAbsent) {
    return TabelBarangCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      kategoriId: kategoriId == null && nullToAbsent
          ? const Value.absent()
          : Value(kategoriId),
      nama: Value(nama),
      kode: Value(kode),
      satuan: Value(satuan),
      hargaBeli: Value(hargaBeli),
      hargaJual: Value(hargaJual),
      stokDihitung: Value(stokDihitung),
      stokMinimum: stokMinimum == null && nullToAbsent
          ? const Value.absent()
          : Value(stokMinimum),
      diskonPersen: diskonPersen == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonPersen),
      diskonRupiah: diskonRupiah == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonRupiah),
      rak: rak == null && nullToAbsent ? const Value.absent() : Value(rak),
      beratGram: beratGram == null && nullToAbsent
          ? const Value.absent()
          : Value(beratGram),
      keterangan: keterangan == null && nullToAbsent
          ? const Value.absent()
          : Value(keterangan),
      tampilDiKasir: Value(tampilDiKasir),
    );
  }

  factory Barang.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Barang(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      kategoriId: serializer.fromJson<String?>(json['kategoriId']),
      nama: serializer.fromJson<String>(json['nama']),
      kode: serializer.fromJson<String>(json['kode']),
      satuan: serializer.fromJson<String>(json['satuan']),
      hargaBeli: serializer.fromJson<int>(json['hargaBeli']),
      hargaJual: serializer.fromJson<int>(json['hargaJual']),
      stokDihitung: serializer.fromJson<bool>(json['stokDihitung']),
      stokMinimum: serializer.fromJson<int?>(json['stokMinimum']),
      diskonPersen: serializer.fromJson<int?>(json['diskonPersen']),
      diskonRupiah: serializer.fromJson<int?>(json['diskonRupiah']),
      rak: serializer.fromJson<String?>(json['rak']),
      beratGram: serializer.fromJson<int?>(json['beratGram']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
      tampilDiKasir: serializer.fromJson<bool>(json['tampilDiKasir']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'kategoriId': serializer.toJson<String?>(kategoriId),
      'nama': serializer.toJson<String>(nama),
      'kode': serializer.toJson<String>(kode),
      'satuan': serializer.toJson<String>(satuan),
      'hargaBeli': serializer.toJson<int>(hargaBeli),
      'hargaJual': serializer.toJson<int>(hargaJual),
      'stokDihitung': serializer.toJson<bool>(stokDihitung),
      'stokMinimum': serializer.toJson<int?>(stokMinimum),
      'diskonPersen': serializer.toJson<int?>(diskonPersen),
      'diskonRupiah': serializer.toJson<int?>(diskonRupiah),
      'rak': serializer.toJson<String?>(rak),
      'beratGram': serializer.toJson<int?>(beratGram),
      'keterangan': serializer.toJson<String?>(keterangan),
      'tampilDiKasir': serializer.toJson<bool>(tampilDiKasir),
    };
  }

  Barang copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    Value<String?> kategoriId = const Value.absent(),
    String? nama,
    String? kode,
    String? satuan,
    int? hargaBeli,
    int? hargaJual,
    bool? stokDihitung,
    Value<int?> stokMinimum = const Value.absent(),
    Value<int?> diskonPersen = const Value.absent(),
    Value<int?> diskonRupiah = const Value.absent(),
    Value<String?> rak = const Value.absent(),
    Value<int?> beratGram = const Value.absent(),
    Value<String?> keterangan = const Value.absent(),
    bool? tampilDiKasir,
  }) => Barang(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    kategoriId: kategoriId.present ? kategoriId.value : this.kategoriId,
    nama: nama ?? this.nama,
    kode: kode ?? this.kode,
    satuan: satuan ?? this.satuan,
    hargaBeli: hargaBeli ?? this.hargaBeli,
    hargaJual: hargaJual ?? this.hargaJual,
    stokDihitung: stokDihitung ?? this.stokDihitung,
    stokMinimum: stokMinimum.present ? stokMinimum.value : this.stokMinimum,
    diskonPersen: diskonPersen.present ? diskonPersen.value : this.diskonPersen,
    diskonRupiah: diskonRupiah.present ? diskonRupiah.value : this.diskonRupiah,
    rak: rak.present ? rak.value : this.rak,
    beratGram: beratGram.present ? beratGram.value : this.beratGram,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
    tampilDiKasir: tampilDiKasir ?? this.tampilDiKasir,
  );
  Barang copyWithCompanion(TabelBarangCompanion data) {
    return Barang(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
      nama: data.nama.present ? data.nama.value : this.nama,
      kode: data.kode.present ? data.kode.value : this.kode,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      hargaBeli: data.hargaBeli.present ? data.hargaBeli.value : this.hargaBeli,
      hargaJual: data.hargaJual.present ? data.hargaJual.value : this.hargaJual,
      stokDihitung: data.stokDihitung.present
          ? data.stokDihitung.value
          : this.stokDihitung,
      stokMinimum: data.stokMinimum.present
          ? data.stokMinimum.value
          : this.stokMinimum,
      diskonPersen: data.diskonPersen.present
          ? data.diskonPersen.value
          : this.diskonPersen,
      diskonRupiah: data.diskonRupiah.present
          ? data.diskonRupiah.value
          : this.diskonRupiah,
      rak: data.rak.present ? data.rak.value : this.rak,
      beratGram: data.beratGram.present ? data.beratGram.value : this.beratGram,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      tampilDiKasir: data.tampilDiKasir.present
          ? data.tampilDiKasir.value
          : this.tampilDiKasir,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Barang(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('nama: $nama, ')
          ..write('kode: $kode, ')
          ..write('satuan: $satuan, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('hargaJual: $hargaJual, ')
          ..write('stokDihitung: $stokDihitung, ')
          ..write('stokMinimum: $stokMinimum, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('rak: $rak, ')
          ..write('beratGram: $beratGram, ')
          ..write('keterangan: $keterangan, ')
          ..write('tampilDiKasir: $tampilDiKasir')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    kategoriId,
    nama,
    kode,
    satuan,
    hargaBeli,
    hargaJual,
    stokDihitung,
    stokMinimum,
    diskonPersen,
    diskonRupiah,
    rak,
    beratGram,
    keterangan,
    tampilDiKasir,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Barang &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.kategoriId == this.kategoriId &&
          other.nama == this.nama &&
          other.kode == this.kode &&
          other.satuan == this.satuan &&
          other.hargaBeli == this.hargaBeli &&
          other.hargaJual == this.hargaJual &&
          other.stokDihitung == this.stokDihitung &&
          other.stokMinimum == this.stokMinimum &&
          other.diskonPersen == this.diskonPersen &&
          other.diskonRupiah == this.diskonRupiah &&
          other.rak == this.rak &&
          other.beratGram == this.beratGram &&
          other.keterangan == this.keterangan &&
          other.tampilDiKasir == this.tampilDiKasir);
}

class TabelBarangCompanion extends UpdateCompanion<Barang> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String?> kategoriId;
  final Value<String> nama;
  final Value<String> kode;
  final Value<String> satuan;
  final Value<int> hargaBeli;
  final Value<int> hargaJual;
  final Value<bool> stokDihitung;
  final Value<int?> stokMinimum;
  final Value<int?> diskonPersen;
  final Value<int?> diskonRupiah;
  final Value<String?> rak;
  final Value<int?> beratGram;
  final Value<String?> keterangan;
  final Value<bool> tampilDiKasir;
  final Value<int> rowid;
  const TabelBarangCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.nama = const Value.absent(),
    this.kode = const Value.absent(),
    this.satuan = const Value.absent(),
    this.hargaBeli = const Value.absent(),
    this.hargaJual = const Value.absent(),
    this.stokDihitung = const Value.absent(),
    this.stokMinimum = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.rak = const Value.absent(),
    this.beratGram = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.tampilDiKasir = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelBarangCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    this.kategoriId = const Value.absent(),
    required String nama,
    required String kode,
    required String satuan,
    this.hargaBeli = const Value.absent(),
    required int hargaJual,
    this.stokDihitung = const Value.absent(),
    this.stokMinimum = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.rak = const Value.absent(),
    this.beratGram = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.tampilDiKasir = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       nama = Value(nama),
       kode = Value(kode),
       satuan = Value(satuan),
       hargaJual = Value(hargaJual);
  static Insertable<Barang> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? kategoriId,
    Expression<String>? nama,
    Expression<String>? kode,
    Expression<String>? satuan,
    Expression<int>? hargaBeli,
    Expression<int>? hargaJual,
    Expression<bool>? stokDihitung,
    Expression<int>? stokMinimum,
    Expression<int>? diskonPersen,
    Expression<int>? diskonRupiah,
    Expression<String>? rak,
    Expression<int>? beratGram,
    Expression<String>? keterangan,
    Expression<bool>? tampilDiKasir,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (nama != null) 'nama': nama,
      if (kode != null) 'kode': kode,
      if (satuan != null) 'satuan': satuan,
      if (hargaBeli != null) 'harga_beli': hargaBeli,
      if (hargaJual != null) 'harga_jual': hargaJual,
      if (stokDihitung != null) 'stok_dihitung': stokDihitung,
      if (stokMinimum != null) 'stok_minimum': stokMinimum,
      if (diskonPersen != null) 'diskon_persen': diskonPersen,
      if (diskonRupiah != null) 'diskon_rupiah': diskonRupiah,
      if (rak != null) 'rak': rak,
      if (beratGram != null) 'berat_gram': beratGram,
      if (keterangan != null) 'keterangan': keterangan,
      if (tampilDiKasir != null) 'tampil_di_kasir': tampilDiKasir,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelBarangCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String?>? kategoriId,
    Value<String>? nama,
    Value<String>? kode,
    Value<String>? satuan,
    Value<int>? hargaBeli,
    Value<int>? hargaJual,
    Value<bool>? stokDihitung,
    Value<int?>? stokMinimum,
    Value<int?>? diskonPersen,
    Value<int?>? diskonRupiah,
    Value<String?>? rak,
    Value<int?>? beratGram,
    Value<String?>? keterangan,
    Value<bool>? tampilDiKasir,
    Value<int>? rowid,
  }) {
    return TabelBarangCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      kategoriId: kategoriId ?? this.kategoriId,
      nama: nama ?? this.nama,
      kode: kode ?? this.kode,
      satuan: satuan ?? this.satuan,
      hargaBeli: hargaBeli ?? this.hargaBeli,
      hargaJual: hargaJual ?? this.hargaJual,
      stokDihitung: stokDihitung ?? this.stokDihitung,
      stokMinimum: stokMinimum ?? this.stokMinimum,
      diskonPersen: diskonPersen ?? this.diskonPersen,
      diskonRupiah: diskonRupiah ?? this.diskonRupiah,
      rak: rak ?? this.rak,
      beratGram: beratGram ?? this.beratGram,
      keterangan: keterangan ?? this.keterangan,
      tampilDiKasir: tampilDiKasir ?? this.tampilDiKasir,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelBarangTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelBarangTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelBarangTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (kategoriId.present) {
      map['kategori_id'] = Variable<String>(kategoriId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (kode.present) {
      map['kode'] = Variable<String>(kode.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (hargaBeli.present) {
      map['harga_beli'] = Variable<int>(hargaBeli.value);
    }
    if (hargaJual.present) {
      map['harga_jual'] = Variable<int>(hargaJual.value);
    }
    if (stokDihitung.present) {
      map['stok_dihitung'] = Variable<bool>(stokDihitung.value);
    }
    if (stokMinimum.present) {
      map['stok_minimum'] = Variable<int>(stokMinimum.value);
    }
    if (diskonPersen.present) {
      map['diskon_persen'] = Variable<int>(diskonPersen.value);
    }
    if (diskonRupiah.present) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah.value);
    }
    if (rak.present) {
      map['rak'] = Variable<String>(rak.value);
    }
    if (beratGram.present) {
      map['berat_gram'] = Variable<int>(beratGram.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (tampilDiKasir.present) {
      map['tampil_di_kasir'] = Variable<bool>(tampilDiKasir.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelBarangCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('nama: $nama, ')
          ..write('kode: $kode, ')
          ..write('satuan: $satuan, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('hargaJual: $hargaJual, ')
          ..write('stokDihitung: $stokDihitung, ')
          ..write('stokMinimum: $stokMinimum, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('rak: $rak, ')
          ..write('beratGram: $beratGram, ')
          ..write('keterangan: $keterangan, ')
          ..write('tampilDiKasir: $tampilDiKasir, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelLaciTable extends TabelLaci with TableInfo<$TabelLaciTable, Laci> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelLaciTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelLaciTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelLaciTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelLaciTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'laci';
  @override
  VerificationContext validateIntegrity(
    Insertable<Laci> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Laci map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Laci(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelLaciTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelLaciTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelLaciTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
    );
  }

  @override
  $TabelLaciTable createAlias(String alias) {
    return $TabelLaciTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Laci extends DataClass implements Insertable<Laci> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final String nama;
  const Laci({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.nama,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelLaciTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelLaciTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelLaciTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nama'] = Variable<String>(nama);
    return map;
  }

  TabelLaciCompanion toCompanion(bool nullToAbsent) {
    return TabelLaciCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      nama: Value(nama),
    );
  }

  factory Laci.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Laci(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      nama: serializer.fromJson<String>(json['nama']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'nama': serializer.toJson<String>(nama),
    };
  }

  Laci copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? nama,
  }) => Laci(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    nama: nama ?? this.nama,
  );
  Laci copyWithCompanion(TabelLaciCompanion data) {
    return Laci(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      nama: data.nama.present ? data.nama.value : this.nama,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Laci(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Laci &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.nama == this.nama);
}

class TabelLaciCompanion extends UpdateCompanion<Laci> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> nama;
  final Value<int> rowid;
  const TabelLaciCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.nama = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelLaciCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String nama,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       nama = Value(nama);
  static Insertable<Laci> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? nama,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (nama != null) 'nama': nama,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelLaciCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? nama,
    Value<int>? rowid,
  }) {
    return TabelLaciCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      nama: nama ?? this.nama,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelLaciTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelLaciTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelLaciTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelLaciCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelShiftTable extends TabelShift
    with TableInfo<$TabelShiftTable, Shift> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelShiftTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelShiftTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelShiftTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelShiftTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _laciIdMeta = const VerificationMeta('laciId');
  @override
  late final GeneratedColumn<String> laciId = GeneratedColumn<String>(
    'laci_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES laci (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibukaPada =
      GeneratedColumn<int>(
        'dibuka_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelShiftTable.$converterdibukaPada);
  static const VerificationMeta _uangAwalMeta = const VerificationMeta(
    'uangAwal',
  );
  @override
  late final GeneratedColumn<int> uangAwal = GeneratedColumn<int>(
    'uang_awal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> ditutupPada =
      GeneratedColumn<int>(
        'ditutup_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelShiftTable.$converterditutupPadan);
  static const VerificationMeta _seharusnyaMeta = const VerificationMeta(
    'seharusnya',
  );
  @override
  late final GeneratedColumn<int> seharusnya = GeneratedColumn<int>(
    'seharusnya',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _terhitungMeta = const VerificationMeta(
    'terhitung',
  );
  @override
  late final GeneratedColumn<int> terhitung = GeneratedColumn<int>(
    'terhitung',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ditinggalMeta = const VerificationMeta(
    'ditinggal',
  );
  @override
  late final GeneratedColumn<int> ditinggal = GeneratedColumn<int>(
    'ditinggal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    perangkatId,
    laciId,
    stafId,
    dibukaPada,
    uangAwal,
    ditutupPada,
    seharusnya,
    terhitung,
    ditinggal,
    catatan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shift';
  @override
  VerificationContext validateIntegrity(
    Insertable<Shift> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('laci_id')) {
      context.handle(
        _laciIdMeta,
        laciId.isAcceptableOrUnknown(data['laci_id']!, _laciIdMeta),
      );
    } else if (isInserting) {
      context.missing(_laciIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('uang_awal')) {
      context.handle(
        _uangAwalMeta,
        uangAwal.isAcceptableOrUnknown(data['uang_awal']!, _uangAwalMeta),
      );
    } else if (isInserting) {
      context.missing(_uangAwalMeta);
    }
    if (data.containsKey('seharusnya')) {
      context.handle(
        _seharusnyaMeta,
        seharusnya.isAcceptableOrUnknown(data['seharusnya']!, _seharusnyaMeta),
      );
    }
    if (data.containsKey('terhitung')) {
      context.handle(
        _terhitungMeta,
        terhitung.isAcceptableOrUnknown(data['terhitung']!, _terhitungMeta),
      );
    }
    if (data.containsKey('ditinggal')) {
      context.handle(
        _ditinggalMeta,
        ditinggal.isAcceptableOrUnknown(data['ditinggal']!, _ditinggalMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Shift map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Shift(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelShiftTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelShiftTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelShiftTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      laciId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}laci_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      dibukaPada: $TabelShiftTable.$converterdibukaPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuka_pada'],
        )!,
      ),
      uangAwal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}uang_awal'],
      )!,
      ditutupPada: $TabelShiftTable.$converterditutupPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ditutup_pada'],
        ),
      ),
      seharusnya: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seharusnya'],
      ),
      terhitung: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}terhitung'],
      ),
      ditinggal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ditinggal'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
    );
  }

  @override
  $TabelShiftTable createAlias(String alias) {
    return $TabelShiftTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<DateTime, int> $converterdibukaPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterditutupPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterditutupPadan =
      NullAwareTypeConverter.wrap($converterditutupPada);
  @override
  bool get isStrict => true;
}

class Shift extends DataClass implements Insertable<Shift> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final String perangkatId;
  final String laciId;
  final String stafId;
  final DateTime dibukaPada;
  final int uangAwal;
  final DateTime? ditutupPada;
  final int? seharusnya;
  final int? terhitung;
  final int? ditinggal;
  final String? catatan;
  const Shift({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    required this.laciId,
    required this.stafId,
    required this.dibukaPada,
    required this.uangAwal,
    this.ditutupPada,
    this.seharusnya,
    this.terhitung,
    this.ditinggal,
    this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelShiftTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelShiftTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelShiftTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['laci_id'] = Variable<String>(laciId);
    map['staf_id'] = Variable<String>(stafId);
    {
      map['dibuka_pada'] = Variable<int>(
        $TabelShiftTable.$converterdibukaPada.toSql(dibukaPada),
      );
    }
    map['uang_awal'] = Variable<int>(uangAwal);
    if (!nullToAbsent || ditutupPada != null) {
      map['ditutup_pada'] = Variable<int>(
        $TabelShiftTable.$converterditutupPadan.toSql(ditutupPada),
      );
    }
    if (!nullToAbsent || seharusnya != null) {
      map['seharusnya'] = Variable<int>(seharusnya);
    }
    if (!nullToAbsent || terhitung != null) {
      map['terhitung'] = Variable<int>(terhitung);
    }
    if (!nullToAbsent || ditinggal != null) {
      map['ditinggal'] = Variable<int>(ditinggal);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    return map;
  }

  TabelShiftCompanion toCompanion(bool nullToAbsent) {
    return TabelShiftCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      laciId: Value(laciId),
      stafId: Value(stafId),
      dibukaPada: Value(dibukaPada),
      uangAwal: Value(uangAwal),
      ditutupPada: ditutupPada == null && nullToAbsent
          ? const Value.absent()
          : Value(ditutupPada),
      seharusnya: seharusnya == null && nullToAbsent
          ? const Value.absent()
          : Value(seharusnya),
      terhitung: terhitung == null && nullToAbsent
          ? const Value.absent()
          : Value(terhitung),
      ditinggal: ditinggal == null && nullToAbsent
          ? const Value.absent()
          : Value(ditinggal),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
    );
  }

  factory Shift.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Shift(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      laciId: serializer.fromJson<String>(json['laciId']),
      stafId: serializer.fromJson<String>(json['stafId']),
      dibukaPada: serializer.fromJson<DateTime>(json['dibukaPada']),
      uangAwal: serializer.fromJson<int>(json['uangAwal']),
      ditutupPada: serializer.fromJson<DateTime?>(json['ditutupPada']),
      seharusnya: serializer.fromJson<int?>(json['seharusnya']),
      terhitung: serializer.fromJson<int?>(json['terhitung']),
      ditinggal: serializer.fromJson<int?>(json['ditinggal']),
      catatan: serializer.fromJson<String?>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'laciId': serializer.toJson<String>(laciId),
      'stafId': serializer.toJson<String>(stafId),
      'dibukaPada': serializer.toJson<DateTime>(dibukaPada),
      'uangAwal': serializer.toJson<int>(uangAwal),
      'ditutupPada': serializer.toJson<DateTime?>(ditutupPada),
      'seharusnya': serializer.toJson<int?>(seharusnya),
      'terhitung': serializer.toJson<int?>(terhitung),
      'ditinggal': serializer.toJson<int?>(ditinggal),
      'catatan': serializer.toJson<String?>(catatan),
    };
  }

  Shift copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    String? laciId,
    String? stafId,
    DateTime? dibukaPada,
    int? uangAwal,
    Value<DateTime?> ditutupPada = const Value.absent(),
    Value<int?> seharusnya = const Value.absent(),
    Value<int?> terhitung = const Value.absent(),
    Value<int?> ditinggal = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
  }) => Shift(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    laciId: laciId ?? this.laciId,
    stafId: stafId ?? this.stafId,
    dibukaPada: dibukaPada ?? this.dibukaPada,
    uangAwal: uangAwal ?? this.uangAwal,
    ditutupPada: ditutupPada.present ? ditutupPada.value : this.ditutupPada,
    seharusnya: seharusnya.present ? seharusnya.value : this.seharusnya,
    terhitung: terhitung.present ? terhitung.value : this.terhitung,
    ditinggal: ditinggal.present ? ditinggal.value : this.ditinggal,
    catatan: catatan.present ? catatan.value : this.catatan,
  );
  Shift copyWithCompanion(TabelShiftCompanion data) {
    return Shift(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      laciId: data.laciId.present ? data.laciId.value : this.laciId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      dibukaPada: data.dibukaPada.present
          ? data.dibukaPada.value
          : this.dibukaPada,
      uangAwal: data.uangAwal.present ? data.uangAwal.value : this.uangAwal,
      ditutupPada: data.ditutupPada.present
          ? data.ditutupPada.value
          : this.ditutupPada,
      seharusnya: data.seharusnya.present
          ? data.seharusnya.value
          : this.seharusnya,
      terhitung: data.terhitung.present ? data.terhitung.value : this.terhitung,
      ditinggal: data.ditinggal.present ? data.ditinggal.value : this.ditinggal,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Shift(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('laciId: $laciId, ')
          ..write('stafId: $stafId, ')
          ..write('dibukaPada: $dibukaPada, ')
          ..write('uangAwal: $uangAwal, ')
          ..write('ditutupPada: $ditutupPada, ')
          ..write('seharusnya: $seharusnya, ')
          ..write('terhitung: $terhitung, ')
          ..write('ditinggal: $ditinggal, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    perangkatId,
    laciId,
    stafId,
    dibukaPada,
    uangAwal,
    ditutupPada,
    seharusnya,
    terhitung,
    ditinggal,
    catatan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Shift &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.laciId == this.laciId &&
          other.stafId == this.stafId &&
          other.dibukaPada == this.dibukaPada &&
          other.uangAwal == this.uangAwal &&
          other.ditutupPada == this.ditutupPada &&
          other.seharusnya == this.seharusnya &&
          other.terhitung == this.terhitung &&
          other.ditinggal == this.ditinggal &&
          other.catatan == this.catatan);
}

class TabelShiftCompanion extends UpdateCompanion<Shift> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String> laciId;
  final Value<String> stafId;
  final Value<DateTime> dibukaPada;
  final Value<int> uangAwal;
  final Value<DateTime?> ditutupPada;
  final Value<int?> seharusnya;
  final Value<int?> terhitung;
  final Value<int?> ditinggal;
  final Value<String?> catatan;
  final Value<int> rowid;
  const TabelShiftCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.laciId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.dibukaPada = const Value.absent(),
    this.uangAwal = const Value.absent(),
    this.ditutupPada = const Value.absent(),
    this.seharusnya = const Value.absent(),
    this.terhitung = const Value.absent(),
    this.ditinggal = const Value.absent(),
    this.catatan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelShiftCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    required String laciId,
    required String stafId,
    required DateTime dibukaPada,
    required int uangAwal,
    this.ditutupPada = const Value.absent(),
    this.seharusnya = const Value.absent(),
    this.terhitung = const Value.absent(),
    this.ditinggal = const Value.absent(),
    this.catatan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       laciId = Value(laciId),
       stafId = Value(stafId),
       dibukaPada = Value(dibukaPada),
       uangAwal = Value(uangAwal);
  static Insertable<Shift> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? laciId,
    Expression<String>? stafId,
    Expression<int>? dibukaPada,
    Expression<int>? uangAwal,
    Expression<int>? ditutupPada,
    Expression<int>? seharusnya,
    Expression<int>? terhitung,
    Expression<int>? ditinggal,
    Expression<String>? catatan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (laciId != null) 'laci_id': laciId,
      if (stafId != null) 'staf_id': stafId,
      if (dibukaPada != null) 'dibuka_pada': dibukaPada,
      if (uangAwal != null) 'uang_awal': uangAwal,
      if (ditutupPada != null) 'ditutup_pada': ditutupPada,
      if (seharusnya != null) 'seharusnya': seharusnya,
      if (terhitung != null) 'terhitung': terhitung,
      if (ditinggal != null) 'ditinggal': ditinggal,
      if (catatan != null) 'catatan': catatan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelShiftCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String>? laciId,
    Value<String>? stafId,
    Value<DateTime>? dibukaPada,
    Value<int>? uangAwal,
    Value<DateTime?>? ditutupPada,
    Value<int?>? seharusnya,
    Value<int?>? terhitung,
    Value<int?>? ditinggal,
    Value<String?>? catatan,
    Value<int>? rowid,
  }) {
    return TabelShiftCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      laciId: laciId ?? this.laciId,
      stafId: stafId ?? this.stafId,
      dibukaPada: dibukaPada ?? this.dibukaPada,
      uangAwal: uangAwal ?? this.uangAwal,
      ditutupPada: ditutupPada ?? this.ditutupPada,
      seharusnya: seharusnya ?? this.seharusnya,
      terhitung: terhitung ?? this.terhitung,
      ditinggal: ditinggal ?? this.ditinggal,
      catatan: catatan ?? this.catatan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelShiftTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelShiftTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelShiftTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (laciId.present) {
      map['laci_id'] = Variable<String>(laciId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (dibukaPada.present) {
      map['dibuka_pada'] = Variable<int>(
        $TabelShiftTable.$converterdibukaPada.toSql(dibukaPada.value),
      );
    }
    if (uangAwal.present) {
      map['uang_awal'] = Variable<int>(uangAwal.value);
    }
    if (ditutupPada.present) {
      map['ditutup_pada'] = Variable<int>(
        $TabelShiftTable.$converterditutupPadan.toSql(ditutupPada.value),
      );
    }
    if (seharusnya.present) {
      map['seharusnya'] = Variable<int>(seharusnya.value);
    }
    if (terhitung.present) {
      map['terhitung'] = Variable<int>(terhitung.value);
    }
    if (ditinggal.present) {
      map['ditinggal'] = Variable<int>(ditinggal.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelShiftCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('laciId: $laciId, ')
          ..write('stafId: $stafId, ')
          ..write('dibukaPada: $dibukaPada, ')
          ..write('uangAwal: $uangAwal, ')
          ..write('ditutupPada: $ditutupPada, ')
          ..write('seharusnya: $seharusnya, ')
          ..write('terhitung: $terhitung, ')
          ..write('ditinggal: $ditinggal, ')
          ..write('catatan: $catatan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPelangganTable extends TabelPelanggan
    with TableInfo<$TabelPelangganTable, Pelanggan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPelangganTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPelangganTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPelangganTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelPelangganTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _teleponMeta = const VerificationMeta(
    'telepon',
  );
  @override
  late final GeneratedColumn<String> telepon = GeneratedColumn<String>(
    'telepon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'alamat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    nama,
    telepon,
    alamat,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pelanggan';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pelanggan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('telepon')) {
      context.handle(
        _teleponMeta,
        telepon.isAcceptableOrUnknown(data['telepon']!, _teleponMeta),
      );
    }
    if (data.containsKey('alamat')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['alamat']!, _alamatMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pelanggan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pelanggan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelPelangganTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPelangganTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPelangganTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      telepon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telepon'],
      ),
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat'],
      ),
    );
  }

  @override
  $TabelPelangganTable createAlias(String alias) {
    return $TabelPelangganTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Pelanggan extends DataClass implements Insertable<Pelanggan> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String nama;
  final String? telepon;
  final String? alamat;
  const Pelanggan({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.nama,
    this.telepon,
    this.alamat,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPelangganTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPelangganTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPelangganTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || telepon != null) {
      map['telepon'] = Variable<String>(telepon);
    }
    if (!nullToAbsent || alamat != null) {
      map['alamat'] = Variable<String>(alamat);
    }
    return map;
  }

  TabelPelangganCompanion toCompanion(bool nullToAbsent) {
    return TabelPelangganCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      nama: Value(nama),
      telepon: telepon == null && nullToAbsent
          ? const Value.absent()
          : Value(telepon),
      alamat: alamat == null && nullToAbsent
          ? const Value.absent()
          : Value(alamat),
    );
  }

  factory Pelanggan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pelanggan(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      nama: serializer.fromJson<String>(json['nama']),
      telepon: serializer.fromJson<String?>(json['telepon']),
      alamat: serializer.fromJson<String?>(json['alamat']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'nama': serializer.toJson<String>(nama),
      'telepon': serializer.toJson<String?>(telepon),
      'alamat': serializer.toJson<String?>(alamat),
    };
  }

  Pelanggan copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? nama,
    Value<String?> telepon = const Value.absent(),
    Value<String?> alamat = const Value.absent(),
  }) => Pelanggan(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    nama: nama ?? this.nama,
    telepon: telepon.present ? telepon.value : this.telepon,
    alamat: alamat.present ? alamat.value : this.alamat,
  );
  Pelanggan copyWithCompanion(TabelPelangganCompanion data) {
    return Pelanggan(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      nama: data.nama.present ? data.nama.value : this.nama,
      telepon: data.telepon.present ? data.telepon.value : this.telepon,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pelanggan(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    nama,
    telepon,
    alamat,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pelanggan &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.nama == this.nama &&
          other.telepon == this.telepon &&
          other.alamat == this.alamat);
}

class TabelPelangganCompanion extends UpdateCompanion<Pelanggan> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> nama;
  final Value<String?> telepon;
  final Value<String?> alamat;
  final Value<int> rowid;
  const TabelPelangganCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.nama = const Value.absent(),
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPelangganCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String nama,
    this.telepon = const Value.absent(),
    this.alamat = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       nama = Value(nama);
  static Insertable<Pelanggan> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? nama,
    Expression<String>? telepon,
    Expression<String>? alamat,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (nama != null) 'nama': nama,
      if (telepon != null) 'telepon': telepon,
      if (alamat != null) 'alamat': alamat,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPelangganCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? nama,
    Value<String?>? telepon,
    Value<String?>? alamat,
    Value<int>? rowid,
  }) {
    return TabelPelangganCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      nama: nama ?? this.nama,
      telepon: telepon ?? this.telepon,
      alamat: alamat ?? this.alamat,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPelangganTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPelangganTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPelangganTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (telepon.present) {
      map['telepon'] = Variable<String>(telepon.value);
    }
    if (alamat.present) {
      map['alamat'] = Variable<String>(alamat.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPelangganCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('nama: $nama, ')
          ..write('telepon: $telepon, ')
          ..write('alamat: $alamat, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPesananTertahanTable extends TabelPesananTertahan
    with TableInfo<$TabelPesananTertahanTable, PesananTertahan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPesananTertahanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $TabelPesananTertahanTable.$converterdibuatPada,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $TabelPesananTertahanTable.$converterdiubahPada,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>(
        $TabelPesananTertahanTable.$converterdihapusPadan,
      );
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisPesanan, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JenisPesanan>($TabelPesananTertahanTable.$converterjenis);
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mejaMeta = const VerificationMeta('meja');
  @override
  late final GeneratedColumn<String> meja = GeneratedColumn<String>(
    'meja',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pelangganIdMeta = const VerificationMeta(
    'pelangganId',
  );
  @override
  late final GeneratedColumn<String> pelangganId = GeneratedColumn<String>(
    'pelanggan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pelanggan (id)',
    ),
  );
  static const VerificationMeta _namaDiskonMeta = const VerificationMeta(
    'namaDiskon',
  );
  @override
  late final GeneratedColumn<String> namaDiskon = GeneratedColumn<String>(
    'nama_diskon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonPersenMeta = const VerificationMeta(
    'diskonPersen',
  );
  @override
  late final GeneratedColumn<int> diskonPersen = GeneratedColumn<int>(
    'diskon_persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonRupiahMeta = const VerificationMeta(
    'diskonRupiah',
  );
  @override
  late final GeneratedColumn<int> diskonRupiah = GeneratedColumn<int>(
    'diskon_rupiah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _layananPersenMeta = const VerificationMeta(
    'layananPersen',
  );
  @override
  late final GeneratedColumn<int> layananPersen = GeneratedColumn<int>(
    'layanan_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _namaPajakMeta = const VerificationMeta(
    'namaPajak',
  );
  @override
  late final GeneratedColumn<String> namaPajak = GeneratedColumn<String>(
    'nama_pajak',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pajakPersenMeta = const VerificationMeta(
    'pajakPersen',
  );
  @override
  late final GeneratedColumn<int> pajakPersen = GeneratedColumn<int>(
    'pajak_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> selesaiPada =
      GeneratedColumn<int>(
        'selesai_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>(
        $TabelPesananTertahanTable.$converterselesaiPadan,
      );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> diarsipkanPada =
      GeneratedColumn<int>(
        'diarsipkan_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>(
        $TabelPesananTertahanTable.$converterdiarsipkanPadan,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    jenis,
    nama,
    meja,
    catatan,
    pelangganId,
    namaDiskon,
    diskonPersen,
    diskonRupiah,
    layananPersen,
    namaPajak,
    pajakPersen,
    perangkatId,
    stafId,
    selesaiPada,
    diarsipkanPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pesanan_tertahan';
  @override
  VerificationContext validateIntegrity(
    Insertable<PesananTertahan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    }
    if (data.containsKey('meja')) {
      context.handle(
        _mejaMeta,
        meja.isAcceptableOrUnknown(data['meja']!, _mejaMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('pelanggan_id')) {
      context.handle(
        _pelangganIdMeta,
        pelangganId.isAcceptableOrUnknown(
          data['pelanggan_id']!,
          _pelangganIdMeta,
        ),
      );
    }
    if (data.containsKey('nama_diskon')) {
      context.handle(
        _namaDiskonMeta,
        namaDiskon.isAcceptableOrUnknown(data['nama_diskon']!, _namaDiskonMeta),
      );
    }
    if (data.containsKey('diskon_persen')) {
      context.handle(
        _diskonPersenMeta,
        diskonPersen.isAcceptableOrUnknown(
          data['diskon_persen']!,
          _diskonPersenMeta,
        ),
      );
    }
    if (data.containsKey('diskon_rupiah')) {
      context.handle(
        _diskonRupiahMeta,
        diskonRupiah.isAcceptableOrUnknown(
          data['diskon_rupiah']!,
          _diskonRupiahMeta,
        ),
      );
    }
    if (data.containsKey('layanan_persen')) {
      context.handle(
        _layananPersenMeta,
        layananPersen.isAcceptableOrUnknown(
          data['layanan_persen']!,
          _layananPersenMeta,
        ),
      );
    }
    if (data.containsKey('nama_pajak')) {
      context.handle(
        _namaPajakMeta,
        namaPajak.isAcceptableOrUnknown(data['nama_pajak']!, _namaPajakMeta),
      );
    }
    if (data.containsKey('pajak_persen')) {
      context.handle(
        _pajakPersenMeta,
        pajakPersen.isAcceptableOrUnknown(
          data['pajak_persen']!,
          _pajakPersenMeta,
        ),
      );
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PesananTertahan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PesananTertahan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelPesananTertahanTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPesananTertahanTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPesananTertahanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      jenis: $TabelPesananTertahanTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      ),
      meja: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meja'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      pelangganId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pelanggan_id'],
      ),
      namaDiskon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_diskon'],
      ),
      diskonPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_persen'],
      ),
      diskonRupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_rupiah'],
      ),
      layananPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}layanan_persen'],
      )!,
      namaPajak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pajak'],
      ),
      pajakPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pajak_persen'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      selesaiPada: $TabelPesananTertahanTable.$converterselesaiPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}selesai_pada'],
        ),
      ),
      diarsipkanPada: $TabelPesananTertahanTable.$converterdiarsipkanPadan
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.int,
              data['${effectivePrefix}diarsipkan_pada'],
            ),
          ),
    );
  }

  @override
  $TabelPesananTertahanTable createAlias(String alias) {
    return $TabelPesananTertahanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<JenisPesanan, String> $converterjenis =
      const PengubahKode(JenisPesanan.values, cadangan: JenisPesanan.umum);
  static TypeConverter<DateTime, int> $converterselesaiPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterselesaiPadan =
      NullAwareTypeConverter.wrap($converterselesaiPada);
  static TypeConverter<DateTime, int> $converterdiarsipkanPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdiarsipkanPadan =
      NullAwareTypeConverter.wrap($converterdiarsipkanPada);
  @override
  bool get isStrict => true;
}

class PesananTertahan extends DataClass implements Insertable<PesananTertahan> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final JenisPesanan jenis;
  final String? nama;
  final String? meja;
  final String? catatan;
  final String? pelangganId;
  final String? namaDiskon;
  final int? diskonPersen;
  final int? diskonRupiah;
  final int layananPersen;
  final String? namaPajak;
  final int pajakPersen;
  final String perangkatId;
  final String stafId;

  /// Semua isinya sudah menjadi nota.
  final DateTime? selesaiPada;

  /// Dihapus kasir, dan masih bisa dilihat di Arsip.
  final DateTime? diarsipkanPada;
  const PesananTertahan({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.jenis,
    this.nama,
    this.meja,
    this.catatan,
    this.pelangganId,
    this.namaDiskon,
    this.diskonPersen,
    this.diskonRupiah,
    required this.layananPersen,
    this.namaPajak,
    required this.pajakPersen,
    required this.perangkatId,
    required this.stafId,
    this.selesaiPada,
    this.diarsipkanPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    {
      map['jenis'] = Variable<String>(
        $TabelPesananTertahanTable.$converterjenis.toSql(jenis),
      );
    }
    if (!nullToAbsent || nama != null) {
      map['nama'] = Variable<String>(nama);
    }
    if (!nullToAbsent || meja != null) {
      map['meja'] = Variable<String>(meja);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    if (!nullToAbsent || pelangganId != null) {
      map['pelanggan_id'] = Variable<String>(pelangganId);
    }
    if (!nullToAbsent || namaDiskon != null) {
      map['nama_diskon'] = Variable<String>(namaDiskon);
    }
    if (!nullToAbsent || diskonPersen != null) {
      map['diskon_persen'] = Variable<int>(diskonPersen);
    }
    if (!nullToAbsent || diskonRupiah != null) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah);
    }
    map['layanan_persen'] = Variable<int>(layananPersen);
    if (!nullToAbsent || namaPajak != null) {
      map['nama_pajak'] = Variable<String>(namaPajak);
    }
    map['pajak_persen'] = Variable<int>(pajakPersen);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['staf_id'] = Variable<String>(stafId);
    if (!nullToAbsent || selesaiPada != null) {
      map['selesai_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterselesaiPadan.toSql(selesaiPada),
      );
    }
    if (!nullToAbsent || diarsipkanPada != null) {
      map['diarsipkan_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdiarsipkanPadan.toSql(
          diarsipkanPada,
        ),
      );
    }
    return map;
  }

  TabelPesananTertahanCompanion toCompanion(bool nullToAbsent) {
    return TabelPesananTertahanCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      jenis: Value(jenis),
      nama: nama == null && nullToAbsent ? const Value.absent() : Value(nama),
      meja: meja == null && nullToAbsent ? const Value.absent() : Value(meja),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      pelangganId: pelangganId == null && nullToAbsent
          ? const Value.absent()
          : Value(pelangganId),
      namaDiskon: namaDiskon == null && nullToAbsent
          ? const Value.absent()
          : Value(namaDiskon),
      diskonPersen: diskonPersen == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonPersen),
      diskonRupiah: diskonRupiah == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonRupiah),
      layananPersen: Value(layananPersen),
      namaPajak: namaPajak == null && nullToAbsent
          ? const Value.absent()
          : Value(namaPajak),
      pajakPersen: Value(pajakPersen),
      perangkatId: Value(perangkatId),
      stafId: Value(stafId),
      selesaiPada: selesaiPada == null && nullToAbsent
          ? const Value.absent()
          : Value(selesaiPada),
      diarsipkanPada: diarsipkanPada == null && nullToAbsent
          ? const Value.absent()
          : Value(diarsipkanPada),
    );
  }

  factory PesananTertahan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PesananTertahan(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      jenis: serializer.fromJson<JenisPesanan>(json['jenis']),
      nama: serializer.fromJson<String?>(json['nama']),
      meja: serializer.fromJson<String?>(json['meja']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      pelangganId: serializer.fromJson<String?>(json['pelangganId']),
      namaDiskon: serializer.fromJson<String?>(json['namaDiskon']),
      diskonPersen: serializer.fromJson<int?>(json['diskonPersen']),
      diskonRupiah: serializer.fromJson<int?>(json['diskonRupiah']),
      layananPersen: serializer.fromJson<int>(json['layananPersen']),
      namaPajak: serializer.fromJson<String?>(json['namaPajak']),
      pajakPersen: serializer.fromJson<int>(json['pajakPersen']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      stafId: serializer.fromJson<String>(json['stafId']),
      selesaiPada: serializer.fromJson<DateTime?>(json['selesaiPada']),
      diarsipkanPada: serializer.fromJson<DateTime?>(json['diarsipkanPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'jenis': serializer.toJson<JenisPesanan>(jenis),
      'nama': serializer.toJson<String?>(nama),
      'meja': serializer.toJson<String?>(meja),
      'catatan': serializer.toJson<String?>(catatan),
      'pelangganId': serializer.toJson<String?>(pelangganId),
      'namaDiskon': serializer.toJson<String?>(namaDiskon),
      'diskonPersen': serializer.toJson<int?>(diskonPersen),
      'diskonRupiah': serializer.toJson<int?>(diskonRupiah),
      'layananPersen': serializer.toJson<int>(layananPersen),
      'namaPajak': serializer.toJson<String?>(namaPajak),
      'pajakPersen': serializer.toJson<int>(pajakPersen),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'stafId': serializer.toJson<String>(stafId),
      'selesaiPada': serializer.toJson<DateTime?>(selesaiPada),
      'diarsipkanPada': serializer.toJson<DateTime?>(diarsipkanPada),
    };
  }

  PesananTertahan copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    JenisPesanan? jenis,
    Value<String?> nama = const Value.absent(),
    Value<String?> meja = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
    Value<String?> pelangganId = const Value.absent(),
    Value<String?> namaDiskon = const Value.absent(),
    Value<int?> diskonPersen = const Value.absent(),
    Value<int?> diskonRupiah = const Value.absent(),
    int? layananPersen,
    Value<String?> namaPajak = const Value.absent(),
    int? pajakPersen,
    String? perangkatId,
    String? stafId,
    Value<DateTime?> selesaiPada = const Value.absent(),
    Value<DateTime?> diarsipkanPada = const Value.absent(),
  }) => PesananTertahan(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    jenis: jenis ?? this.jenis,
    nama: nama.present ? nama.value : this.nama,
    meja: meja.present ? meja.value : this.meja,
    catatan: catatan.present ? catatan.value : this.catatan,
    pelangganId: pelangganId.present ? pelangganId.value : this.pelangganId,
    namaDiskon: namaDiskon.present ? namaDiskon.value : this.namaDiskon,
    diskonPersen: diskonPersen.present ? diskonPersen.value : this.diskonPersen,
    diskonRupiah: diskonRupiah.present ? diskonRupiah.value : this.diskonRupiah,
    layananPersen: layananPersen ?? this.layananPersen,
    namaPajak: namaPajak.present ? namaPajak.value : this.namaPajak,
    pajakPersen: pajakPersen ?? this.pajakPersen,
    perangkatId: perangkatId ?? this.perangkatId,
    stafId: stafId ?? this.stafId,
    selesaiPada: selesaiPada.present ? selesaiPada.value : this.selesaiPada,
    diarsipkanPada: diarsipkanPada.present
        ? diarsipkanPada.value
        : this.diarsipkanPada,
  );
  PesananTertahan copyWithCompanion(TabelPesananTertahanCompanion data) {
    return PesananTertahan(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      nama: data.nama.present ? data.nama.value : this.nama,
      meja: data.meja.present ? data.meja.value : this.meja,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      pelangganId: data.pelangganId.present
          ? data.pelangganId.value
          : this.pelangganId,
      namaDiskon: data.namaDiskon.present
          ? data.namaDiskon.value
          : this.namaDiskon,
      diskonPersen: data.diskonPersen.present
          ? data.diskonPersen.value
          : this.diskonPersen,
      diskonRupiah: data.diskonRupiah.present
          ? data.diskonRupiah.value
          : this.diskonRupiah,
      layananPersen: data.layananPersen.present
          ? data.layananPersen.value
          : this.layananPersen,
      namaPajak: data.namaPajak.present ? data.namaPajak.value : this.namaPajak,
      pajakPersen: data.pajakPersen.present
          ? data.pajakPersen.value
          : this.pajakPersen,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      selesaiPada: data.selesaiPada.present
          ? data.selesaiPada.value
          : this.selesaiPada,
      diarsipkanPada: data.diarsipkanPada.present
          ? data.diarsipkanPada.value
          : this.diarsipkanPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PesananTertahan(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('jenis: $jenis, ')
          ..write('nama: $nama, ')
          ..write('meja: $meja, ')
          ..write('catatan: $catatan, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('namaDiskon: $namaDiskon, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('layananPersen: $layananPersen, ')
          ..write('namaPajak: $namaPajak, ')
          ..write('pajakPersen: $pajakPersen, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('selesaiPada: $selesaiPada, ')
          ..write('diarsipkanPada: $diarsipkanPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    jenis,
    nama,
    meja,
    catatan,
    pelangganId,
    namaDiskon,
    diskonPersen,
    diskonRupiah,
    layananPersen,
    namaPajak,
    pajakPersen,
    perangkatId,
    stafId,
    selesaiPada,
    diarsipkanPada,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PesananTertahan &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.jenis == this.jenis &&
          other.nama == this.nama &&
          other.meja == this.meja &&
          other.catatan == this.catatan &&
          other.pelangganId == this.pelangganId &&
          other.namaDiskon == this.namaDiskon &&
          other.diskonPersen == this.diskonPersen &&
          other.diskonRupiah == this.diskonRupiah &&
          other.layananPersen == this.layananPersen &&
          other.namaPajak == this.namaPajak &&
          other.pajakPersen == this.pajakPersen &&
          other.perangkatId == this.perangkatId &&
          other.stafId == this.stafId &&
          other.selesaiPada == this.selesaiPada &&
          other.diarsipkanPada == this.diarsipkanPada);
}

class TabelPesananTertahanCompanion extends UpdateCompanion<PesananTertahan> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<JenisPesanan> jenis;
  final Value<String?> nama;
  final Value<String?> meja;
  final Value<String?> catatan;
  final Value<String?> pelangganId;
  final Value<String?> namaDiskon;
  final Value<int?> diskonPersen;
  final Value<int?> diskonRupiah;
  final Value<int> layananPersen;
  final Value<String?> namaPajak;
  final Value<int> pajakPersen;
  final Value<String> perangkatId;
  final Value<String> stafId;
  final Value<DateTime?> selesaiPada;
  final Value<DateTime?> diarsipkanPada;
  final Value<int> rowid;
  const TabelPesananTertahanCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.jenis = const Value.absent(),
    this.nama = const Value.absent(),
    this.meja = const Value.absent(),
    this.catatan = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.namaDiskon = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.layananPersen = const Value.absent(),
    this.namaPajak = const Value.absent(),
    this.pajakPersen = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.selesaiPada = const Value.absent(),
    this.diarsipkanPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPesananTertahanCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required JenisPesanan jenis,
    this.nama = const Value.absent(),
    this.meja = const Value.absent(),
    this.catatan = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.namaDiskon = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.layananPersen = const Value.absent(),
    this.namaPajak = const Value.absent(),
    this.pajakPersen = const Value.absent(),
    required String perangkatId,
    required String stafId,
    this.selesaiPada = const Value.absent(),
    this.diarsipkanPada = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       jenis = Value(jenis),
       perangkatId = Value(perangkatId),
       stafId = Value(stafId);
  static Insertable<PesananTertahan> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? jenis,
    Expression<String>? nama,
    Expression<String>? meja,
    Expression<String>? catatan,
    Expression<String>? pelangganId,
    Expression<String>? namaDiskon,
    Expression<int>? diskonPersen,
    Expression<int>? diskonRupiah,
    Expression<int>? layananPersen,
    Expression<String>? namaPajak,
    Expression<int>? pajakPersen,
    Expression<String>? perangkatId,
    Expression<String>? stafId,
    Expression<int>? selesaiPada,
    Expression<int>? diarsipkanPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (jenis != null) 'jenis': jenis,
      if (nama != null) 'nama': nama,
      if (meja != null) 'meja': meja,
      if (catatan != null) 'catatan': catatan,
      if (pelangganId != null) 'pelanggan_id': pelangganId,
      if (namaDiskon != null) 'nama_diskon': namaDiskon,
      if (diskonPersen != null) 'diskon_persen': diskonPersen,
      if (diskonRupiah != null) 'diskon_rupiah': diskonRupiah,
      if (layananPersen != null) 'layanan_persen': layananPersen,
      if (namaPajak != null) 'nama_pajak': namaPajak,
      if (pajakPersen != null) 'pajak_persen': pajakPersen,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (stafId != null) 'staf_id': stafId,
      if (selesaiPada != null) 'selesai_pada': selesaiPada,
      if (diarsipkanPada != null) 'diarsipkan_pada': diarsipkanPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPesananTertahanCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<JenisPesanan>? jenis,
    Value<String?>? nama,
    Value<String?>? meja,
    Value<String?>? catatan,
    Value<String?>? pelangganId,
    Value<String?>? namaDiskon,
    Value<int?>? diskonPersen,
    Value<int?>? diskonRupiah,
    Value<int>? layananPersen,
    Value<String?>? namaPajak,
    Value<int>? pajakPersen,
    Value<String>? perangkatId,
    Value<String>? stafId,
    Value<DateTime?>? selesaiPada,
    Value<DateTime?>? diarsipkanPada,
    Value<int>? rowid,
  }) {
    return TabelPesananTertahanCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      jenis: jenis ?? this.jenis,
      nama: nama ?? this.nama,
      meja: meja ?? this.meja,
      catatan: catatan ?? this.catatan,
      pelangganId: pelangganId ?? this.pelangganId,
      namaDiskon: namaDiskon ?? this.namaDiskon,
      diskonPersen: diskonPersen ?? this.diskonPersen,
      diskonRupiah: diskonRupiah ?? this.diskonRupiah,
      layananPersen: layananPersen ?? this.layananPersen,
      namaPajak: namaPajak ?? this.namaPajak,
      pajakPersen: pajakPersen ?? this.pajakPersen,
      perangkatId: perangkatId ?? this.perangkatId,
      stafId: stafId ?? this.stafId,
      selesaiPada: selesaiPada ?? this.selesaiPada,
      diarsipkanPada: diarsipkanPada ?? this.diarsipkanPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdihapusPadan.toSql(
          dihapusPada.value,
        ),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelPesananTertahanTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (meja.present) {
      map['meja'] = Variable<String>(meja.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (pelangganId.present) {
      map['pelanggan_id'] = Variable<String>(pelangganId.value);
    }
    if (namaDiskon.present) {
      map['nama_diskon'] = Variable<String>(namaDiskon.value);
    }
    if (diskonPersen.present) {
      map['diskon_persen'] = Variable<int>(diskonPersen.value);
    }
    if (diskonRupiah.present) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah.value);
    }
    if (layananPersen.present) {
      map['layanan_persen'] = Variable<int>(layananPersen.value);
    }
    if (namaPajak.present) {
      map['nama_pajak'] = Variable<String>(namaPajak.value);
    }
    if (pajakPersen.present) {
      map['pajak_persen'] = Variable<int>(pajakPersen.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (selesaiPada.present) {
      map['selesai_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterselesaiPadan.toSql(
          selesaiPada.value,
        ),
      );
    }
    if (diarsipkanPada.present) {
      map['diarsipkan_pada'] = Variable<int>(
        $TabelPesananTertahanTable.$converterdiarsipkanPadan.toSql(
          diarsipkanPada.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPesananTertahanCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('jenis: $jenis, ')
          ..write('nama: $nama, ')
          ..write('meja: $meja, ')
          ..write('catatan: $catatan, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('namaDiskon: $namaDiskon, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('layananPersen: $layananPersen, ')
          ..write('namaPajak: $namaPajak, ')
          ..write('pajakPersen: $pajakPersen, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('selesaiPada: $selesaiPada, ')
          ..write('diarsipkanPada: $diarsipkanPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelNotaTable extends TabelNota with TableInfo<$TabelNotaTable, Nota> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelNotaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelNotaTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _nomorMeta = const VerificationMeta('nomor');
  @override
  late final GeneratedColumn<String> nomor = GeneratedColumn<String>(
    'nomor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomorUrutMeta = const VerificationMeta(
    'nomorUrut',
  );
  @override
  late final GeneratedColumn<int> nomorUrut = GeneratedColumn<int>(
    'nomor_urut',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisNota, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JenisNota>($TabelNotaTable.$converterjenis);
  static const VerificationMeta _notaAsalIdMeta = const VerificationMeta(
    'notaAsalId',
  );
  @override
  late final GeneratedColumn<String> notaAsalId = GeneratedColumn<String>(
    'nota_asal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AlasanRetur?, String> alasan =
      GeneratedColumn<String>(
        'alasan',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<AlasanRetur?>($TabelNotaTable.$converteralasann);
  static const VerificationMeta _keteranganAlasanMeta = const VerificationMeta(
    'keteranganAlasan',
  );
  @override
  late final GeneratedColumn<String> keteranganAlasan = GeneratedColumn<String>(
    'keterangan_alasan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> waktu =
      GeneratedColumn<int>(
        'waktu',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelNotaTable.$converterwaktu);
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _disetujuiOlehMeta = const VerificationMeta(
    'disetujuiOleh',
  );
  @override
  late final GeneratedColumn<String> disetujuiOleh = GeneratedColumn<String>(
    'disetujui_oleh',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shift (id)',
    ),
  );
  static const VerificationMeta _pelangganIdMeta = const VerificationMeta(
    'pelangganId',
  );
  @override
  late final GeneratedColumn<String> pelangganId = GeneratedColumn<String>(
    'pelanggan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pelanggan (id)',
    ),
  );
  static const VerificationMeta _namaPelangganMeta = const VerificationMeta(
    'namaPelanggan',
  );
  @override
  late final GeneratedColumn<String> namaPelanggan = GeneratedColumn<String>(
    'nama_pelanggan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesananIdMeta = const VerificationMeta(
    'pesananId',
  );
  @override
  late final GeneratedColumn<String> pesananId = GeneratedColumn<String>(
    'pesanan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pesanan_tertahan (id)',
    ),
  );
  static const VerificationMeta _mejaMeta = const VerificationMeta('meja');
  @override
  late final GeneratedColumn<String> meja = GeneratedColumn<String>(
    'meja',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaDiskonMeta = const VerificationMeta(
    'namaDiskon',
  );
  @override
  late final GeneratedColumn<String> namaDiskon = GeneratedColumn<String>(
    'nama_diskon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonPersenMeta = const VerificationMeta(
    'diskonPersen',
  );
  @override
  late final GeneratedColumn<int> diskonPersen = GeneratedColumn<int>(
    'diskon_persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonMeta = const VerificationMeta('diskon');
  @override
  late final GeneratedColumn<int> diskon = GeneratedColumn<int>(
    'diskon',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _layananPersenMeta = const VerificationMeta(
    'layananPersen',
  );
  @override
  late final GeneratedColumn<int> layananPersen = GeneratedColumn<int>(
    'layanan_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _layananMeta = const VerificationMeta(
    'layanan',
  );
  @override
  late final GeneratedColumn<int> layanan = GeneratedColumn<int>(
    'layanan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _namaPajakMeta = const VerificationMeta(
    'namaPajak',
  );
  @override
  late final GeneratedColumn<String> namaPajak = GeneratedColumn<String>(
    'nama_pajak',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pajakPersenMeta = const VerificationMeta(
    'pajakPersen',
  );
  @override
  late final GeneratedColumn<int> pajakPersen = GeneratedColumn<int>(
    'pajak_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pajakMeta = const VerificationMeta('pajak');
  @override
  late final GeneratedColumn<int> pajak = GeneratedColumn<int>(
    'pajak',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _biayaLainMeta = const VerificationMeta(
    'biayaLain',
  );
  @override
  late final GeneratedColumn<int> biayaLain = GeneratedColumn<int>(
    'biaya_lain',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pembulatanMeta = const VerificationMeta(
    'pembulatan',
  );
  @override
  late final GeneratedColumn<int> pembulatan = GeneratedColumn<int>(
    'pembulatan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _untungMeta = const VerificationMeta('untung');
  @override
  late final GeneratedColumn<int> untung = GeneratedColumn<int>(
    'untung',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mdrMeta = const VerificationMeta('mdr');
  @override
  late final GeneratedColumn<int> mdr = GeneratedColumn<int>(
    'mdr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    nomor,
    nomorUrut,
    jenis,
    notaAsalId,
    alasan,
    keteranganAlasan,
    waktu,
    stafId,
    disetujuiOleh,
    shiftId,
    pelangganId,
    namaPelanggan,
    pesananId,
    meja,
    keterangan,
    subtotal,
    namaDiskon,
    diskonPersen,
    diskon,
    layananPersen,
    layanan,
    namaPajak,
    pajakPersen,
    pajak,
    biayaLain,
    pembulatan,
    total,
    untung,
    mdr,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nota';
  @override
  VerificationContext validateIntegrity(
    Insertable<Nota> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('nomor')) {
      context.handle(
        _nomorMeta,
        nomor.isAcceptableOrUnknown(data['nomor']!, _nomorMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorMeta);
    }
    if (data.containsKey('nomor_urut')) {
      context.handle(
        _nomorUrutMeta,
        nomorUrut.isAcceptableOrUnknown(data['nomor_urut']!, _nomorUrutMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorUrutMeta);
    }
    if (data.containsKey('nota_asal_id')) {
      context.handle(
        _notaAsalIdMeta,
        notaAsalId.isAcceptableOrUnknown(
          data['nota_asal_id']!,
          _notaAsalIdMeta,
        ),
      );
    }
    if (data.containsKey('keterangan_alasan')) {
      context.handle(
        _keteranganAlasanMeta,
        keteranganAlasan.isAcceptableOrUnknown(
          data['keterangan_alasan']!,
          _keteranganAlasanMeta,
        ),
      );
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('disetujui_oleh')) {
      context.handle(
        _disetujuiOlehMeta,
        disetujuiOleh.isAcceptableOrUnknown(
          data['disetujui_oleh']!,
          _disetujuiOlehMeta,
        ),
      );
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    }
    if (data.containsKey('pelanggan_id')) {
      context.handle(
        _pelangganIdMeta,
        pelangganId.isAcceptableOrUnknown(
          data['pelanggan_id']!,
          _pelangganIdMeta,
        ),
      );
    }
    if (data.containsKey('nama_pelanggan')) {
      context.handle(
        _namaPelangganMeta,
        namaPelanggan.isAcceptableOrUnknown(
          data['nama_pelanggan']!,
          _namaPelangganMeta,
        ),
      );
    }
    if (data.containsKey('pesanan_id')) {
      context.handle(
        _pesananIdMeta,
        pesananId.isAcceptableOrUnknown(data['pesanan_id']!, _pesananIdMeta),
      );
    }
    if (data.containsKey('meja')) {
      context.handle(
        _mejaMeta,
        meja.isAcceptableOrUnknown(data['meja']!, _mejaMeta),
      );
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('nama_diskon')) {
      context.handle(
        _namaDiskonMeta,
        namaDiskon.isAcceptableOrUnknown(data['nama_diskon']!, _namaDiskonMeta),
      );
    }
    if (data.containsKey('diskon_persen')) {
      context.handle(
        _diskonPersenMeta,
        diskonPersen.isAcceptableOrUnknown(
          data['diskon_persen']!,
          _diskonPersenMeta,
        ),
      );
    }
    if (data.containsKey('diskon')) {
      context.handle(
        _diskonMeta,
        diskon.isAcceptableOrUnknown(data['diskon']!, _diskonMeta),
      );
    }
    if (data.containsKey('layanan_persen')) {
      context.handle(
        _layananPersenMeta,
        layananPersen.isAcceptableOrUnknown(
          data['layanan_persen']!,
          _layananPersenMeta,
        ),
      );
    }
    if (data.containsKey('layanan')) {
      context.handle(
        _layananMeta,
        layanan.isAcceptableOrUnknown(data['layanan']!, _layananMeta),
      );
    }
    if (data.containsKey('nama_pajak')) {
      context.handle(
        _namaPajakMeta,
        namaPajak.isAcceptableOrUnknown(data['nama_pajak']!, _namaPajakMeta),
      );
    }
    if (data.containsKey('pajak_persen')) {
      context.handle(
        _pajakPersenMeta,
        pajakPersen.isAcceptableOrUnknown(
          data['pajak_persen']!,
          _pajakPersenMeta,
        ),
      );
    }
    if (data.containsKey('pajak')) {
      context.handle(
        _pajakMeta,
        pajak.isAcceptableOrUnknown(data['pajak']!, _pajakMeta),
      );
    }
    if (data.containsKey('biaya_lain')) {
      context.handle(
        _biayaLainMeta,
        biayaLain.isAcceptableOrUnknown(data['biaya_lain']!, _biayaLainMeta),
      );
    }
    if (data.containsKey('pembulatan')) {
      context.handle(
        _pembulatanMeta,
        pembulatan.isAcceptableOrUnknown(data['pembulatan']!, _pembulatanMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('untung')) {
      context.handle(
        _untungMeta,
        untung.isAcceptableOrUnknown(data['untung']!, _untungMeta),
      );
    } else if (isInserting) {
      context.missing(_untungMeta);
    }
    if (data.containsKey('mdr')) {
      context.handle(
        _mdrMeta,
        mdr.isAcceptableOrUnknown(data['mdr']!, _mdrMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {tokoId, nomor},
  ];
  @override
  Nota map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Nota(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelNotaTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      nomor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nomor'],
      )!,
      nomorUrut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nomor_urut'],
      )!,
      jenis: $TabelNotaTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      notaAsalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_asal_id'],
      ),
      alasan: $TabelNotaTable.$converteralasann.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}alasan'],
        ),
      ),
      keteranganAlasan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan_alasan'],
      ),
      waktu: $TabelNotaTable.$converterwaktu.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}waktu'],
        )!,
      ),
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      disetujuiOleh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disetujui_oleh'],
      ),
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      ),
      pelangganId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pelanggan_id'],
      ),
      namaPelanggan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pelanggan'],
      ),
      pesananId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesanan_id'],
      ),
      meja: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meja'],
      ),
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
      namaDiskon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_diskon'],
      ),
      diskonPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_persen'],
      ),
      diskon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon'],
      )!,
      layananPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}layanan_persen'],
      )!,
      layanan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}layanan'],
      )!,
      namaPajak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pajak'],
      ),
      pajakPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pajak_persen'],
      )!,
      pajak: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pajak'],
      )!,
      biayaLain: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}biaya_lain'],
      )!,
      pembulatan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pembulatan'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      )!,
      untung: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}untung'],
      )!,
      mdr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mdr'],
      )!,
    );
  }

  @override
  $TabelNotaTable createAlias(String alias) {
    return $TabelNotaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<JenisNota, String> $converterjenis = const PengubahKode(
    JenisNota.values,
    cadangan: JenisNota.jual,
  );
  static TypeConverter<AlasanRetur, String> $converteralasan =
      const PengubahKode(AlasanRetur.values, cadangan: AlasanRetur.lain);
  static TypeConverter<AlasanRetur?, String?> $converteralasann =
      NullAwareTypeConverter.wrap($converteralasan);
  static TypeConverter<DateTime, int> $converterwaktu = const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class Nota extends DataClass implements Insertable<Nota> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String perangkatId;

  /// Tidak pernah kembar, misalnya TRX-20261225-A1-0004.
  final String nomor;

  /// Nomor pendek di struk. Boleh sama dengan nota dari perangkat lain.
  final int nomorUrut;
  final JenisNota jenis;

  /// Nota yang dibatalkan atau diretur. Pada nota jual hasil tukar barang,
  /// ini nota returnya.
  final String? notaAsalId;
  final AlasanRetur? alasan;
  final String? keteranganAlasan;

  /// Waktu jualan. Bisa lebih awal dari `dibuat_pada` pada nota terlewat.
  final DateTime waktu;
  final String stafId;
  final String? disetujuiOleh;

  /// Kosong berarti shift belum dibuka. Jualan tetap bisa.
  final String? shiftId;
  final String? pelangganId;
  final String? namaPelanggan;
  final String? pesananId;
  final String? meja;
  final String? keterangan;
  final int subtotal;
  final String? namaDiskon;
  final int? diskonPersen;
  final int diskon;
  final int layananPersen;
  final int layanan;
  final String? namaPajak;
  final int pajakPersen;
  final int pajak;
  final int biayaLain;
  final int pembulatan;
  final int total;

  /// Untung nota sebelum dikurangi [mdr]. Baris yang modalnya tidak diketahui
  /// tidak ikut.
  final int untung;
  final int mdr;
  const Nota({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    required this.nomor,
    required this.nomorUrut,
    required this.jenis,
    this.notaAsalId,
    this.alasan,
    this.keteranganAlasan,
    required this.waktu,
    required this.stafId,
    this.disetujuiOleh,
    this.shiftId,
    this.pelangganId,
    this.namaPelanggan,
    this.pesananId,
    this.meja,
    this.keterangan,
    required this.subtotal,
    this.namaDiskon,
    this.diskonPersen,
    required this.diskon,
    required this.layananPersen,
    required this.layanan,
    this.namaPajak,
    required this.pajakPersen,
    required this.pajak,
    required this.biayaLain,
    required this.pembulatan,
    required this.total,
    required this.untung,
    required this.mdr,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['nomor'] = Variable<String>(nomor);
    map['nomor_urut'] = Variable<int>(nomorUrut);
    {
      map['jenis'] = Variable<String>(
        $TabelNotaTable.$converterjenis.toSql(jenis),
      );
    }
    if (!nullToAbsent || notaAsalId != null) {
      map['nota_asal_id'] = Variable<String>(notaAsalId);
    }
    if (!nullToAbsent || alasan != null) {
      map['alasan'] = Variable<String>(
        $TabelNotaTable.$converteralasann.toSql(alasan),
      );
    }
    if (!nullToAbsent || keteranganAlasan != null) {
      map['keterangan_alasan'] = Variable<String>(keteranganAlasan);
    }
    {
      map['waktu'] = Variable<int>(
        $TabelNotaTable.$converterwaktu.toSql(waktu),
      );
    }
    map['staf_id'] = Variable<String>(stafId);
    if (!nullToAbsent || disetujuiOleh != null) {
      map['disetujui_oleh'] = Variable<String>(disetujuiOleh);
    }
    if (!nullToAbsent || shiftId != null) {
      map['shift_id'] = Variable<String>(shiftId);
    }
    if (!nullToAbsent || pelangganId != null) {
      map['pelanggan_id'] = Variable<String>(pelangganId);
    }
    if (!nullToAbsent || namaPelanggan != null) {
      map['nama_pelanggan'] = Variable<String>(namaPelanggan);
    }
    if (!nullToAbsent || pesananId != null) {
      map['pesanan_id'] = Variable<String>(pesananId);
    }
    if (!nullToAbsent || meja != null) {
      map['meja'] = Variable<String>(meja);
    }
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    map['subtotal'] = Variable<int>(subtotal);
    if (!nullToAbsent || namaDiskon != null) {
      map['nama_diskon'] = Variable<String>(namaDiskon);
    }
    if (!nullToAbsent || diskonPersen != null) {
      map['diskon_persen'] = Variable<int>(diskonPersen);
    }
    map['diskon'] = Variable<int>(diskon);
    map['layanan_persen'] = Variable<int>(layananPersen);
    map['layanan'] = Variable<int>(layanan);
    if (!nullToAbsent || namaPajak != null) {
      map['nama_pajak'] = Variable<String>(namaPajak);
    }
    map['pajak_persen'] = Variable<int>(pajakPersen);
    map['pajak'] = Variable<int>(pajak);
    map['biaya_lain'] = Variable<int>(biayaLain);
    map['pembulatan'] = Variable<int>(pembulatan);
    map['total'] = Variable<int>(total);
    map['untung'] = Variable<int>(untung);
    map['mdr'] = Variable<int>(mdr);
    return map;
  }

  TabelNotaCompanion toCompanion(bool nullToAbsent) {
    return TabelNotaCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      nomor: Value(nomor),
      nomorUrut: Value(nomorUrut),
      jenis: Value(jenis),
      notaAsalId: notaAsalId == null && nullToAbsent
          ? const Value.absent()
          : Value(notaAsalId),
      alasan: alasan == null && nullToAbsent
          ? const Value.absent()
          : Value(alasan),
      keteranganAlasan: keteranganAlasan == null && nullToAbsent
          ? const Value.absent()
          : Value(keteranganAlasan),
      waktu: Value(waktu),
      stafId: Value(stafId),
      disetujuiOleh: disetujuiOleh == null && nullToAbsent
          ? const Value.absent()
          : Value(disetujuiOleh),
      shiftId: shiftId == null && nullToAbsent
          ? const Value.absent()
          : Value(shiftId),
      pelangganId: pelangganId == null && nullToAbsent
          ? const Value.absent()
          : Value(pelangganId),
      namaPelanggan: namaPelanggan == null && nullToAbsent
          ? const Value.absent()
          : Value(namaPelanggan),
      pesananId: pesananId == null && nullToAbsent
          ? const Value.absent()
          : Value(pesananId),
      meja: meja == null && nullToAbsent ? const Value.absent() : Value(meja),
      keterangan: keterangan == null && nullToAbsent
          ? const Value.absent()
          : Value(keterangan),
      subtotal: Value(subtotal),
      namaDiskon: namaDiskon == null && nullToAbsent
          ? const Value.absent()
          : Value(namaDiskon),
      diskonPersen: diskonPersen == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonPersen),
      diskon: Value(diskon),
      layananPersen: Value(layananPersen),
      layanan: Value(layanan),
      namaPajak: namaPajak == null && nullToAbsent
          ? const Value.absent()
          : Value(namaPajak),
      pajakPersen: Value(pajakPersen),
      pajak: Value(pajak),
      biayaLain: Value(biayaLain),
      pembulatan: Value(pembulatan),
      total: Value(total),
      untung: Value(untung),
      mdr: Value(mdr),
    );
  }

  factory Nota.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Nota(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      nomor: serializer.fromJson<String>(json['nomor']),
      nomorUrut: serializer.fromJson<int>(json['nomorUrut']),
      jenis: serializer.fromJson<JenisNota>(json['jenis']),
      notaAsalId: serializer.fromJson<String?>(json['notaAsalId']),
      alasan: serializer.fromJson<AlasanRetur?>(json['alasan']),
      keteranganAlasan: serializer.fromJson<String?>(json['keteranganAlasan']),
      waktu: serializer.fromJson<DateTime>(json['waktu']),
      stafId: serializer.fromJson<String>(json['stafId']),
      disetujuiOleh: serializer.fromJson<String?>(json['disetujuiOleh']),
      shiftId: serializer.fromJson<String?>(json['shiftId']),
      pelangganId: serializer.fromJson<String?>(json['pelangganId']),
      namaPelanggan: serializer.fromJson<String?>(json['namaPelanggan']),
      pesananId: serializer.fromJson<String?>(json['pesananId']),
      meja: serializer.fromJson<String?>(json['meja']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
      subtotal: serializer.fromJson<int>(json['subtotal']),
      namaDiskon: serializer.fromJson<String?>(json['namaDiskon']),
      diskonPersen: serializer.fromJson<int?>(json['diskonPersen']),
      diskon: serializer.fromJson<int>(json['diskon']),
      layananPersen: serializer.fromJson<int>(json['layananPersen']),
      layanan: serializer.fromJson<int>(json['layanan']),
      namaPajak: serializer.fromJson<String?>(json['namaPajak']),
      pajakPersen: serializer.fromJson<int>(json['pajakPersen']),
      pajak: serializer.fromJson<int>(json['pajak']),
      biayaLain: serializer.fromJson<int>(json['biayaLain']),
      pembulatan: serializer.fromJson<int>(json['pembulatan']),
      total: serializer.fromJson<int>(json['total']),
      untung: serializer.fromJson<int>(json['untung']),
      mdr: serializer.fromJson<int>(json['mdr']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'nomor': serializer.toJson<String>(nomor),
      'nomorUrut': serializer.toJson<int>(nomorUrut),
      'jenis': serializer.toJson<JenisNota>(jenis),
      'notaAsalId': serializer.toJson<String?>(notaAsalId),
      'alasan': serializer.toJson<AlasanRetur?>(alasan),
      'keteranganAlasan': serializer.toJson<String?>(keteranganAlasan),
      'waktu': serializer.toJson<DateTime>(waktu),
      'stafId': serializer.toJson<String>(stafId),
      'disetujuiOleh': serializer.toJson<String?>(disetujuiOleh),
      'shiftId': serializer.toJson<String?>(shiftId),
      'pelangganId': serializer.toJson<String?>(pelangganId),
      'namaPelanggan': serializer.toJson<String?>(namaPelanggan),
      'pesananId': serializer.toJson<String?>(pesananId),
      'meja': serializer.toJson<String?>(meja),
      'keterangan': serializer.toJson<String?>(keterangan),
      'subtotal': serializer.toJson<int>(subtotal),
      'namaDiskon': serializer.toJson<String?>(namaDiskon),
      'diskonPersen': serializer.toJson<int?>(diskonPersen),
      'diskon': serializer.toJson<int>(diskon),
      'layananPersen': serializer.toJson<int>(layananPersen),
      'layanan': serializer.toJson<int>(layanan),
      'namaPajak': serializer.toJson<String?>(namaPajak),
      'pajakPersen': serializer.toJson<int>(pajakPersen),
      'pajak': serializer.toJson<int>(pajak),
      'biayaLain': serializer.toJson<int>(biayaLain),
      'pembulatan': serializer.toJson<int>(pembulatan),
      'total': serializer.toJson<int>(total),
      'untung': serializer.toJson<int>(untung),
      'mdr': serializer.toJson<int>(mdr),
    };
  }

  Nota copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    String? nomor,
    int? nomorUrut,
    JenisNota? jenis,
    Value<String?> notaAsalId = const Value.absent(),
    Value<AlasanRetur?> alasan = const Value.absent(),
    Value<String?> keteranganAlasan = const Value.absent(),
    DateTime? waktu,
    String? stafId,
    Value<String?> disetujuiOleh = const Value.absent(),
    Value<String?> shiftId = const Value.absent(),
    Value<String?> pelangganId = const Value.absent(),
    Value<String?> namaPelanggan = const Value.absent(),
    Value<String?> pesananId = const Value.absent(),
    Value<String?> meja = const Value.absent(),
    Value<String?> keterangan = const Value.absent(),
    int? subtotal,
    Value<String?> namaDiskon = const Value.absent(),
    Value<int?> diskonPersen = const Value.absent(),
    int? diskon,
    int? layananPersen,
    int? layanan,
    Value<String?> namaPajak = const Value.absent(),
    int? pajakPersen,
    int? pajak,
    int? biayaLain,
    int? pembulatan,
    int? total,
    int? untung,
    int? mdr,
  }) => Nota(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    nomor: nomor ?? this.nomor,
    nomorUrut: nomorUrut ?? this.nomorUrut,
    jenis: jenis ?? this.jenis,
    notaAsalId: notaAsalId.present ? notaAsalId.value : this.notaAsalId,
    alasan: alasan.present ? alasan.value : this.alasan,
    keteranganAlasan: keteranganAlasan.present
        ? keteranganAlasan.value
        : this.keteranganAlasan,
    waktu: waktu ?? this.waktu,
    stafId: stafId ?? this.stafId,
    disetujuiOleh: disetujuiOleh.present
        ? disetujuiOleh.value
        : this.disetujuiOleh,
    shiftId: shiftId.present ? shiftId.value : this.shiftId,
    pelangganId: pelangganId.present ? pelangganId.value : this.pelangganId,
    namaPelanggan: namaPelanggan.present
        ? namaPelanggan.value
        : this.namaPelanggan,
    pesananId: pesananId.present ? pesananId.value : this.pesananId,
    meja: meja.present ? meja.value : this.meja,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
    subtotal: subtotal ?? this.subtotal,
    namaDiskon: namaDiskon.present ? namaDiskon.value : this.namaDiskon,
    diskonPersen: diskonPersen.present ? diskonPersen.value : this.diskonPersen,
    diskon: diskon ?? this.diskon,
    layananPersen: layananPersen ?? this.layananPersen,
    layanan: layanan ?? this.layanan,
    namaPajak: namaPajak.present ? namaPajak.value : this.namaPajak,
    pajakPersen: pajakPersen ?? this.pajakPersen,
    pajak: pajak ?? this.pajak,
    biayaLain: biayaLain ?? this.biayaLain,
    pembulatan: pembulatan ?? this.pembulatan,
    total: total ?? this.total,
    untung: untung ?? this.untung,
    mdr: mdr ?? this.mdr,
  );
  Nota copyWithCompanion(TabelNotaCompanion data) {
    return Nota(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      nomor: data.nomor.present ? data.nomor.value : this.nomor,
      nomorUrut: data.nomorUrut.present ? data.nomorUrut.value : this.nomorUrut,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      notaAsalId: data.notaAsalId.present
          ? data.notaAsalId.value
          : this.notaAsalId,
      alasan: data.alasan.present ? data.alasan.value : this.alasan,
      keteranganAlasan: data.keteranganAlasan.present
          ? data.keteranganAlasan.value
          : this.keteranganAlasan,
      waktu: data.waktu.present ? data.waktu.value : this.waktu,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      disetujuiOleh: data.disetujuiOleh.present
          ? data.disetujuiOleh.value
          : this.disetujuiOleh,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      pelangganId: data.pelangganId.present
          ? data.pelangganId.value
          : this.pelangganId,
      namaPelanggan: data.namaPelanggan.present
          ? data.namaPelanggan.value
          : this.namaPelanggan,
      pesananId: data.pesananId.present ? data.pesananId.value : this.pesananId,
      meja: data.meja.present ? data.meja.value : this.meja,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      namaDiskon: data.namaDiskon.present
          ? data.namaDiskon.value
          : this.namaDiskon,
      diskonPersen: data.diskonPersen.present
          ? data.diskonPersen.value
          : this.diskonPersen,
      diskon: data.diskon.present ? data.diskon.value : this.diskon,
      layananPersen: data.layananPersen.present
          ? data.layananPersen.value
          : this.layananPersen,
      layanan: data.layanan.present ? data.layanan.value : this.layanan,
      namaPajak: data.namaPajak.present ? data.namaPajak.value : this.namaPajak,
      pajakPersen: data.pajakPersen.present
          ? data.pajakPersen.value
          : this.pajakPersen,
      pajak: data.pajak.present ? data.pajak.value : this.pajak,
      biayaLain: data.biayaLain.present ? data.biayaLain.value : this.biayaLain,
      pembulatan: data.pembulatan.present
          ? data.pembulatan.value
          : this.pembulatan,
      total: data.total.present ? data.total.value : this.total,
      untung: data.untung.present ? data.untung.value : this.untung,
      mdr: data.mdr.present ? data.mdr.value : this.mdr,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Nota(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('nomor: $nomor, ')
          ..write('nomorUrut: $nomorUrut, ')
          ..write('jenis: $jenis, ')
          ..write('notaAsalId: $notaAsalId, ')
          ..write('alasan: $alasan, ')
          ..write('keteranganAlasan: $keteranganAlasan, ')
          ..write('waktu: $waktu, ')
          ..write('stafId: $stafId, ')
          ..write('disetujuiOleh: $disetujuiOleh, ')
          ..write('shiftId: $shiftId, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('namaPelanggan: $namaPelanggan, ')
          ..write('pesananId: $pesananId, ')
          ..write('meja: $meja, ')
          ..write('keterangan: $keterangan, ')
          ..write('subtotal: $subtotal, ')
          ..write('namaDiskon: $namaDiskon, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskon: $diskon, ')
          ..write('layananPersen: $layananPersen, ')
          ..write('layanan: $layanan, ')
          ..write('namaPajak: $namaPajak, ')
          ..write('pajakPersen: $pajakPersen, ')
          ..write('pajak: $pajak, ')
          ..write('biayaLain: $biayaLain, ')
          ..write('pembulatan: $pembulatan, ')
          ..write('total: $total, ')
          ..write('untung: $untung, ')
          ..write('mdr: $mdr')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    nomor,
    nomorUrut,
    jenis,
    notaAsalId,
    alasan,
    keteranganAlasan,
    waktu,
    stafId,
    disetujuiOleh,
    shiftId,
    pelangganId,
    namaPelanggan,
    pesananId,
    meja,
    keterangan,
    subtotal,
    namaDiskon,
    diskonPersen,
    diskon,
    layananPersen,
    layanan,
    namaPajak,
    pajakPersen,
    pajak,
    biayaLain,
    pembulatan,
    total,
    untung,
    mdr,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Nota &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.nomor == this.nomor &&
          other.nomorUrut == this.nomorUrut &&
          other.jenis == this.jenis &&
          other.notaAsalId == this.notaAsalId &&
          other.alasan == this.alasan &&
          other.keteranganAlasan == this.keteranganAlasan &&
          other.waktu == this.waktu &&
          other.stafId == this.stafId &&
          other.disetujuiOleh == this.disetujuiOleh &&
          other.shiftId == this.shiftId &&
          other.pelangganId == this.pelangganId &&
          other.namaPelanggan == this.namaPelanggan &&
          other.pesananId == this.pesananId &&
          other.meja == this.meja &&
          other.keterangan == this.keterangan &&
          other.subtotal == this.subtotal &&
          other.namaDiskon == this.namaDiskon &&
          other.diskonPersen == this.diskonPersen &&
          other.diskon == this.diskon &&
          other.layananPersen == this.layananPersen &&
          other.layanan == this.layanan &&
          other.namaPajak == this.namaPajak &&
          other.pajakPersen == this.pajakPersen &&
          other.pajak == this.pajak &&
          other.biayaLain == this.biayaLain &&
          other.pembulatan == this.pembulatan &&
          other.total == this.total &&
          other.untung == this.untung &&
          other.mdr == this.mdr);
}

class TabelNotaCompanion extends UpdateCompanion<Nota> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String> nomor;
  final Value<int> nomorUrut;
  final Value<JenisNota> jenis;
  final Value<String?> notaAsalId;
  final Value<AlasanRetur?> alasan;
  final Value<String?> keteranganAlasan;
  final Value<DateTime> waktu;
  final Value<String> stafId;
  final Value<String?> disetujuiOleh;
  final Value<String?> shiftId;
  final Value<String?> pelangganId;
  final Value<String?> namaPelanggan;
  final Value<String?> pesananId;
  final Value<String?> meja;
  final Value<String?> keterangan;
  final Value<int> subtotal;
  final Value<String?> namaDiskon;
  final Value<int?> diskonPersen;
  final Value<int> diskon;
  final Value<int> layananPersen;
  final Value<int> layanan;
  final Value<String?> namaPajak;
  final Value<int> pajakPersen;
  final Value<int> pajak;
  final Value<int> biayaLain;
  final Value<int> pembulatan;
  final Value<int> total;
  final Value<int> untung;
  final Value<int> mdr;
  final Value<int> rowid;
  const TabelNotaCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.nomor = const Value.absent(),
    this.nomorUrut = const Value.absent(),
    this.jenis = const Value.absent(),
    this.notaAsalId = const Value.absent(),
    this.alasan = const Value.absent(),
    this.keteranganAlasan = const Value.absent(),
    this.waktu = const Value.absent(),
    this.stafId = const Value.absent(),
    this.disetujuiOleh = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.namaPelanggan = const Value.absent(),
    this.pesananId = const Value.absent(),
    this.meja = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.namaDiskon = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskon = const Value.absent(),
    this.layananPersen = const Value.absent(),
    this.layanan = const Value.absent(),
    this.namaPajak = const Value.absent(),
    this.pajakPersen = const Value.absent(),
    this.pajak = const Value.absent(),
    this.biayaLain = const Value.absent(),
    this.pembulatan = const Value.absent(),
    this.total = const Value.absent(),
    this.untung = const Value.absent(),
    this.mdr = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelNotaCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    required String nomor,
    required int nomorUrut,
    required JenisNota jenis,
    this.notaAsalId = const Value.absent(),
    this.alasan = const Value.absent(),
    this.keteranganAlasan = const Value.absent(),
    required DateTime waktu,
    required String stafId,
    this.disetujuiOleh = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.namaPelanggan = const Value.absent(),
    this.pesananId = const Value.absent(),
    this.meja = const Value.absent(),
    this.keterangan = const Value.absent(),
    required int subtotal,
    this.namaDiskon = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskon = const Value.absent(),
    this.layananPersen = const Value.absent(),
    this.layanan = const Value.absent(),
    this.namaPajak = const Value.absent(),
    this.pajakPersen = const Value.absent(),
    this.pajak = const Value.absent(),
    this.biayaLain = const Value.absent(),
    this.pembulatan = const Value.absent(),
    required int total,
    required int untung,
    this.mdr = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       nomor = Value(nomor),
       nomorUrut = Value(nomorUrut),
       jenis = Value(jenis),
       waktu = Value(waktu),
       stafId = Value(stafId),
       subtotal = Value(subtotal),
       total = Value(total),
       untung = Value(untung);
  static Insertable<Nota> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? nomor,
    Expression<int>? nomorUrut,
    Expression<String>? jenis,
    Expression<String>? notaAsalId,
    Expression<String>? alasan,
    Expression<String>? keteranganAlasan,
    Expression<int>? waktu,
    Expression<String>? stafId,
    Expression<String>? disetujuiOleh,
    Expression<String>? shiftId,
    Expression<String>? pelangganId,
    Expression<String>? namaPelanggan,
    Expression<String>? pesananId,
    Expression<String>? meja,
    Expression<String>? keterangan,
    Expression<int>? subtotal,
    Expression<String>? namaDiskon,
    Expression<int>? diskonPersen,
    Expression<int>? diskon,
    Expression<int>? layananPersen,
    Expression<int>? layanan,
    Expression<String>? namaPajak,
    Expression<int>? pajakPersen,
    Expression<int>? pajak,
    Expression<int>? biayaLain,
    Expression<int>? pembulatan,
    Expression<int>? total,
    Expression<int>? untung,
    Expression<int>? mdr,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (nomor != null) 'nomor': nomor,
      if (nomorUrut != null) 'nomor_urut': nomorUrut,
      if (jenis != null) 'jenis': jenis,
      if (notaAsalId != null) 'nota_asal_id': notaAsalId,
      if (alasan != null) 'alasan': alasan,
      if (keteranganAlasan != null) 'keterangan_alasan': keteranganAlasan,
      if (waktu != null) 'waktu': waktu,
      if (stafId != null) 'staf_id': stafId,
      if (disetujuiOleh != null) 'disetujui_oleh': disetujuiOleh,
      if (shiftId != null) 'shift_id': shiftId,
      if (pelangganId != null) 'pelanggan_id': pelangganId,
      if (namaPelanggan != null) 'nama_pelanggan': namaPelanggan,
      if (pesananId != null) 'pesanan_id': pesananId,
      if (meja != null) 'meja': meja,
      if (keterangan != null) 'keterangan': keterangan,
      if (subtotal != null) 'subtotal': subtotal,
      if (namaDiskon != null) 'nama_diskon': namaDiskon,
      if (diskonPersen != null) 'diskon_persen': diskonPersen,
      if (diskon != null) 'diskon': diskon,
      if (layananPersen != null) 'layanan_persen': layananPersen,
      if (layanan != null) 'layanan': layanan,
      if (namaPajak != null) 'nama_pajak': namaPajak,
      if (pajakPersen != null) 'pajak_persen': pajakPersen,
      if (pajak != null) 'pajak': pajak,
      if (biayaLain != null) 'biaya_lain': biayaLain,
      if (pembulatan != null) 'pembulatan': pembulatan,
      if (total != null) 'total': total,
      if (untung != null) 'untung': untung,
      if (mdr != null) 'mdr': mdr,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelNotaCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String>? nomor,
    Value<int>? nomorUrut,
    Value<JenisNota>? jenis,
    Value<String?>? notaAsalId,
    Value<AlasanRetur?>? alasan,
    Value<String?>? keteranganAlasan,
    Value<DateTime>? waktu,
    Value<String>? stafId,
    Value<String?>? disetujuiOleh,
    Value<String?>? shiftId,
    Value<String?>? pelangganId,
    Value<String?>? namaPelanggan,
    Value<String?>? pesananId,
    Value<String?>? meja,
    Value<String?>? keterangan,
    Value<int>? subtotal,
    Value<String?>? namaDiskon,
    Value<int?>? diskonPersen,
    Value<int>? diskon,
    Value<int>? layananPersen,
    Value<int>? layanan,
    Value<String?>? namaPajak,
    Value<int>? pajakPersen,
    Value<int>? pajak,
    Value<int>? biayaLain,
    Value<int>? pembulatan,
    Value<int>? total,
    Value<int>? untung,
    Value<int>? mdr,
    Value<int>? rowid,
  }) {
    return TabelNotaCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      nomor: nomor ?? this.nomor,
      nomorUrut: nomorUrut ?? this.nomorUrut,
      jenis: jenis ?? this.jenis,
      notaAsalId: notaAsalId ?? this.notaAsalId,
      alasan: alasan ?? this.alasan,
      keteranganAlasan: keteranganAlasan ?? this.keteranganAlasan,
      waktu: waktu ?? this.waktu,
      stafId: stafId ?? this.stafId,
      disetujuiOleh: disetujuiOleh ?? this.disetujuiOleh,
      shiftId: shiftId ?? this.shiftId,
      pelangganId: pelangganId ?? this.pelangganId,
      namaPelanggan: namaPelanggan ?? this.namaPelanggan,
      pesananId: pesananId ?? this.pesananId,
      meja: meja ?? this.meja,
      keterangan: keterangan ?? this.keterangan,
      subtotal: subtotal ?? this.subtotal,
      namaDiskon: namaDiskon ?? this.namaDiskon,
      diskonPersen: diskonPersen ?? this.diskonPersen,
      diskon: diskon ?? this.diskon,
      layananPersen: layananPersen ?? this.layananPersen,
      layanan: layanan ?? this.layanan,
      namaPajak: namaPajak ?? this.namaPajak,
      pajakPersen: pajakPersen ?? this.pajakPersen,
      pajak: pajak ?? this.pajak,
      biayaLain: biayaLain ?? this.biayaLain,
      pembulatan: pembulatan ?? this.pembulatan,
      total: total ?? this.total,
      untung: untung ?? this.untung,
      mdr: mdr ?? this.mdr,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (nomor.present) {
      map['nomor'] = Variable<String>(nomor.value);
    }
    if (nomorUrut.present) {
      map['nomor_urut'] = Variable<int>(nomorUrut.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelNotaTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (notaAsalId.present) {
      map['nota_asal_id'] = Variable<String>(notaAsalId.value);
    }
    if (alasan.present) {
      map['alasan'] = Variable<String>(
        $TabelNotaTable.$converteralasann.toSql(alasan.value),
      );
    }
    if (keteranganAlasan.present) {
      map['keterangan_alasan'] = Variable<String>(keteranganAlasan.value);
    }
    if (waktu.present) {
      map['waktu'] = Variable<int>(
        $TabelNotaTable.$converterwaktu.toSql(waktu.value),
      );
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (disetujuiOleh.present) {
      map['disetujui_oleh'] = Variable<String>(disetujuiOleh.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (pelangganId.present) {
      map['pelanggan_id'] = Variable<String>(pelangganId.value);
    }
    if (namaPelanggan.present) {
      map['nama_pelanggan'] = Variable<String>(namaPelanggan.value);
    }
    if (pesananId.present) {
      map['pesanan_id'] = Variable<String>(pesananId.value);
    }
    if (meja.present) {
      map['meja'] = Variable<String>(meja.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    if (namaDiskon.present) {
      map['nama_diskon'] = Variable<String>(namaDiskon.value);
    }
    if (diskonPersen.present) {
      map['diskon_persen'] = Variable<int>(diskonPersen.value);
    }
    if (diskon.present) {
      map['diskon'] = Variable<int>(diskon.value);
    }
    if (layananPersen.present) {
      map['layanan_persen'] = Variable<int>(layananPersen.value);
    }
    if (layanan.present) {
      map['layanan'] = Variable<int>(layanan.value);
    }
    if (namaPajak.present) {
      map['nama_pajak'] = Variable<String>(namaPajak.value);
    }
    if (pajakPersen.present) {
      map['pajak_persen'] = Variable<int>(pajakPersen.value);
    }
    if (pajak.present) {
      map['pajak'] = Variable<int>(pajak.value);
    }
    if (biayaLain.present) {
      map['biaya_lain'] = Variable<int>(biayaLain.value);
    }
    if (pembulatan.present) {
      map['pembulatan'] = Variable<int>(pembulatan.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (untung.present) {
      map['untung'] = Variable<int>(untung.value);
    }
    if (mdr.present) {
      map['mdr'] = Variable<int>(mdr.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelNotaCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('nomor: $nomor, ')
          ..write('nomorUrut: $nomorUrut, ')
          ..write('jenis: $jenis, ')
          ..write('notaAsalId: $notaAsalId, ')
          ..write('alasan: $alasan, ')
          ..write('keteranganAlasan: $keteranganAlasan, ')
          ..write('waktu: $waktu, ')
          ..write('stafId: $stafId, ')
          ..write('disetujuiOleh: $disetujuiOleh, ')
          ..write('shiftId: $shiftId, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('namaPelanggan: $namaPelanggan, ')
          ..write('pesananId: $pesananId, ')
          ..write('meja: $meja, ')
          ..write('keterangan: $keterangan, ')
          ..write('subtotal: $subtotal, ')
          ..write('namaDiskon: $namaDiskon, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskon: $diskon, ')
          ..write('layananPersen: $layananPersen, ')
          ..write('layanan: $layanan, ')
          ..write('namaPajak: $namaPajak, ')
          ..write('pajakPersen: $pajakPersen, ')
          ..write('pajak: $pajak, ')
          ..write('biayaLain: $biayaLain, ')
          ..write('pembulatan: $pembulatan, ')
          ..write('total: $total, ')
          ..write('untung: $untung, ')
          ..write('mdr: $mdr, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelNotaBarisTable extends TabelNotaBaris
    with TableInfo<$TabelNotaBarisTable, NotaBaris> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelNotaBarisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelNotaBarisTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _notaIdMeta = const VerificationMeta('notaId');
  @override
  late final GeneratedColumn<String> notaId = GeneratedColumn<String>(
    'nota_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id) DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barisAsalIdMeta = const VerificationMeta(
    'barisAsalId',
  );
  @override
  late final GeneratedColumn<String> barisAsalId = GeneratedColumn<String>(
    'baris_asal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota_baris (id)',
    ),
  );
  static const VerificationMeta _barangIdMeta = const VerificationMeta(
    'barangId',
  );
  @override
  late final GeneratedColumn<String> barangId = GeneratedColumn<String>(
    'barang_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES barang (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kodeMeta = const VerificationMeta('kode');
  @override
  late final GeneratedColumn<String> kode = GeneratedColumn<String>(
    'kode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isiMeta = const VerificationMeta('isi');
  @override
  late final GeneratedColumn<int> isi = GeneratedColumn<int>(
    'isi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _stokDihitungMeta = const VerificationMeta(
    'stokDihitung',
  );
  @override
  late final GeneratedColumn<bool> stokDihitung = GeneratedColumn<bool>(
    'stok_dihitung',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("stok_dihitung" IN (0, 1))',
    ),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaMeta = const VerificationMeta('harga');
  @override
  late final GeneratedColumn<int> harga = GeneratedColumn<int>(
    'harga',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaAsalMeta = const VerificationMeta(
    'hargaAsal',
  );
  @override
  late final GeneratedColumn<int> hargaAsal = GeneratedColumn<int>(
    'harga_asal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonPersenMeta = const VerificationMeta(
    'diskonPersen',
  );
  @override
  late final GeneratedColumn<int> diskonPersen = GeneratedColumn<int>(
    'diskon_persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonMeta = const VerificationMeta('diskon');
  @override
  late final GeneratedColumn<int> diskon = GeneratedColumn<int>(
    'diskon',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _subtotalMeta = const VerificationMeta(
    'subtotal',
  );
  @override
  late final GeneratedColumn<int> subtotal = GeneratedColumn<int>(
    'subtotal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modalMeta = const VerificationMeta('modal');
  @override
  late final GeneratedColumn<int> modal = GeneratedColumn<int>(
    'modal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaId,
    urutan,
    barisAsalId,
    barangId,
    nama,
    kode,
    satuan,
    isi,
    stokDihitung,
    jumlah,
    harga,
    hargaAsal,
    diskonPersen,
    diskon,
    subtotal,
    modal,
    catatan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nota_baris';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotaBaris> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nota_id')) {
      context.handle(
        _notaIdMeta,
        notaId.isAcceptableOrUnknown(data['nota_id']!, _notaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_notaIdMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('baris_asal_id')) {
      context.handle(
        _barisAsalIdMeta,
        barisAsalId.isAcceptableOrUnknown(
          data['baris_asal_id']!,
          _barisAsalIdMeta,
        ),
      );
    }
    if (data.containsKey('barang_id')) {
      context.handle(
        _barangIdMeta,
        barangId.isAcceptableOrUnknown(data['barang_id']!, _barangIdMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('kode')) {
      context.handle(
        _kodeMeta,
        kode.isAcceptableOrUnknown(data['kode']!, _kodeMeta),
      );
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    }
    if (data.containsKey('isi')) {
      context.handle(
        _isiMeta,
        isi.isAcceptableOrUnknown(data['isi']!, _isiMeta),
      );
    }
    if (data.containsKey('stok_dihitung')) {
      context.handle(
        _stokDihitungMeta,
        stokDihitung.isAcceptableOrUnknown(
          data['stok_dihitung']!,
          _stokDihitungMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_stokDihitungMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('harga')) {
      context.handle(
        _hargaMeta,
        harga.isAcceptableOrUnknown(data['harga']!, _hargaMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaMeta);
    }
    if (data.containsKey('harga_asal')) {
      context.handle(
        _hargaAsalMeta,
        hargaAsal.isAcceptableOrUnknown(data['harga_asal']!, _hargaAsalMeta),
      );
    }
    if (data.containsKey('diskon_persen')) {
      context.handle(
        _diskonPersenMeta,
        diskonPersen.isAcceptableOrUnknown(
          data['diskon_persen']!,
          _diskonPersenMeta,
        ),
      );
    }
    if (data.containsKey('diskon')) {
      context.handle(
        _diskonMeta,
        diskon.isAcceptableOrUnknown(data['diskon']!, _diskonMeta),
      );
    }
    if (data.containsKey('subtotal')) {
      context.handle(
        _subtotalMeta,
        subtotal.isAcceptableOrUnknown(data['subtotal']!, _subtotalMeta),
      );
    } else if (isInserting) {
      context.missing(_subtotalMeta);
    }
    if (data.containsKey('modal')) {
      context.handle(
        _modalMeta,
        modal.isAcceptableOrUnknown(data['modal']!, _modalMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {notaId, urutan},
  ];
  @override
  NotaBaris map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotaBaris(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelNotaBarisTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      notaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_id'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      barisAsalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baris_asal_id'],
      ),
      barangId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barang_id'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      kode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kode'],
      ),
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      ),
      isi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}isi'],
      )!,
      stokDihitung: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}stok_dihitung'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      harga: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga'],
      )!,
      hargaAsal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_asal'],
      ),
      diskonPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_persen'],
      ),
      diskon: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon'],
      )!,
      subtotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subtotal'],
      )!,
      modal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modal'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
    );
  }

  @override
  $TabelNotaBarisTable createAlias(String alias) {
    return $TabelNotaBarisTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class NotaBaris extends DataClass implements Insertable<NotaBaris> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String notaId;
  final int urutan;

  /// Baris yang dikembalikan, pada nota batal dan retur.
  final String? barisAsalId;

  /// Kosong untuk "Ketik harga saja".
  final String? barangId;
  final String nama;
  final String? kode;
  final String? satuan;

  /// Isi satuan itu dalam satuan terkecil.
  final int isi;
  final bool stokDihitung;

  /// Per seribu, dalam [satuan].
  final int jumlah;

  /// Rupiah per [satuan].
  final int harga;

  /// Harga sebelum diganti kasir. Kosong berarti bukan harga sementara.
  final int? hargaAsal;

  /// Diskon baris. [diskon] adalah rupiah per [satuan].
  final int? diskonPersen;
  final int diskon;
  final int subtotal;

  /// Modal seluruh baris, rupiah. Kosong berarti tidak diketahui, jadi
  /// untungnya tidak dihitung.
  final int? modal;
  final String? catatan;
  const NotaBaris({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.notaId,
    required this.urutan,
    this.barisAsalId,
    this.barangId,
    required this.nama,
    this.kode,
    this.satuan,
    required this.isi,
    required this.stokDihitung,
    required this.jumlah,
    required this.harga,
    this.hargaAsal,
    this.diskonPersen,
    required this.diskon,
    required this.subtotal,
    this.modal,
    this.catatan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaBarisTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nota_id'] = Variable<String>(notaId);
    map['urutan'] = Variable<int>(urutan);
    if (!nullToAbsent || barisAsalId != null) {
      map['baris_asal_id'] = Variable<String>(barisAsalId);
    }
    if (!nullToAbsent || barangId != null) {
      map['barang_id'] = Variable<String>(barangId);
    }
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || kode != null) {
      map['kode'] = Variable<String>(kode);
    }
    if (!nullToAbsent || satuan != null) {
      map['satuan'] = Variable<String>(satuan);
    }
    map['isi'] = Variable<int>(isi);
    map['stok_dihitung'] = Variable<bool>(stokDihitung);
    map['jumlah'] = Variable<int>(jumlah);
    map['harga'] = Variable<int>(harga);
    if (!nullToAbsent || hargaAsal != null) {
      map['harga_asal'] = Variable<int>(hargaAsal);
    }
    if (!nullToAbsent || diskonPersen != null) {
      map['diskon_persen'] = Variable<int>(diskonPersen);
    }
    map['diskon'] = Variable<int>(diskon);
    map['subtotal'] = Variable<int>(subtotal);
    if (!nullToAbsent || modal != null) {
      map['modal'] = Variable<int>(modal);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    return map;
  }

  TabelNotaBarisCompanion toCompanion(bool nullToAbsent) {
    return TabelNotaBarisCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      notaId: Value(notaId),
      urutan: Value(urutan),
      barisAsalId: barisAsalId == null && nullToAbsent
          ? const Value.absent()
          : Value(barisAsalId),
      barangId: barangId == null && nullToAbsent
          ? const Value.absent()
          : Value(barangId),
      nama: Value(nama),
      kode: kode == null && nullToAbsent ? const Value.absent() : Value(kode),
      satuan: satuan == null && nullToAbsent
          ? const Value.absent()
          : Value(satuan),
      isi: Value(isi),
      stokDihitung: Value(stokDihitung),
      jumlah: Value(jumlah),
      harga: Value(harga),
      hargaAsal: hargaAsal == null && nullToAbsent
          ? const Value.absent()
          : Value(hargaAsal),
      diskonPersen: diskonPersen == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonPersen),
      diskon: Value(diskon),
      subtotal: Value(subtotal),
      modal: modal == null && nullToAbsent
          ? const Value.absent()
          : Value(modal),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
    );
  }

  factory NotaBaris.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotaBaris(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      notaId: serializer.fromJson<String>(json['notaId']),
      urutan: serializer.fromJson<int>(json['urutan']),
      barisAsalId: serializer.fromJson<String?>(json['barisAsalId']),
      barangId: serializer.fromJson<String?>(json['barangId']),
      nama: serializer.fromJson<String>(json['nama']),
      kode: serializer.fromJson<String?>(json['kode']),
      satuan: serializer.fromJson<String?>(json['satuan']),
      isi: serializer.fromJson<int>(json['isi']),
      stokDihitung: serializer.fromJson<bool>(json['stokDihitung']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      harga: serializer.fromJson<int>(json['harga']),
      hargaAsal: serializer.fromJson<int?>(json['hargaAsal']),
      diskonPersen: serializer.fromJson<int?>(json['diskonPersen']),
      diskon: serializer.fromJson<int>(json['diskon']),
      subtotal: serializer.fromJson<int>(json['subtotal']),
      modal: serializer.fromJson<int?>(json['modal']),
      catatan: serializer.fromJson<String?>(json['catatan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'notaId': serializer.toJson<String>(notaId),
      'urutan': serializer.toJson<int>(urutan),
      'barisAsalId': serializer.toJson<String?>(barisAsalId),
      'barangId': serializer.toJson<String?>(barangId),
      'nama': serializer.toJson<String>(nama),
      'kode': serializer.toJson<String?>(kode),
      'satuan': serializer.toJson<String?>(satuan),
      'isi': serializer.toJson<int>(isi),
      'stokDihitung': serializer.toJson<bool>(stokDihitung),
      'jumlah': serializer.toJson<int>(jumlah),
      'harga': serializer.toJson<int>(harga),
      'hargaAsal': serializer.toJson<int?>(hargaAsal),
      'diskonPersen': serializer.toJson<int?>(diskonPersen),
      'diskon': serializer.toJson<int>(diskon),
      'subtotal': serializer.toJson<int>(subtotal),
      'modal': serializer.toJson<int?>(modal),
      'catatan': serializer.toJson<String?>(catatan),
    };
  }

  NotaBaris copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? notaId,
    int? urutan,
    Value<String?> barisAsalId = const Value.absent(),
    Value<String?> barangId = const Value.absent(),
    String? nama,
    Value<String?> kode = const Value.absent(),
    Value<String?> satuan = const Value.absent(),
    int? isi,
    bool? stokDihitung,
    int? jumlah,
    int? harga,
    Value<int?> hargaAsal = const Value.absent(),
    Value<int?> diskonPersen = const Value.absent(),
    int? diskon,
    int? subtotal,
    Value<int?> modal = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
  }) => NotaBaris(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    notaId: notaId ?? this.notaId,
    urutan: urutan ?? this.urutan,
    barisAsalId: barisAsalId.present ? barisAsalId.value : this.barisAsalId,
    barangId: barangId.present ? barangId.value : this.barangId,
    nama: nama ?? this.nama,
    kode: kode.present ? kode.value : this.kode,
    satuan: satuan.present ? satuan.value : this.satuan,
    isi: isi ?? this.isi,
    stokDihitung: stokDihitung ?? this.stokDihitung,
    jumlah: jumlah ?? this.jumlah,
    harga: harga ?? this.harga,
    hargaAsal: hargaAsal.present ? hargaAsal.value : this.hargaAsal,
    diskonPersen: diskonPersen.present ? diskonPersen.value : this.diskonPersen,
    diskon: diskon ?? this.diskon,
    subtotal: subtotal ?? this.subtotal,
    modal: modal.present ? modal.value : this.modal,
    catatan: catatan.present ? catatan.value : this.catatan,
  );
  NotaBaris copyWithCompanion(TabelNotaBarisCompanion data) {
    return NotaBaris(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      notaId: data.notaId.present ? data.notaId.value : this.notaId,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      barisAsalId: data.barisAsalId.present
          ? data.barisAsalId.value
          : this.barisAsalId,
      barangId: data.barangId.present ? data.barangId.value : this.barangId,
      nama: data.nama.present ? data.nama.value : this.nama,
      kode: data.kode.present ? data.kode.value : this.kode,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      isi: data.isi.present ? data.isi.value : this.isi,
      stokDihitung: data.stokDihitung.present
          ? data.stokDihitung.value
          : this.stokDihitung,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      harga: data.harga.present ? data.harga.value : this.harga,
      hargaAsal: data.hargaAsal.present ? data.hargaAsal.value : this.hargaAsal,
      diskonPersen: data.diskonPersen.present
          ? data.diskonPersen.value
          : this.diskonPersen,
      diskon: data.diskon.present ? data.diskon.value : this.diskon,
      subtotal: data.subtotal.present ? data.subtotal.value : this.subtotal,
      modal: data.modal.present ? data.modal.value : this.modal,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotaBaris(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaId: $notaId, ')
          ..write('urutan: $urutan, ')
          ..write('barisAsalId: $barisAsalId, ')
          ..write('barangId: $barangId, ')
          ..write('nama: $nama, ')
          ..write('kode: $kode, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('stokDihitung: $stokDihitung, ')
          ..write('jumlah: $jumlah, ')
          ..write('harga: $harga, ')
          ..write('hargaAsal: $hargaAsal, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskon: $diskon, ')
          ..write('subtotal: $subtotal, ')
          ..write('modal: $modal, ')
          ..write('catatan: $catatan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaId,
    urutan,
    barisAsalId,
    barangId,
    nama,
    kode,
    satuan,
    isi,
    stokDihitung,
    jumlah,
    harga,
    hargaAsal,
    diskonPersen,
    diskon,
    subtotal,
    modal,
    catatan,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotaBaris &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.notaId == this.notaId &&
          other.urutan == this.urutan &&
          other.barisAsalId == this.barisAsalId &&
          other.barangId == this.barangId &&
          other.nama == this.nama &&
          other.kode == this.kode &&
          other.satuan == this.satuan &&
          other.isi == this.isi &&
          other.stokDihitung == this.stokDihitung &&
          other.jumlah == this.jumlah &&
          other.harga == this.harga &&
          other.hargaAsal == this.hargaAsal &&
          other.diskonPersen == this.diskonPersen &&
          other.diskon == this.diskon &&
          other.subtotal == this.subtotal &&
          other.modal == this.modal &&
          other.catatan == this.catatan);
}

class TabelNotaBarisCompanion extends UpdateCompanion<NotaBaris> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> notaId;
  final Value<int> urutan;
  final Value<String?> barisAsalId;
  final Value<String?> barangId;
  final Value<String> nama;
  final Value<String?> kode;
  final Value<String?> satuan;
  final Value<int> isi;
  final Value<bool> stokDihitung;
  final Value<int> jumlah;
  final Value<int> harga;
  final Value<int?> hargaAsal;
  final Value<int?> diskonPersen;
  final Value<int> diskon;
  final Value<int> subtotal;
  final Value<int?> modal;
  final Value<String?> catatan;
  final Value<int> rowid;
  const TabelNotaBarisCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.notaId = const Value.absent(),
    this.urutan = const Value.absent(),
    this.barisAsalId = const Value.absent(),
    this.barangId = const Value.absent(),
    this.nama = const Value.absent(),
    this.kode = const Value.absent(),
    this.satuan = const Value.absent(),
    this.isi = const Value.absent(),
    this.stokDihitung = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.harga = const Value.absent(),
    this.hargaAsal = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskon = const Value.absent(),
    this.subtotal = const Value.absent(),
    this.modal = const Value.absent(),
    this.catatan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelNotaBarisCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String notaId,
    required int urutan,
    this.barisAsalId = const Value.absent(),
    this.barangId = const Value.absent(),
    required String nama,
    this.kode = const Value.absent(),
    this.satuan = const Value.absent(),
    this.isi = const Value.absent(),
    required bool stokDihitung,
    required int jumlah,
    required int harga,
    this.hargaAsal = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskon = const Value.absent(),
    required int subtotal,
    this.modal = const Value.absent(),
    this.catatan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       notaId = Value(notaId),
       urutan = Value(urutan),
       nama = Value(nama),
       stokDihitung = Value(stokDihitung),
       jumlah = Value(jumlah),
       harga = Value(harga),
       subtotal = Value(subtotal);
  static Insertable<NotaBaris> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? notaId,
    Expression<int>? urutan,
    Expression<String>? barisAsalId,
    Expression<String>? barangId,
    Expression<String>? nama,
    Expression<String>? kode,
    Expression<String>? satuan,
    Expression<int>? isi,
    Expression<bool>? stokDihitung,
    Expression<int>? jumlah,
    Expression<int>? harga,
    Expression<int>? hargaAsal,
    Expression<int>? diskonPersen,
    Expression<int>? diskon,
    Expression<int>? subtotal,
    Expression<int>? modal,
    Expression<String>? catatan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (notaId != null) 'nota_id': notaId,
      if (urutan != null) 'urutan': urutan,
      if (barisAsalId != null) 'baris_asal_id': barisAsalId,
      if (barangId != null) 'barang_id': barangId,
      if (nama != null) 'nama': nama,
      if (kode != null) 'kode': kode,
      if (satuan != null) 'satuan': satuan,
      if (isi != null) 'isi': isi,
      if (stokDihitung != null) 'stok_dihitung': stokDihitung,
      if (jumlah != null) 'jumlah': jumlah,
      if (harga != null) 'harga': harga,
      if (hargaAsal != null) 'harga_asal': hargaAsal,
      if (diskonPersen != null) 'diskon_persen': diskonPersen,
      if (diskon != null) 'diskon': diskon,
      if (subtotal != null) 'subtotal': subtotal,
      if (modal != null) 'modal': modal,
      if (catatan != null) 'catatan': catatan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelNotaBarisCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? notaId,
    Value<int>? urutan,
    Value<String?>? barisAsalId,
    Value<String?>? barangId,
    Value<String>? nama,
    Value<String?>? kode,
    Value<String?>? satuan,
    Value<int>? isi,
    Value<bool>? stokDihitung,
    Value<int>? jumlah,
    Value<int>? harga,
    Value<int?>? hargaAsal,
    Value<int?>? diskonPersen,
    Value<int>? diskon,
    Value<int>? subtotal,
    Value<int?>? modal,
    Value<String?>? catatan,
    Value<int>? rowid,
  }) {
    return TabelNotaBarisCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      notaId: notaId ?? this.notaId,
      urutan: urutan ?? this.urutan,
      barisAsalId: barisAsalId ?? this.barisAsalId,
      barangId: barangId ?? this.barangId,
      nama: nama ?? this.nama,
      kode: kode ?? this.kode,
      satuan: satuan ?? this.satuan,
      isi: isi ?? this.isi,
      stokDihitung: stokDihitung ?? this.stokDihitung,
      jumlah: jumlah ?? this.jumlah,
      harga: harga ?? this.harga,
      hargaAsal: hargaAsal ?? this.hargaAsal,
      diskonPersen: diskonPersen ?? this.diskonPersen,
      diskon: diskon ?? this.diskon,
      subtotal: subtotal ?? this.subtotal,
      modal: modal ?? this.modal,
      catatan: catatan ?? this.catatan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaBarisTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (notaId.present) {
      map['nota_id'] = Variable<String>(notaId.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (barisAsalId.present) {
      map['baris_asal_id'] = Variable<String>(barisAsalId.value);
    }
    if (barangId.present) {
      map['barang_id'] = Variable<String>(barangId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (kode.present) {
      map['kode'] = Variable<String>(kode.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (isi.present) {
      map['isi'] = Variable<int>(isi.value);
    }
    if (stokDihitung.present) {
      map['stok_dihitung'] = Variable<bool>(stokDihitung.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (harga.present) {
      map['harga'] = Variable<int>(harga.value);
    }
    if (hargaAsal.present) {
      map['harga_asal'] = Variable<int>(hargaAsal.value);
    }
    if (diskonPersen.present) {
      map['diskon_persen'] = Variable<int>(diskonPersen.value);
    }
    if (diskon.present) {
      map['diskon'] = Variable<int>(diskon.value);
    }
    if (subtotal.present) {
      map['subtotal'] = Variable<int>(subtotal.value);
    }
    if (modal.present) {
      map['modal'] = Variable<int>(modal.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelNotaBarisCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaId: $notaId, ')
          ..write('urutan: $urutan, ')
          ..write('barisAsalId: $barisAsalId, ')
          ..write('barangId: $barangId, ')
          ..write('nama: $nama, ')
          ..write('kode: $kode, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('stokDihitung: $stokDihitung, ')
          ..write('jumlah: $jumlah, ')
          ..write('harga: $harga, ')
          ..write('hargaAsal: $hargaAsal, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskon: $diskon, ')
          ..write('subtotal: $subtotal, ')
          ..write('modal: $modal, ')
          ..write('catatan: $catatan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelStokRiwayatTable extends TabelStokRiwayat
    with TableInfo<$TabelStokRiwayatTable, StokRiwayat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelStokRiwayatTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelStokRiwayatTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _barangIdMeta = const VerificationMeta(
    'barangId',
  );
  @override
  late final GeneratedColumn<String> barangId = GeneratedColumn<String>(
    'barang_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES barang (id)',
    ),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isiMeta = const VerificationMeta('isi');
  @override
  late final GeneratedColumn<int> isi = GeneratedColumn<int>(
    'isi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AlasanStok, String> alasan =
      GeneratedColumn<String>(
        'alasan',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AlasanStok>($TabelStokRiwayatTable.$converteralasan);
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notaBarisIdMeta = const VerificationMeta(
    'notaBarisId',
  );
  @override
  late final GeneratedColumn<String> notaBarisId = GeneratedColumn<String>(
    'nota_baris_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota_baris (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    barangId,
    jumlah,
    satuan,
    isi,
    alasan,
    catatan,
    notaBarisId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stok_riwayat';
  @override
  VerificationContext validateIntegrity(
    Insertable<StokRiwayat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('barang_id')) {
      context.handle(
        _barangIdMeta,
        barangId.isAcceptableOrUnknown(data['barang_id']!, _barangIdMeta),
      );
    } else if (isInserting) {
      context.missing(_barangIdMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    } else if (isInserting) {
      context.missing(_satuanMeta);
    }
    if (data.containsKey('isi')) {
      context.handle(
        _isiMeta,
        isi.isAcceptableOrUnknown(data['isi']!, _isiMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('nota_baris_id')) {
      context.handle(
        _notaBarisIdMeta,
        notaBarisId.isAcceptableOrUnknown(
          data['nota_baris_id']!,
          _notaBarisIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StokRiwayat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StokRiwayat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelStokRiwayatTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      barangId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barang_id'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      )!,
      isi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}isi'],
      )!,
      alasan: $TabelStokRiwayatTable.$converteralasan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}alasan'],
        )!,
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      notaBarisId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_baris_id'],
      ),
    );
  }

  @override
  $TabelStokRiwayatTable createAlias(String alias) {
    return $TabelStokRiwayatTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<AlasanStok, String> $converteralasan =
      const PengubahKode(AlasanStok.values, cadangan: AlasanStok.koreksi);
  @override
  bool get isStrict => true;
}

class StokRiwayat extends DataClass implements Insertable<StokRiwayat> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String perangkatId;
  final String stafId;
  final String barangId;

  /// Per seribu satuan terkecil. Plus berarti masuk, minus berarti keluar.
  final int jumlah;

  /// Satuan yang dipakai saat dicatat, dan isinya dalam satuan terkecil.
  final String satuan;
  final int isi;
  final AlasanStok alasan;
  final String? catatan;

  /// Terisi kalau stoknya berubah karena nota.
  final String? notaBarisId;
  const StokRiwayat({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    required this.stafId,
    required this.barangId,
    required this.jumlah,
    required this.satuan,
    required this.isi,
    required this.alasan,
    this.catatan,
    this.notaBarisId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelStokRiwayatTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['staf_id'] = Variable<String>(stafId);
    map['barang_id'] = Variable<String>(barangId);
    map['jumlah'] = Variable<int>(jumlah);
    map['satuan'] = Variable<String>(satuan);
    map['isi'] = Variable<int>(isi);
    {
      map['alasan'] = Variable<String>(
        $TabelStokRiwayatTable.$converteralasan.toSql(alasan),
      );
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    if (!nullToAbsent || notaBarisId != null) {
      map['nota_baris_id'] = Variable<String>(notaBarisId);
    }
    return map;
  }

  TabelStokRiwayatCompanion toCompanion(bool nullToAbsent) {
    return TabelStokRiwayatCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      stafId: Value(stafId),
      barangId: Value(barangId),
      jumlah: Value(jumlah),
      satuan: Value(satuan),
      isi: Value(isi),
      alasan: Value(alasan),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      notaBarisId: notaBarisId == null && nullToAbsent
          ? const Value.absent()
          : Value(notaBarisId),
    );
  }

  factory StokRiwayat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StokRiwayat(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      stafId: serializer.fromJson<String>(json['stafId']),
      barangId: serializer.fromJson<String>(json['barangId']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      satuan: serializer.fromJson<String>(json['satuan']),
      isi: serializer.fromJson<int>(json['isi']),
      alasan: serializer.fromJson<AlasanStok>(json['alasan']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      notaBarisId: serializer.fromJson<String?>(json['notaBarisId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'stafId': serializer.toJson<String>(stafId),
      'barangId': serializer.toJson<String>(barangId),
      'jumlah': serializer.toJson<int>(jumlah),
      'satuan': serializer.toJson<String>(satuan),
      'isi': serializer.toJson<int>(isi),
      'alasan': serializer.toJson<AlasanStok>(alasan),
      'catatan': serializer.toJson<String?>(catatan),
      'notaBarisId': serializer.toJson<String?>(notaBarisId),
    };
  }

  StokRiwayat copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    String? stafId,
    String? barangId,
    int? jumlah,
    String? satuan,
    int? isi,
    AlasanStok? alasan,
    Value<String?> catatan = const Value.absent(),
    Value<String?> notaBarisId = const Value.absent(),
  }) => StokRiwayat(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    stafId: stafId ?? this.stafId,
    barangId: barangId ?? this.barangId,
    jumlah: jumlah ?? this.jumlah,
    satuan: satuan ?? this.satuan,
    isi: isi ?? this.isi,
    alasan: alasan ?? this.alasan,
    catatan: catatan.present ? catatan.value : this.catatan,
    notaBarisId: notaBarisId.present ? notaBarisId.value : this.notaBarisId,
  );
  StokRiwayat copyWithCompanion(TabelStokRiwayatCompanion data) {
    return StokRiwayat(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      barangId: data.barangId.present ? data.barangId.value : this.barangId,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      isi: data.isi.present ? data.isi.value : this.isi,
      alasan: data.alasan.present ? data.alasan.value : this.alasan,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      notaBarisId: data.notaBarisId.present
          ? data.notaBarisId.value
          : this.notaBarisId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StokRiwayat(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('barangId: $barangId, ')
          ..write('jumlah: $jumlah, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('alasan: $alasan, ')
          ..write('catatan: $catatan, ')
          ..write('notaBarisId: $notaBarisId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    barangId,
    jumlah,
    satuan,
    isi,
    alasan,
    catatan,
    notaBarisId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StokRiwayat &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.stafId == this.stafId &&
          other.barangId == this.barangId &&
          other.jumlah == this.jumlah &&
          other.satuan == this.satuan &&
          other.isi == this.isi &&
          other.alasan == this.alasan &&
          other.catatan == this.catatan &&
          other.notaBarisId == this.notaBarisId);
}

class TabelStokRiwayatCompanion extends UpdateCompanion<StokRiwayat> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String> stafId;
  final Value<String> barangId;
  final Value<int> jumlah;
  final Value<String> satuan;
  final Value<int> isi;
  final Value<AlasanStok> alasan;
  final Value<String?> catatan;
  final Value<String?> notaBarisId;
  final Value<int> rowid;
  const TabelStokRiwayatCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.barangId = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.satuan = const Value.absent(),
    this.isi = const Value.absent(),
    this.alasan = const Value.absent(),
    this.catatan = const Value.absent(),
    this.notaBarisId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelStokRiwayatCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    required String stafId,
    required String barangId,
    required int jumlah,
    required String satuan,
    this.isi = const Value.absent(),
    required AlasanStok alasan,
    this.catatan = const Value.absent(),
    this.notaBarisId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       stafId = Value(stafId),
       barangId = Value(barangId),
       jumlah = Value(jumlah),
       satuan = Value(satuan),
       alasan = Value(alasan);
  static Insertable<StokRiwayat> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? stafId,
    Expression<String>? barangId,
    Expression<int>? jumlah,
    Expression<String>? satuan,
    Expression<int>? isi,
    Expression<String>? alasan,
    Expression<String>? catatan,
    Expression<String>? notaBarisId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (stafId != null) 'staf_id': stafId,
      if (barangId != null) 'barang_id': barangId,
      if (jumlah != null) 'jumlah': jumlah,
      if (satuan != null) 'satuan': satuan,
      if (isi != null) 'isi': isi,
      if (alasan != null) 'alasan': alasan,
      if (catatan != null) 'catatan': catatan,
      if (notaBarisId != null) 'nota_baris_id': notaBarisId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelStokRiwayatCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String>? stafId,
    Value<String>? barangId,
    Value<int>? jumlah,
    Value<String>? satuan,
    Value<int>? isi,
    Value<AlasanStok>? alasan,
    Value<String?>? catatan,
    Value<String?>? notaBarisId,
    Value<int>? rowid,
  }) {
    return TabelStokRiwayatCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      stafId: stafId ?? this.stafId,
      barangId: barangId ?? this.barangId,
      jumlah: jumlah ?? this.jumlah,
      satuan: satuan ?? this.satuan,
      isi: isi ?? this.isi,
      alasan: alasan ?? this.alasan,
      catatan: catatan ?? this.catatan,
      notaBarisId: notaBarisId ?? this.notaBarisId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelStokRiwayatTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (barangId.present) {
      map['barang_id'] = Variable<String>(barangId.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (isi.present) {
      map['isi'] = Variable<int>(isi.value);
    }
    if (alasan.present) {
      map['alasan'] = Variable<String>(
        $TabelStokRiwayatTable.$converteralasan.toSql(alasan.value),
      );
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (notaBarisId.present) {
      map['nota_baris_id'] = Variable<String>(notaBarisId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelStokRiwayatCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('barangId: $barangId, ')
          ..write('jumlah: $jumlah, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('alasan: $alasan, ')
          ..write('catatan: $catatan, ')
          ..write('notaBarisId: $notaBarisId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelStokLapisanTable extends TabelStokLapisan
    with TableInfo<$TabelStokLapisanTable, StokLapisan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelStokLapisanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelStokLapisanTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelStokLapisanTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelStokLapisanTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _barangIdMeta = const VerificationMeta(
    'barangId',
  );
  @override
  late final GeneratedColumn<String> barangId = GeneratedColumn<String>(
    'barang_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES barang (id)',
    ),
  );
  static const VerificationMeta _riwayatIdMeta = const VerificationMeta(
    'riwayatId',
  );
  @override
  late final GeneratedColumn<String> riwayatId = GeneratedColumn<String>(
    'riwayat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stok_riwayat (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> masukPada =
      GeneratedColumn<int>(
        'masuk_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelStokLapisanTable.$convertermasukPada);
  static const VerificationMeta _jumlahAwalMeta = const VerificationMeta(
    'jumlahAwal',
  );
  @override
  late final GeneratedColumn<int> jumlahAwal = GeneratedColumn<int>(
    'jumlah_awal',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sisaMeta = const VerificationMeta('sisa');
  @override
  late final GeneratedColumn<int> sisa = GeneratedColumn<int>(
    'sisa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaBeliMeta = const VerificationMeta(
    'hargaBeli',
  );
  @override
  late final GeneratedColumn<int> hargaBeli = GeneratedColumn<int>(
    'harga_beli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiSisaMeta = const VerificationMeta(
    'nilaiSisa',
  );
  @override
  late final GeneratedColumn<int> nilaiSisa = GeneratedColumn<int>(
    'nilai_sisa',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    barangId,
    riwayatId,
    masukPada,
    jumlahAwal,
    sisa,
    hargaBeli,
    nilaiSisa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stok_lapisan';
  @override
  VerificationContext validateIntegrity(
    Insertable<StokLapisan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('barang_id')) {
      context.handle(
        _barangIdMeta,
        barangId.isAcceptableOrUnknown(data['barang_id']!, _barangIdMeta),
      );
    } else if (isInserting) {
      context.missing(_barangIdMeta);
    }
    if (data.containsKey('riwayat_id')) {
      context.handle(
        _riwayatIdMeta,
        riwayatId.isAcceptableOrUnknown(data['riwayat_id']!, _riwayatIdMeta),
      );
    } else if (isInserting) {
      context.missing(_riwayatIdMeta);
    }
    if (data.containsKey('jumlah_awal')) {
      context.handle(
        _jumlahAwalMeta,
        jumlahAwal.isAcceptableOrUnknown(data['jumlah_awal']!, _jumlahAwalMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahAwalMeta);
    }
    if (data.containsKey('sisa')) {
      context.handle(
        _sisaMeta,
        sisa.isAcceptableOrUnknown(data['sisa']!, _sisaMeta),
      );
    } else if (isInserting) {
      context.missing(_sisaMeta);
    }
    if (data.containsKey('harga_beli')) {
      context.handle(
        _hargaBeliMeta,
        hargaBeli.isAcceptableOrUnknown(data['harga_beli']!, _hargaBeliMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaBeliMeta);
    }
    if (data.containsKey('nilai_sisa')) {
      context.handle(
        _nilaiSisaMeta,
        nilaiSisa.isAcceptableOrUnknown(data['nilai_sisa']!, _nilaiSisaMeta),
      );
    } else if (isInserting) {
      context.missing(_nilaiSisaMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StokLapisan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StokLapisan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelStokLapisanTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelStokLapisanTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelStokLapisanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      barangId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barang_id'],
      )!,
      riwayatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}riwayat_id'],
      )!,
      masukPada: $TabelStokLapisanTable.$convertermasukPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}masuk_pada'],
        )!,
      ),
      jumlahAwal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah_awal'],
      )!,
      sisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sisa'],
      )!,
      hargaBeli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_beli'],
      )!,
      nilaiSisa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nilai_sisa'],
      )!,
    );
  }

  @override
  $TabelStokLapisanTable createAlias(String alias) {
    return $TabelStokLapisanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<DateTime, int> $convertermasukPada =
      const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class StokLapisan extends DataClass implements Insertable<StokLapisan> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final String barangId;

  /// Catatan stok masuk yang membuat lapisan ini.
  final String riwayatId;
  final DateTime masukPada;

  /// Jumlah yang datang, per seribu satuan terkecil. Kalau stoknya sedang
  /// minus, sebagian langsung menutupnya dan tidak masuk [sisa].
  final int jumlahAwal;
  final int sisa;

  /// Harga beli asli, rupiah per satuan terkecil.
  final int hargaBeli;

  /// Modal seluruh [sisa], dalam rupiah. Disimpan sebagai jumlah, bukan per
  /// barang, supaya modal terjual ditambah sisanya selalu sama dengan nilai
  /// belinya walaupun rata-ratanya tidak bulat.
  final int nilaiSisa;
  const StokLapisan({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.barangId,
    required this.riwayatId,
    required this.masukPada,
    required this.jumlahAwal,
    required this.sisa,
    required this.hargaBeli,
    required this.nilaiSisa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelStokLapisanTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelStokLapisanTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelStokLapisanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['barang_id'] = Variable<String>(barangId);
    map['riwayat_id'] = Variable<String>(riwayatId);
    {
      map['masuk_pada'] = Variable<int>(
        $TabelStokLapisanTable.$convertermasukPada.toSql(masukPada),
      );
    }
    map['jumlah_awal'] = Variable<int>(jumlahAwal);
    map['sisa'] = Variable<int>(sisa);
    map['harga_beli'] = Variable<int>(hargaBeli);
    map['nilai_sisa'] = Variable<int>(nilaiSisa);
    return map;
  }

  TabelStokLapisanCompanion toCompanion(bool nullToAbsent) {
    return TabelStokLapisanCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      barangId: Value(barangId),
      riwayatId: Value(riwayatId),
      masukPada: Value(masukPada),
      jumlahAwal: Value(jumlahAwal),
      sisa: Value(sisa),
      hargaBeli: Value(hargaBeli),
      nilaiSisa: Value(nilaiSisa),
    );
  }

  factory StokLapisan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StokLapisan(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      barangId: serializer.fromJson<String>(json['barangId']),
      riwayatId: serializer.fromJson<String>(json['riwayatId']),
      masukPada: serializer.fromJson<DateTime>(json['masukPada']),
      jumlahAwal: serializer.fromJson<int>(json['jumlahAwal']),
      sisa: serializer.fromJson<int>(json['sisa']),
      hargaBeli: serializer.fromJson<int>(json['hargaBeli']),
      nilaiSisa: serializer.fromJson<int>(json['nilaiSisa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'barangId': serializer.toJson<String>(barangId),
      'riwayatId': serializer.toJson<String>(riwayatId),
      'masukPada': serializer.toJson<DateTime>(masukPada),
      'jumlahAwal': serializer.toJson<int>(jumlahAwal),
      'sisa': serializer.toJson<int>(sisa),
      'hargaBeli': serializer.toJson<int>(hargaBeli),
      'nilaiSisa': serializer.toJson<int>(nilaiSisa),
    };
  }

  StokLapisan copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? barangId,
    String? riwayatId,
    DateTime? masukPada,
    int? jumlahAwal,
    int? sisa,
    int? hargaBeli,
    int? nilaiSisa,
  }) => StokLapisan(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    barangId: barangId ?? this.barangId,
    riwayatId: riwayatId ?? this.riwayatId,
    masukPada: masukPada ?? this.masukPada,
    jumlahAwal: jumlahAwal ?? this.jumlahAwal,
    sisa: sisa ?? this.sisa,
    hargaBeli: hargaBeli ?? this.hargaBeli,
    nilaiSisa: nilaiSisa ?? this.nilaiSisa,
  );
  StokLapisan copyWithCompanion(TabelStokLapisanCompanion data) {
    return StokLapisan(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      barangId: data.barangId.present ? data.barangId.value : this.barangId,
      riwayatId: data.riwayatId.present ? data.riwayatId.value : this.riwayatId,
      masukPada: data.masukPada.present ? data.masukPada.value : this.masukPada,
      jumlahAwal: data.jumlahAwal.present
          ? data.jumlahAwal.value
          : this.jumlahAwal,
      sisa: data.sisa.present ? data.sisa.value : this.sisa,
      hargaBeli: data.hargaBeli.present ? data.hargaBeli.value : this.hargaBeli,
      nilaiSisa: data.nilaiSisa.present ? data.nilaiSisa.value : this.nilaiSisa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StokLapisan(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('barangId: $barangId, ')
          ..write('riwayatId: $riwayatId, ')
          ..write('masukPada: $masukPada, ')
          ..write('jumlahAwal: $jumlahAwal, ')
          ..write('sisa: $sisa, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('nilaiSisa: $nilaiSisa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    barangId,
    riwayatId,
    masukPada,
    jumlahAwal,
    sisa,
    hargaBeli,
    nilaiSisa,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StokLapisan &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.barangId == this.barangId &&
          other.riwayatId == this.riwayatId &&
          other.masukPada == this.masukPada &&
          other.jumlahAwal == this.jumlahAwal &&
          other.sisa == this.sisa &&
          other.hargaBeli == this.hargaBeli &&
          other.nilaiSisa == this.nilaiSisa);
}

class TabelStokLapisanCompanion extends UpdateCompanion<StokLapisan> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> barangId;
  final Value<String> riwayatId;
  final Value<DateTime> masukPada;
  final Value<int> jumlahAwal;
  final Value<int> sisa;
  final Value<int> hargaBeli;
  final Value<int> nilaiSisa;
  final Value<int> rowid;
  const TabelStokLapisanCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.barangId = const Value.absent(),
    this.riwayatId = const Value.absent(),
    this.masukPada = const Value.absent(),
    this.jumlahAwal = const Value.absent(),
    this.sisa = const Value.absent(),
    this.hargaBeli = const Value.absent(),
    this.nilaiSisa = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelStokLapisanCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String barangId,
    required String riwayatId,
    required DateTime masukPada,
    required int jumlahAwal,
    required int sisa,
    required int hargaBeli,
    required int nilaiSisa,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       barangId = Value(barangId),
       riwayatId = Value(riwayatId),
       masukPada = Value(masukPada),
       jumlahAwal = Value(jumlahAwal),
       sisa = Value(sisa),
       hargaBeli = Value(hargaBeli),
       nilaiSisa = Value(nilaiSisa);
  static Insertable<StokLapisan> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? barangId,
    Expression<String>? riwayatId,
    Expression<int>? masukPada,
    Expression<int>? jumlahAwal,
    Expression<int>? sisa,
    Expression<int>? hargaBeli,
    Expression<int>? nilaiSisa,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (barangId != null) 'barang_id': barangId,
      if (riwayatId != null) 'riwayat_id': riwayatId,
      if (masukPada != null) 'masuk_pada': masukPada,
      if (jumlahAwal != null) 'jumlah_awal': jumlahAwal,
      if (sisa != null) 'sisa': sisa,
      if (hargaBeli != null) 'harga_beli': hargaBeli,
      if (nilaiSisa != null) 'nilai_sisa': nilaiSisa,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelStokLapisanCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? barangId,
    Value<String>? riwayatId,
    Value<DateTime>? masukPada,
    Value<int>? jumlahAwal,
    Value<int>? sisa,
    Value<int>? hargaBeli,
    Value<int>? nilaiSisa,
    Value<int>? rowid,
  }) {
    return TabelStokLapisanCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      barangId: barangId ?? this.barangId,
      riwayatId: riwayatId ?? this.riwayatId,
      masukPada: masukPada ?? this.masukPada,
      jumlahAwal: jumlahAwal ?? this.jumlahAwal,
      sisa: sisa ?? this.sisa,
      hargaBeli: hargaBeli ?? this.hargaBeli,
      nilaiSisa: nilaiSisa ?? this.nilaiSisa,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelStokLapisanTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelStokLapisanTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelStokLapisanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (barangId.present) {
      map['barang_id'] = Variable<String>(barangId.value);
    }
    if (riwayatId.present) {
      map['riwayat_id'] = Variable<String>(riwayatId.value);
    }
    if (masukPada.present) {
      map['masuk_pada'] = Variable<int>(
        $TabelStokLapisanTable.$convertermasukPada.toSql(masukPada.value),
      );
    }
    if (jumlahAwal.present) {
      map['jumlah_awal'] = Variable<int>(jumlahAwal.value);
    }
    if (sisa.present) {
      map['sisa'] = Variable<int>(sisa.value);
    }
    if (hargaBeli.present) {
      map['harga_beli'] = Variable<int>(hargaBeli.value);
    }
    if (nilaiSisa.present) {
      map['nilai_sisa'] = Variable<int>(nilaiSisa.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelStokLapisanCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('barangId: $barangId, ')
          ..write('riwayatId: $riwayatId, ')
          ..write('masukPada: $masukPada, ')
          ..write('jumlahAwal: $jumlahAwal, ')
          ..write('sisa: $sisa, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('nilaiSisa: $nilaiSisa, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelNotaModalTable extends TabelNotaModal
    with TableInfo<$TabelNotaModalTable, NotaModal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelNotaModalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelNotaModalTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _notaBarisIdMeta = const VerificationMeta(
    'notaBarisId',
  );
  @override
  late final GeneratedColumn<String> notaBarisId = GeneratedColumn<String>(
    'nota_baris_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota_baris (id)',
    ),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapisanIdMeta = const VerificationMeta(
    'lapisanId',
  );
  @override
  late final GeneratedColumn<String> lapisanId = GeneratedColumn<String>(
    'lapisan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES stok_lapisan (id)',
    ),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaBeliMeta = const VerificationMeta(
    'hargaBeli',
  );
  @override
  late final GeneratedColumn<int> hargaBeli = GeneratedColumn<int>(
    'harga_beli',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiMeta = const VerificationMeta('nilai');
  @override
  late final GeneratedColumn<int> nilai = GeneratedColumn<int>(
    'nilai',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaBarisId,
    urutan,
    lapisanId,
    jumlah,
    hargaBeli,
    nilai,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nota_modal';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotaModal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nota_baris_id')) {
      context.handle(
        _notaBarisIdMeta,
        notaBarisId.isAcceptableOrUnknown(
          data['nota_baris_id']!,
          _notaBarisIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_notaBarisIdMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('lapisan_id')) {
      context.handle(
        _lapisanIdMeta,
        lapisanId.isAcceptableOrUnknown(data['lapisan_id']!, _lapisanIdMeta),
      );
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('harga_beli')) {
      context.handle(
        _hargaBeliMeta,
        hargaBeli.isAcceptableOrUnknown(data['harga_beli']!, _hargaBeliMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaBeliMeta);
    }
    if (data.containsKey('nilai')) {
      context.handle(
        _nilaiMeta,
        nilai.isAcceptableOrUnknown(data['nilai']!, _nilaiMeta),
      );
    } else if (isInserting) {
      context.missing(_nilaiMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {notaBarisId, urutan},
  ];
  @override
  NotaModal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotaModal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelNotaModalTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      notaBarisId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_baris_id'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      lapisanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lapisan_id'],
      ),
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      hargaBeli: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_beli'],
      )!,
      nilai: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nilai'],
      )!,
    );
  }

  @override
  $TabelNotaModalTable createAlias(String alias) {
    return $TabelNotaModalTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class NotaModal extends DataClass implements Insertable<NotaModal> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String notaBarisId;

  /// Urutan keluarnya. Saat retur, yang terakhir keluar kembali lebih dulu.
  final int urutan;

  /// Kosong berarti memakai harga beli di data barang, misalnya saat stok
  /// minus.
  final String? lapisanId;

  /// Per seribu satuan terkecil.
  final int jumlah;

  /// Harga beli asli, rupiah per satuan terkecil.
  final int hargaBeli;

  /// Modal seluruh [jumlah], rupiah.
  final int nilai;
  const NotaModal({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.notaBarisId,
    required this.urutan,
    this.lapisanId,
    required this.jumlah,
    required this.hargaBeli,
    required this.nilai,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaModalTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nota_baris_id'] = Variable<String>(notaBarisId);
    map['urutan'] = Variable<int>(urutan);
    if (!nullToAbsent || lapisanId != null) {
      map['lapisan_id'] = Variable<String>(lapisanId);
    }
    map['jumlah'] = Variable<int>(jumlah);
    map['harga_beli'] = Variable<int>(hargaBeli);
    map['nilai'] = Variable<int>(nilai);
    return map;
  }

  TabelNotaModalCompanion toCompanion(bool nullToAbsent) {
    return TabelNotaModalCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      notaBarisId: Value(notaBarisId),
      urutan: Value(urutan),
      lapisanId: lapisanId == null && nullToAbsent
          ? const Value.absent()
          : Value(lapisanId),
      jumlah: Value(jumlah),
      hargaBeli: Value(hargaBeli),
      nilai: Value(nilai),
    );
  }

  factory NotaModal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotaModal(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      notaBarisId: serializer.fromJson<String>(json['notaBarisId']),
      urutan: serializer.fromJson<int>(json['urutan']),
      lapisanId: serializer.fromJson<String?>(json['lapisanId']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      hargaBeli: serializer.fromJson<int>(json['hargaBeli']),
      nilai: serializer.fromJson<int>(json['nilai']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'notaBarisId': serializer.toJson<String>(notaBarisId),
      'urutan': serializer.toJson<int>(urutan),
      'lapisanId': serializer.toJson<String?>(lapisanId),
      'jumlah': serializer.toJson<int>(jumlah),
      'hargaBeli': serializer.toJson<int>(hargaBeli),
      'nilai': serializer.toJson<int>(nilai),
    };
  }

  NotaModal copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? notaBarisId,
    int? urutan,
    Value<String?> lapisanId = const Value.absent(),
    int? jumlah,
    int? hargaBeli,
    int? nilai,
  }) => NotaModal(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    notaBarisId: notaBarisId ?? this.notaBarisId,
    urutan: urutan ?? this.urutan,
    lapisanId: lapisanId.present ? lapisanId.value : this.lapisanId,
    jumlah: jumlah ?? this.jumlah,
    hargaBeli: hargaBeli ?? this.hargaBeli,
    nilai: nilai ?? this.nilai,
  );
  NotaModal copyWithCompanion(TabelNotaModalCompanion data) {
    return NotaModal(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      notaBarisId: data.notaBarisId.present
          ? data.notaBarisId.value
          : this.notaBarisId,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      lapisanId: data.lapisanId.present ? data.lapisanId.value : this.lapisanId,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      hargaBeli: data.hargaBeli.present ? data.hargaBeli.value : this.hargaBeli,
      nilai: data.nilai.present ? data.nilai.value : this.nilai,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotaModal(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaBarisId: $notaBarisId, ')
          ..write('urutan: $urutan, ')
          ..write('lapisanId: $lapisanId, ')
          ..write('jumlah: $jumlah, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('nilai: $nilai')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaBarisId,
    urutan,
    lapisanId,
    jumlah,
    hargaBeli,
    nilai,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotaModal &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.notaBarisId == this.notaBarisId &&
          other.urutan == this.urutan &&
          other.lapisanId == this.lapisanId &&
          other.jumlah == this.jumlah &&
          other.hargaBeli == this.hargaBeli &&
          other.nilai == this.nilai);
}

class TabelNotaModalCompanion extends UpdateCompanion<NotaModal> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> notaBarisId;
  final Value<int> urutan;
  final Value<String?> lapisanId;
  final Value<int> jumlah;
  final Value<int> hargaBeli;
  final Value<int> nilai;
  final Value<int> rowid;
  const TabelNotaModalCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.notaBarisId = const Value.absent(),
    this.urutan = const Value.absent(),
    this.lapisanId = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.hargaBeli = const Value.absent(),
    this.nilai = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelNotaModalCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String notaBarisId,
    required int urutan,
    this.lapisanId = const Value.absent(),
    required int jumlah,
    required int hargaBeli,
    required int nilai,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       notaBarisId = Value(notaBarisId),
       urutan = Value(urutan),
       jumlah = Value(jumlah),
       hargaBeli = Value(hargaBeli),
       nilai = Value(nilai);
  static Insertable<NotaModal> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? notaBarisId,
    Expression<int>? urutan,
    Expression<String>? lapisanId,
    Expression<int>? jumlah,
    Expression<int>? hargaBeli,
    Expression<int>? nilai,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (notaBarisId != null) 'nota_baris_id': notaBarisId,
      if (urutan != null) 'urutan': urutan,
      if (lapisanId != null) 'lapisan_id': lapisanId,
      if (jumlah != null) 'jumlah': jumlah,
      if (hargaBeli != null) 'harga_beli': hargaBeli,
      if (nilai != null) 'nilai': nilai,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelNotaModalCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? notaBarisId,
    Value<int>? urutan,
    Value<String?>? lapisanId,
    Value<int>? jumlah,
    Value<int>? hargaBeli,
    Value<int>? nilai,
    Value<int>? rowid,
  }) {
    return TabelNotaModalCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      notaBarisId: notaBarisId ?? this.notaBarisId,
      urutan: urutan ?? this.urutan,
      lapisanId: lapisanId ?? this.lapisanId,
      jumlah: jumlah ?? this.jumlah,
      hargaBeli: hargaBeli ?? this.hargaBeli,
      nilai: nilai ?? this.nilai,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaModalTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (notaBarisId.present) {
      map['nota_baris_id'] = Variable<String>(notaBarisId.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (lapisanId.present) {
      map['lapisan_id'] = Variable<String>(lapisanId.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (hargaBeli.present) {
      map['harga_beli'] = Variable<int>(hargaBeli.value);
    }
    if (nilai.present) {
      map['nilai'] = Variable<int>(nilai.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelNotaModalCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaBarisId: $notaBarisId, ')
          ..write('urutan: $urutan, ')
          ..write('lapisanId: $lapisanId, ')
          ..write('jumlah: $jumlah, ')
          ..write('hargaBeli: $hargaBeli, ')
          ..write('nilai: $nilai, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelCaraBayarTable extends TabelCaraBayar
    with TableInfo<$TabelCaraBayarTable, CaraBayar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelCaraBayarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelCaraBayarTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelCaraBayarTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelCaraBayarTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisBayar, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JenisBayar>($TabelCaraBayarTable.$converterjenis);
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aktifMeta = const VerificationMeta('aktif');
  @override
  late final GeneratedColumn<bool> aktif = GeneratedColumn<bool>(
    'aktif',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aktif" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mdrPersenMeta = const VerificationMeta(
    'mdrPersen',
  );
  @override
  late final GeneratedColumn<int> mdrPersen = GeneratedColumn<int>(
    'mdr_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _mdrRupiahMeta = const VerificationMeta(
    'mdrRupiah',
  );
  @override
  late final GeneratedColumn<int> mdrRupiah = GeneratedColumn<int>(
    'mdr_rupiah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    jenis,
    nama,
    aktif,
    urutan,
    mdrPersen,
    mdrRupiah,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cara_bayar';
  @override
  VerificationContext validateIntegrity(
    Insertable<CaraBayar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('aktif')) {
      context.handle(
        _aktifMeta,
        aktif.isAcceptableOrUnknown(data['aktif']!, _aktifMeta),
      );
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('mdr_persen')) {
      context.handle(
        _mdrPersenMeta,
        mdrPersen.isAcceptableOrUnknown(data['mdr_persen']!, _mdrPersenMeta),
      );
    }
    if (data.containsKey('mdr_rupiah')) {
      context.handle(
        _mdrRupiahMeta,
        mdrRupiah.isAcceptableOrUnknown(data['mdr_rupiah']!, _mdrRupiahMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaraBayar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaraBayar(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelCaraBayarTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelCaraBayarTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelCaraBayarTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      jenis: $TabelCaraBayarTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      aktif: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aktif'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      mdrPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mdr_persen'],
      )!,
      mdrRupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mdr_rupiah'],
      )!,
    );
  }

  @override
  $TabelCaraBayarTable createAlias(String alias) {
    return $TabelCaraBayarTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<JenisBayar, String> $converterjenis = const PengubahKode(
    JenisBayar.values,
    cadangan: JenisBayar.lainnya,
  );
  @override
  bool get isStrict => true;
}

class CaraBayar extends DataClass implements Insertable<CaraBayar> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final JenisBayar jenis;
  final String nama;
  final bool aktif;
  final int urutan;

  /// Perseratus persen: 0,7% = 70.
  final int mdrPersen;
  final int mdrRupiah;
  const CaraBayar({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.jenis,
    required this.nama,
    required this.aktif,
    required this.urutan,
    required this.mdrPersen,
    required this.mdrRupiah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelCaraBayarTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelCaraBayarTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelCaraBayarTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    {
      map['jenis'] = Variable<String>(
        $TabelCaraBayarTable.$converterjenis.toSql(jenis),
      );
    }
    map['nama'] = Variable<String>(nama);
    map['aktif'] = Variable<bool>(aktif);
    map['urutan'] = Variable<int>(urutan);
    map['mdr_persen'] = Variable<int>(mdrPersen);
    map['mdr_rupiah'] = Variable<int>(mdrRupiah);
    return map;
  }

  TabelCaraBayarCompanion toCompanion(bool nullToAbsent) {
    return TabelCaraBayarCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      jenis: Value(jenis),
      nama: Value(nama),
      aktif: Value(aktif),
      urutan: Value(urutan),
      mdrPersen: Value(mdrPersen),
      mdrRupiah: Value(mdrRupiah),
    );
  }

  factory CaraBayar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaraBayar(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      jenis: serializer.fromJson<JenisBayar>(json['jenis']),
      nama: serializer.fromJson<String>(json['nama']),
      aktif: serializer.fromJson<bool>(json['aktif']),
      urutan: serializer.fromJson<int>(json['urutan']),
      mdrPersen: serializer.fromJson<int>(json['mdrPersen']),
      mdrRupiah: serializer.fromJson<int>(json['mdrRupiah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'jenis': serializer.toJson<JenisBayar>(jenis),
      'nama': serializer.toJson<String>(nama),
      'aktif': serializer.toJson<bool>(aktif),
      'urutan': serializer.toJson<int>(urutan),
      'mdrPersen': serializer.toJson<int>(mdrPersen),
      'mdrRupiah': serializer.toJson<int>(mdrRupiah),
    };
  }

  CaraBayar copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    JenisBayar? jenis,
    String? nama,
    bool? aktif,
    int? urutan,
    int? mdrPersen,
    int? mdrRupiah,
  }) => CaraBayar(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    jenis: jenis ?? this.jenis,
    nama: nama ?? this.nama,
    aktif: aktif ?? this.aktif,
    urutan: urutan ?? this.urutan,
    mdrPersen: mdrPersen ?? this.mdrPersen,
    mdrRupiah: mdrRupiah ?? this.mdrRupiah,
  );
  CaraBayar copyWithCompanion(TabelCaraBayarCompanion data) {
    return CaraBayar(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      nama: data.nama.present ? data.nama.value : this.nama,
      aktif: data.aktif.present ? data.aktif.value : this.aktif,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      mdrPersen: data.mdrPersen.present ? data.mdrPersen.value : this.mdrPersen,
      mdrRupiah: data.mdrRupiah.present ? data.mdrRupiah.value : this.mdrRupiah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaraBayar(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('jenis: $jenis, ')
          ..write('nama: $nama, ')
          ..write('aktif: $aktif, ')
          ..write('urutan: $urutan, ')
          ..write('mdrPersen: $mdrPersen, ')
          ..write('mdrRupiah: $mdrRupiah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    jenis,
    nama,
    aktif,
    urutan,
    mdrPersen,
    mdrRupiah,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaraBayar &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.jenis == this.jenis &&
          other.nama == this.nama &&
          other.aktif == this.aktif &&
          other.urutan == this.urutan &&
          other.mdrPersen == this.mdrPersen &&
          other.mdrRupiah == this.mdrRupiah);
}

class TabelCaraBayarCompanion extends UpdateCompanion<CaraBayar> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<JenisBayar> jenis;
  final Value<String> nama;
  final Value<bool> aktif;
  final Value<int> urutan;
  final Value<int> mdrPersen;
  final Value<int> mdrRupiah;
  final Value<int> rowid;
  const TabelCaraBayarCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.jenis = const Value.absent(),
    this.nama = const Value.absent(),
    this.aktif = const Value.absent(),
    this.urutan = const Value.absent(),
    this.mdrPersen = const Value.absent(),
    this.mdrRupiah = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelCaraBayarCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required JenisBayar jenis,
    required String nama,
    this.aktif = const Value.absent(),
    required int urutan,
    this.mdrPersen = const Value.absent(),
    this.mdrRupiah = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       jenis = Value(jenis),
       nama = Value(nama),
       urutan = Value(urutan);
  static Insertable<CaraBayar> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? jenis,
    Expression<String>? nama,
    Expression<bool>? aktif,
    Expression<int>? urutan,
    Expression<int>? mdrPersen,
    Expression<int>? mdrRupiah,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (jenis != null) 'jenis': jenis,
      if (nama != null) 'nama': nama,
      if (aktif != null) 'aktif': aktif,
      if (urutan != null) 'urutan': urutan,
      if (mdrPersen != null) 'mdr_persen': mdrPersen,
      if (mdrRupiah != null) 'mdr_rupiah': mdrRupiah,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelCaraBayarCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<JenisBayar>? jenis,
    Value<String>? nama,
    Value<bool>? aktif,
    Value<int>? urutan,
    Value<int>? mdrPersen,
    Value<int>? mdrRupiah,
    Value<int>? rowid,
  }) {
    return TabelCaraBayarCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      jenis: jenis ?? this.jenis,
      nama: nama ?? this.nama,
      aktif: aktif ?? this.aktif,
      urutan: urutan ?? this.urutan,
      mdrPersen: mdrPersen ?? this.mdrPersen,
      mdrRupiah: mdrRupiah ?? this.mdrRupiah,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelCaraBayarTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelCaraBayarTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelCaraBayarTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelCaraBayarTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (aktif.present) {
      map['aktif'] = Variable<bool>(aktif.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (mdrPersen.present) {
      map['mdr_persen'] = Variable<int>(mdrPersen.value);
    }
    if (mdrRupiah.present) {
      map['mdr_rupiah'] = Variable<int>(mdrRupiah.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelCaraBayarCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('jenis: $jenis, ')
          ..write('nama: $nama, ')
          ..write('aktif: $aktif, ')
          ..write('urutan: $urutan, ')
          ..write('mdrPersen: $mdrPersen, ')
          ..write('mdrRupiah: $mdrRupiah, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelNotaBayarTable extends TabelNotaBayar
    with TableInfo<$TabelNotaBayarTable, NotaBayar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelNotaBayarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelNotaBayarTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _notaIdMeta = const VerificationMeta('notaId');
  @override
  late final GeneratedColumn<String> notaId = GeneratedColumn<String>(
    'nota_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id) DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisBayar, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JenisBayar>($TabelNotaBayarTable.$converterjenis);
  static const VerificationMeta _caraBayarIdMeta = const VerificationMeta(
    'caraBayarId',
  );
  @override
  late final GeneratedColumn<String> caraBayarId = GeneratedColumn<String>(
    'cara_bayar_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cara_bayar (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diterimaMeta = const VerificationMeta(
    'diterima',
  );
  @override
  late final GeneratedColumn<int> diterima = GeneratedColumn<int>(
    'diterima',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mdrMeta = const VerificationMeta('mdr');
  @override
  late final GeneratedColumn<int> mdr = GeneratedColumn<int>(
    'mdr',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaId,
    urutan,
    jenis,
    caraBayarId,
    nama,
    jumlah,
    diterima,
    mdr,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nota_bayar';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotaBayar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nota_id')) {
      context.handle(
        _notaIdMeta,
        notaId.isAcceptableOrUnknown(data['nota_id']!, _notaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_notaIdMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('cara_bayar_id')) {
      context.handle(
        _caraBayarIdMeta,
        caraBayarId.isAcceptableOrUnknown(
          data['cara_bayar_id']!,
          _caraBayarIdMeta,
        ),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('diterima')) {
      context.handle(
        _diterimaMeta,
        diterima.isAcceptableOrUnknown(data['diterima']!, _diterimaMeta),
      );
    }
    if (data.containsKey('mdr')) {
      context.handle(
        _mdrMeta,
        mdr.isAcceptableOrUnknown(data['mdr']!, _mdrMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {notaId, urutan},
  ];
  @override
  NotaBayar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotaBayar(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelNotaBayarTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      notaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_id'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      jenis: $TabelNotaBayarTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      caraBayarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cara_bayar_id'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      diterima: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diterima'],
      ),
      mdr: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mdr'],
      )!,
    );
  }

  @override
  $TabelNotaBayarTable createAlias(String alias) {
    return $TabelNotaBayarTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<JenisBayar, String> $converterjenis = const PengubahKode(
    JenisBayar.values,
    cadangan: JenisBayar.lainnya,
  );
  @override
  bool get isStrict => true;
}

class NotaBayar extends DataClass implements Insertable<NotaBayar> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String notaId;
  final int urutan;
  final JenisBayar jenis;

  /// Kosong untuk bagian yang dikasbonkan.
  final String? caraBayarId;
  final String nama;

  /// Bagian total yang dibayar lewat cara ini, tanpa kembalian.
  final int jumlah;

  /// Uang tunai yang diserahkan. Kembalian = diterima − jumlah.
  final int? diterima;

  /// Potongan penyedia pembayaran, ditanggung toko. Pada nota batal dan retur,
  /// MDR yang berkurang hanya dicatat di notanya, karena uangnya bisa kembali
  /// lewat cara bayar lain.
  final int mdr;
  const NotaBayar({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.notaId,
    required this.urutan,
    required this.jenis,
    this.caraBayarId,
    required this.nama,
    required this.jumlah,
    this.diterima,
    required this.mdr,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaBayarTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nota_id'] = Variable<String>(notaId);
    map['urutan'] = Variable<int>(urutan);
    {
      map['jenis'] = Variable<String>(
        $TabelNotaBayarTable.$converterjenis.toSql(jenis),
      );
    }
    if (!nullToAbsent || caraBayarId != null) {
      map['cara_bayar_id'] = Variable<String>(caraBayarId);
    }
    map['nama'] = Variable<String>(nama);
    map['jumlah'] = Variable<int>(jumlah);
    if (!nullToAbsent || diterima != null) {
      map['diterima'] = Variable<int>(diterima);
    }
    map['mdr'] = Variable<int>(mdr);
    return map;
  }

  TabelNotaBayarCompanion toCompanion(bool nullToAbsent) {
    return TabelNotaBayarCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      notaId: Value(notaId),
      urutan: Value(urutan),
      jenis: Value(jenis),
      caraBayarId: caraBayarId == null && nullToAbsent
          ? const Value.absent()
          : Value(caraBayarId),
      nama: Value(nama),
      jumlah: Value(jumlah),
      diterima: diterima == null && nullToAbsent
          ? const Value.absent()
          : Value(diterima),
      mdr: Value(mdr),
    );
  }

  factory NotaBayar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotaBayar(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      notaId: serializer.fromJson<String>(json['notaId']),
      urutan: serializer.fromJson<int>(json['urutan']),
      jenis: serializer.fromJson<JenisBayar>(json['jenis']),
      caraBayarId: serializer.fromJson<String?>(json['caraBayarId']),
      nama: serializer.fromJson<String>(json['nama']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      diterima: serializer.fromJson<int?>(json['diterima']),
      mdr: serializer.fromJson<int>(json['mdr']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'notaId': serializer.toJson<String>(notaId),
      'urutan': serializer.toJson<int>(urutan),
      'jenis': serializer.toJson<JenisBayar>(jenis),
      'caraBayarId': serializer.toJson<String?>(caraBayarId),
      'nama': serializer.toJson<String>(nama),
      'jumlah': serializer.toJson<int>(jumlah),
      'diterima': serializer.toJson<int?>(diterima),
      'mdr': serializer.toJson<int>(mdr),
    };
  }

  NotaBayar copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? notaId,
    int? urutan,
    JenisBayar? jenis,
    Value<String?> caraBayarId = const Value.absent(),
    String? nama,
    int? jumlah,
    Value<int?> diterima = const Value.absent(),
    int? mdr,
  }) => NotaBayar(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    notaId: notaId ?? this.notaId,
    urutan: urutan ?? this.urutan,
    jenis: jenis ?? this.jenis,
    caraBayarId: caraBayarId.present ? caraBayarId.value : this.caraBayarId,
    nama: nama ?? this.nama,
    jumlah: jumlah ?? this.jumlah,
    diterima: diterima.present ? diterima.value : this.diterima,
    mdr: mdr ?? this.mdr,
  );
  NotaBayar copyWithCompanion(TabelNotaBayarCompanion data) {
    return NotaBayar(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      notaId: data.notaId.present ? data.notaId.value : this.notaId,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      caraBayarId: data.caraBayarId.present
          ? data.caraBayarId.value
          : this.caraBayarId,
      nama: data.nama.present ? data.nama.value : this.nama,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      diterima: data.diterima.present ? data.diterima.value : this.diterima,
      mdr: data.mdr.present ? data.mdr.value : this.mdr,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotaBayar(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaId: $notaId, ')
          ..write('urutan: $urutan, ')
          ..write('jenis: $jenis, ')
          ..write('caraBayarId: $caraBayarId, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah, ')
          ..write('diterima: $diterima, ')
          ..write('mdr: $mdr')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaId,
    urutan,
    jenis,
    caraBayarId,
    nama,
    jumlah,
    diterima,
    mdr,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotaBayar &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.notaId == this.notaId &&
          other.urutan == this.urutan &&
          other.jenis == this.jenis &&
          other.caraBayarId == this.caraBayarId &&
          other.nama == this.nama &&
          other.jumlah == this.jumlah &&
          other.diterima == this.diterima &&
          other.mdr == this.mdr);
}

class TabelNotaBayarCompanion extends UpdateCompanion<NotaBayar> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> notaId;
  final Value<int> urutan;
  final Value<JenisBayar> jenis;
  final Value<String?> caraBayarId;
  final Value<String> nama;
  final Value<int> jumlah;
  final Value<int?> diterima;
  final Value<int> mdr;
  final Value<int> rowid;
  const TabelNotaBayarCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.notaId = const Value.absent(),
    this.urutan = const Value.absent(),
    this.jenis = const Value.absent(),
    this.caraBayarId = const Value.absent(),
    this.nama = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.diterima = const Value.absent(),
    this.mdr = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelNotaBayarCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String notaId,
    required int urutan,
    required JenisBayar jenis,
    this.caraBayarId = const Value.absent(),
    required String nama,
    required int jumlah,
    this.diterima = const Value.absent(),
    this.mdr = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       notaId = Value(notaId),
       urutan = Value(urutan),
       jenis = Value(jenis),
       nama = Value(nama),
       jumlah = Value(jumlah);
  static Insertable<NotaBayar> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? notaId,
    Expression<int>? urutan,
    Expression<String>? jenis,
    Expression<String>? caraBayarId,
    Expression<String>? nama,
    Expression<int>? jumlah,
    Expression<int>? diterima,
    Expression<int>? mdr,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (notaId != null) 'nota_id': notaId,
      if (urutan != null) 'urutan': urutan,
      if (jenis != null) 'jenis': jenis,
      if (caraBayarId != null) 'cara_bayar_id': caraBayarId,
      if (nama != null) 'nama': nama,
      if (jumlah != null) 'jumlah': jumlah,
      if (diterima != null) 'diterima': diterima,
      if (mdr != null) 'mdr': mdr,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelNotaBayarCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? notaId,
    Value<int>? urutan,
    Value<JenisBayar>? jenis,
    Value<String?>? caraBayarId,
    Value<String>? nama,
    Value<int>? jumlah,
    Value<int?>? diterima,
    Value<int>? mdr,
    Value<int>? rowid,
  }) {
    return TabelNotaBayarCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      notaId: notaId ?? this.notaId,
      urutan: urutan ?? this.urutan,
      jenis: jenis ?? this.jenis,
      caraBayarId: caraBayarId ?? this.caraBayarId,
      nama: nama ?? this.nama,
      jumlah: jumlah ?? this.jumlah,
      diterima: diterima ?? this.diterima,
      mdr: mdr ?? this.mdr,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaBayarTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (notaId.present) {
      map['nota_id'] = Variable<String>(notaId.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelNotaBayarTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (caraBayarId.present) {
      map['cara_bayar_id'] = Variable<String>(caraBayarId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (diterima.present) {
      map['diterima'] = Variable<int>(diterima.value);
    }
    if (mdr.present) {
      map['mdr'] = Variable<int>(mdr.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelNotaBayarCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaId: $notaId, ')
          ..write('urutan: $urutan, ')
          ..write('jenis: $jenis, ')
          ..write('caraBayarId: $caraBayarId, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah, ')
          ..write('diterima: $diterima, ')
          ..write('mdr: $mdr, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelNotaBiayaTable extends TabelNotaBiaya
    with TableInfo<$TabelNotaBiayaTable, NotaBiaya> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelNotaBiayaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelNotaBiayaTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _notaIdMeta = const VerificationMeta('notaId');
  @override
  late final GeneratedColumn<String> notaId = GeneratedColumn<String>(
    'nota_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id) DEFERRABLE INITIALLY DEFERRED',
    ),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaId,
    urutan,
    nama,
    jumlah,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nota_biaya';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotaBiaya> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nota_id')) {
      context.handle(
        _notaIdMeta,
        notaId.isAcceptableOrUnknown(data['nota_id']!, _notaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_notaIdMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {notaId, urutan},
  ];
  @override
  NotaBiaya map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotaBiaya(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelNotaBiayaTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      notaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_id'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
    );
  }

  @override
  $TabelNotaBiayaTable createAlias(String alias) {
    return $TabelNotaBiayaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class NotaBiaya extends DataClass implements Insertable<NotaBiaya> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String notaId;
  final int urutan;
  final String nama;
  final int jumlah;
  const NotaBiaya({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.notaId,
    required this.urutan,
    required this.nama,
    required this.jumlah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaBiayaTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nota_id'] = Variable<String>(notaId);
    map['urutan'] = Variable<int>(urutan);
    map['nama'] = Variable<String>(nama);
    map['jumlah'] = Variable<int>(jumlah);
    return map;
  }

  TabelNotaBiayaCompanion toCompanion(bool nullToAbsent) {
    return TabelNotaBiayaCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      notaId: Value(notaId),
      urutan: Value(urutan),
      nama: Value(nama),
      jumlah: Value(jumlah),
    );
  }

  factory NotaBiaya.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotaBiaya(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      notaId: serializer.fromJson<String>(json['notaId']),
      urutan: serializer.fromJson<int>(json['urutan']),
      nama: serializer.fromJson<String>(json['nama']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'notaId': serializer.toJson<String>(notaId),
      'urutan': serializer.toJson<int>(urutan),
      'nama': serializer.toJson<String>(nama),
      'jumlah': serializer.toJson<int>(jumlah),
    };
  }

  NotaBiaya copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? notaId,
    int? urutan,
    String? nama,
    int? jumlah,
  }) => NotaBiaya(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    notaId: notaId ?? this.notaId,
    urutan: urutan ?? this.urutan,
    nama: nama ?? this.nama,
    jumlah: jumlah ?? this.jumlah,
  );
  NotaBiaya copyWithCompanion(TabelNotaBiayaCompanion data) {
    return NotaBiaya(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      notaId: data.notaId.present ? data.notaId.value : this.notaId,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      nama: data.nama.present ? data.nama.value : this.nama,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotaBiaya(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaId: $notaId, ')
          ..write('urutan: $urutan, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    notaId,
    urutan,
    nama,
    jumlah,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotaBiaya &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.notaId == this.notaId &&
          other.urutan == this.urutan &&
          other.nama == this.nama &&
          other.jumlah == this.jumlah);
}

class TabelNotaBiayaCompanion extends UpdateCompanion<NotaBiaya> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> notaId;
  final Value<int> urutan;
  final Value<String> nama;
  final Value<int> jumlah;
  final Value<int> rowid;
  const TabelNotaBiayaCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.notaId = const Value.absent(),
    this.urutan = const Value.absent(),
    this.nama = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelNotaBiayaCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String notaId,
    required int urutan,
    required String nama,
    required int jumlah,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       notaId = Value(notaId),
       urutan = Value(urutan),
       nama = Value(nama),
       jumlah = Value(jumlah);
  static Insertable<NotaBiaya> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? notaId,
    Expression<int>? urutan,
    Expression<String>? nama,
    Expression<int>? jumlah,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (notaId != null) 'nota_id': notaId,
      if (urutan != null) 'urutan': urutan,
      if (nama != null) 'nama': nama,
      if (jumlah != null) 'jumlah': jumlah,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelNotaBiayaCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? notaId,
    Value<int>? urutan,
    Value<String>? nama,
    Value<int>? jumlah,
    Value<int>? rowid,
  }) {
    return TabelNotaBiayaCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      notaId: notaId ?? this.notaId,
      urutan: urutan ?? this.urutan,
      nama: nama ?? this.nama,
      jumlah: jumlah ?? this.jumlah,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelNotaBiayaTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (notaId.present) {
      map['nota_id'] = Variable<String>(notaId.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelNotaBiayaCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('notaId: $notaId, ')
          ..write('urutan: $urutan, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelKasbonCatatanTable extends TabelKasbonCatatan
    with TableInfo<$TabelKasbonCatatanTable, KasbonCatatan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelKasbonCatatanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelKasbonCatatanTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _pelangganIdMeta = const VerificationMeta(
    'pelangganId',
  );
  @override
  late final GeneratedColumn<String> pelangganId = GeneratedColumn<String>(
    'pelanggan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pelanggan (id)',
    ),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notaIdMeta = const VerificationMeta('notaId');
  @override
  late final GeneratedColumn<String> notaId = GeneratedColumn<String>(
    'nota_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id)',
    ),
  );
  static const VerificationMeta _notaReturIdMeta = const VerificationMeta(
    'notaReturId',
  );
  @override
  late final GeneratedColumn<String> notaReturId = GeneratedColumn<String>(
    'nota_retur_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id)',
    ),
  );
  static const VerificationMeta _jatuhTempoMeta = const VerificationMeta(
    'jatuhTempo',
  );
  @override
  late final GeneratedColumn<String> jatuhTempo = GeneratedColumn<String>(
    'jatuh_tempo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    pelangganId,
    jumlah,
    notaId,
    notaReturId,
    jatuhTempo,
    keterangan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kasbon_catatan';
  @override
  VerificationContext validateIntegrity(
    Insertable<KasbonCatatan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('pelanggan_id')) {
      context.handle(
        _pelangganIdMeta,
        pelangganId.isAcceptableOrUnknown(
          data['pelanggan_id']!,
          _pelangganIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pelangganIdMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('nota_id')) {
      context.handle(
        _notaIdMeta,
        notaId.isAcceptableOrUnknown(data['nota_id']!, _notaIdMeta),
      );
    }
    if (data.containsKey('nota_retur_id')) {
      context.handle(
        _notaReturIdMeta,
        notaReturId.isAcceptableOrUnknown(
          data['nota_retur_id']!,
          _notaReturIdMeta,
        ),
      );
    }
    if (data.containsKey('jatuh_tempo')) {
      context.handle(
        _jatuhTempoMeta,
        jatuhTempo.isAcceptableOrUnknown(data['jatuh_tempo']!, _jatuhTempoMeta),
      );
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KasbonCatatan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KasbonCatatan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelKasbonCatatanTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      pelangganId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pelanggan_id'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      notaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_id'],
      ),
      notaReturId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_retur_id'],
      ),
      jatuhTempo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jatuh_tempo'],
      ),
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
    );
  }

  @override
  $TabelKasbonCatatanTable createAlias(String alias) {
    return $TabelKasbonCatatanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class KasbonCatatan extends DataClass implements Insertable<KasbonCatatan> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String perangkatId;
  final String stafId;
  final String pelangganId;

  /// Rupiah. Plus berarti kasbon bertambah.
  final int jumlah;

  /// Nota yang dikasbonkan.
  final String? notaId;

  /// Nota batal atau retur yang mengurangi kasbon [notaId].
  final String? notaReturId;

  /// Tanggal saja, YYYY-MM-DD. Kosong berarti tanpa batas.
  final String? jatuhTempo;
  final String? keterangan;
  const KasbonCatatan({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    required this.stafId,
    required this.pelangganId,
    required this.jumlah,
    this.notaId,
    this.notaReturId,
    this.jatuhTempo,
    this.keterangan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelKasbonCatatanTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['staf_id'] = Variable<String>(stafId);
    map['pelanggan_id'] = Variable<String>(pelangganId);
    map['jumlah'] = Variable<int>(jumlah);
    if (!nullToAbsent || notaId != null) {
      map['nota_id'] = Variable<String>(notaId);
    }
    if (!nullToAbsent || notaReturId != null) {
      map['nota_retur_id'] = Variable<String>(notaReturId);
    }
    if (!nullToAbsent || jatuhTempo != null) {
      map['jatuh_tempo'] = Variable<String>(jatuhTempo);
    }
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    return map;
  }

  TabelKasbonCatatanCompanion toCompanion(bool nullToAbsent) {
    return TabelKasbonCatatanCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      stafId: Value(stafId),
      pelangganId: Value(pelangganId),
      jumlah: Value(jumlah),
      notaId: notaId == null && nullToAbsent
          ? const Value.absent()
          : Value(notaId),
      notaReturId: notaReturId == null && nullToAbsent
          ? const Value.absent()
          : Value(notaReturId),
      jatuhTempo: jatuhTempo == null && nullToAbsent
          ? const Value.absent()
          : Value(jatuhTempo),
      keterangan: keterangan == null && nullToAbsent
          ? const Value.absent()
          : Value(keterangan),
    );
  }

  factory KasbonCatatan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KasbonCatatan(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      stafId: serializer.fromJson<String>(json['stafId']),
      pelangganId: serializer.fromJson<String>(json['pelangganId']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      notaId: serializer.fromJson<String?>(json['notaId']),
      notaReturId: serializer.fromJson<String?>(json['notaReturId']),
      jatuhTempo: serializer.fromJson<String?>(json['jatuhTempo']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'stafId': serializer.toJson<String>(stafId),
      'pelangganId': serializer.toJson<String>(pelangganId),
      'jumlah': serializer.toJson<int>(jumlah),
      'notaId': serializer.toJson<String?>(notaId),
      'notaReturId': serializer.toJson<String?>(notaReturId),
      'jatuhTempo': serializer.toJson<String?>(jatuhTempo),
      'keterangan': serializer.toJson<String?>(keterangan),
    };
  }

  KasbonCatatan copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    String? stafId,
    String? pelangganId,
    int? jumlah,
    Value<String?> notaId = const Value.absent(),
    Value<String?> notaReturId = const Value.absent(),
    Value<String?> jatuhTempo = const Value.absent(),
    Value<String?> keterangan = const Value.absent(),
  }) => KasbonCatatan(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    stafId: stafId ?? this.stafId,
    pelangganId: pelangganId ?? this.pelangganId,
    jumlah: jumlah ?? this.jumlah,
    notaId: notaId.present ? notaId.value : this.notaId,
    notaReturId: notaReturId.present ? notaReturId.value : this.notaReturId,
    jatuhTempo: jatuhTempo.present ? jatuhTempo.value : this.jatuhTempo,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
  );
  KasbonCatatan copyWithCompanion(TabelKasbonCatatanCompanion data) {
    return KasbonCatatan(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      pelangganId: data.pelangganId.present
          ? data.pelangganId.value
          : this.pelangganId,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      notaId: data.notaId.present ? data.notaId.value : this.notaId,
      notaReturId: data.notaReturId.present
          ? data.notaReturId.value
          : this.notaReturId,
      jatuhTempo: data.jatuhTempo.present
          ? data.jatuhTempo.value
          : this.jatuhTempo,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KasbonCatatan(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('jumlah: $jumlah, ')
          ..write('notaId: $notaId, ')
          ..write('notaReturId: $notaReturId, ')
          ..write('jatuhTempo: $jatuhTempo, ')
          ..write('keterangan: $keterangan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    pelangganId,
    jumlah,
    notaId,
    notaReturId,
    jatuhTempo,
    keterangan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KasbonCatatan &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.stafId == this.stafId &&
          other.pelangganId == this.pelangganId &&
          other.jumlah == this.jumlah &&
          other.notaId == this.notaId &&
          other.notaReturId == this.notaReturId &&
          other.jatuhTempo == this.jatuhTempo &&
          other.keterangan == this.keterangan);
}

class TabelKasbonCatatanCompanion extends UpdateCompanion<KasbonCatatan> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String> stafId;
  final Value<String> pelangganId;
  final Value<int> jumlah;
  final Value<String?> notaId;
  final Value<String?> notaReturId;
  final Value<String?> jatuhTempo;
  final Value<String?> keterangan;
  final Value<int> rowid;
  const TabelKasbonCatatanCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.notaId = const Value.absent(),
    this.notaReturId = const Value.absent(),
    this.jatuhTempo = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelKasbonCatatanCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    required String stafId,
    required String pelangganId,
    required int jumlah,
    this.notaId = const Value.absent(),
    this.notaReturId = const Value.absent(),
    this.jatuhTempo = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       stafId = Value(stafId),
       pelangganId = Value(pelangganId),
       jumlah = Value(jumlah);
  static Insertable<KasbonCatatan> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? stafId,
    Expression<String>? pelangganId,
    Expression<int>? jumlah,
    Expression<String>? notaId,
    Expression<String>? notaReturId,
    Expression<String>? jatuhTempo,
    Expression<String>? keterangan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (stafId != null) 'staf_id': stafId,
      if (pelangganId != null) 'pelanggan_id': pelangganId,
      if (jumlah != null) 'jumlah': jumlah,
      if (notaId != null) 'nota_id': notaId,
      if (notaReturId != null) 'nota_retur_id': notaReturId,
      if (jatuhTempo != null) 'jatuh_tempo': jatuhTempo,
      if (keterangan != null) 'keterangan': keterangan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelKasbonCatatanCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String>? stafId,
    Value<String>? pelangganId,
    Value<int>? jumlah,
    Value<String?>? notaId,
    Value<String?>? notaReturId,
    Value<String?>? jatuhTempo,
    Value<String?>? keterangan,
    Value<int>? rowid,
  }) {
    return TabelKasbonCatatanCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      stafId: stafId ?? this.stafId,
      pelangganId: pelangganId ?? this.pelangganId,
      jumlah: jumlah ?? this.jumlah,
      notaId: notaId ?? this.notaId,
      notaReturId: notaReturId ?? this.notaReturId,
      jatuhTempo: jatuhTempo ?? this.jatuhTempo,
      keterangan: keterangan ?? this.keterangan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelKasbonCatatanTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (pelangganId.present) {
      map['pelanggan_id'] = Variable<String>(pelangganId.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (notaId.present) {
      map['nota_id'] = Variable<String>(notaId.value);
    }
    if (notaReturId.present) {
      map['nota_retur_id'] = Variable<String>(notaReturId.value);
    }
    if (jatuhTempo.present) {
      map['jatuh_tempo'] = Variable<String>(jatuhTempo.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelKasbonCatatanCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('jumlah: $jumlah, ')
          ..write('notaId: $notaId, ')
          ..write('notaReturId: $notaReturId, ')
          ..write('jatuhTempo: $jatuhTempo, ')
          ..write('keterangan: $keterangan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelShiftKasTable extends TabelShiftKas
    with TableInfo<$TabelShiftKasTable, ShiftKas> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelShiftKasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelShiftKasTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _shiftIdMeta = const VerificationMeta(
    'shiftId',
  );
  @override
  late final GeneratedColumn<String> shiftId = GeneratedColumn<String>(
    'shift_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES shift (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisKas, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JenisKas>($TabelShiftKasTable.$converterjenis);
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saldoMeta = const VerificationMeta('saldo');
  @override
  late final GeneratedColumn<int> saldo = GeneratedColumn<int>(
    'saldo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _keteranganMeta = const VerificationMeta(
    'keterangan',
  );
  @override
  late final GeneratedColumn<String> keterangan = GeneratedColumn<String>(
    'keterangan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notaIdMeta = const VerificationMeta('notaId');
  @override
  late final GeneratedColumn<String> notaId = GeneratedColumn<String>(
    'nota_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    shiftId,
    stafId,
    jenis,
    jumlah,
    saldo,
    keterangan,
    notaId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'shift_kas';
  @override
  VerificationContext validateIntegrity(
    Insertable<ShiftKas> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('shift_id')) {
      context.handle(
        _shiftIdMeta,
        shiftId.isAcceptableOrUnknown(data['shift_id']!, _shiftIdMeta),
      );
    } else if (isInserting) {
      context.missing(_shiftIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('saldo')) {
      context.handle(
        _saldoMeta,
        saldo.isAcceptableOrUnknown(data['saldo']!, _saldoMeta),
      );
    } else if (isInserting) {
      context.missing(_saldoMeta);
    }
    if (data.containsKey('keterangan')) {
      context.handle(
        _keteranganMeta,
        keterangan.isAcceptableOrUnknown(data['keterangan']!, _keteranganMeta),
      );
    }
    if (data.containsKey('nota_id')) {
      context.handle(
        _notaIdMeta,
        notaId.isAcceptableOrUnknown(data['nota_id']!, _notaIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ShiftKas map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ShiftKas(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelShiftKasTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      shiftId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shift_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      jenis: $TabelShiftKasTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      saldo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saldo'],
      )!,
      keterangan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}keterangan'],
      ),
      notaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_id'],
      ),
    );
  }

  @override
  $TabelShiftKasTable createAlias(String alias) {
    return $TabelShiftKasTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<JenisKas, String> $converterjenis = const PengubahKode(
    JenisKas.values,
    cadangan: JenisKas.kasMasuk,
  );
  @override
  bool get isStrict => true;
}

class ShiftKas extends DataClass implements Insertable<ShiftKas> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String shiftId;
  final String stafId;

  /// Hanya untuk ditampilkan. Arah uangnya dibaca dari [jumlah].
  final JenisKas jenis;

  /// Rupiah. Plus berarti masuk laci.
  final int jumlah;

  /// Isi laci setelah gerakan ini. Dicocokkan di `aturan.drift`.
  final int saldo;
  final String? keterangan;
  final String? notaId;
  const ShiftKas({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.shiftId,
    required this.stafId,
    required this.jenis,
    required this.jumlah,
    required this.saldo,
    this.keterangan,
    this.notaId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelShiftKasTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['shift_id'] = Variable<String>(shiftId);
    map['staf_id'] = Variable<String>(stafId);
    {
      map['jenis'] = Variable<String>(
        $TabelShiftKasTable.$converterjenis.toSql(jenis),
      );
    }
    map['jumlah'] = Variable<int>(jumlah);
    map['saldo'] = Variable<int>(saldo);
    if (!nullToAbsent || keterangan != null) {
      map['keterangan'] = Variable<String>(keterangan);
    }
    if (!nullToAbsent || notaId != null) {
      map['nota_id'] = Variable<String>(notaId);
    }
    return map;
  }

  TabelShiftKasCompanion toCompanion(bool nullToAbsent) {
    return TabelShiftKasCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      shiftId: Value(shiftId),
      stafId: Value(stafId),
      jenis: Value(jenis),
      jumlah: Value(jumlah),
      saldo: Value(saldo),
      keterangan: keterangan == null && nullToAbsent
          ? const Value.absent()
          : Value(keterangan),
      notaId: notaId == null && nullToAbsent
          ? const Value.absent()
          : Value(notaId),
    );
  }

  factory ShiftKas.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ShiftKas(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      shiftId: serializer.fromJson<String>(json['shiftId']),
      stafId: serializer.fromJson<String>(json['stafId']),
      jenis: serializer.fromJson<JenisKas>(json['jenis']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      saldo: serializer.fromJson<int>(json['saldo']),
      keterangan: serializer.fromJson<String?>(json['keterangan']),
      notaId: serializer.fromJson<String?>(json['notaId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'shiftId': serializer.toJson<String>(shiftId),
      'stafId': serializer.toJson<String>(stafId),
      'jenis': serializer.toJson<JenisKas>(jenis),
      'jumlah': serializer.toJson<int>(jumlah),
      'saldo': serializer.toJson<int>(saldo),
      'keterangan': serializer.toJson<String?>(keterangan),
      'notaId': serializer.toJson<String?>(notaId),
    };
  }

  ShiftKas copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? shiftId,
    String? stafId,
    JenisKas? jenis,
    int? jumlah,
    int? saldo,
    Value<String?> keterangan = const Value.absent(),
    Value<String?> notaId = const Value.absent(),
  }) => ShiftKas(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    shiftId: shiftId ?? this.shiftId,
    stafId: stafId ?? this.stafId,
    jenis: jenis ?? this.jenis,
    jumlah: jumlah ?? this.jumlah,
    saldo: saldo ?? this.saldo,
    keterangan: keterangan.present ? keterangan.value : this.keterangan,
    notaId: notaId.present ? notaId.value : this.notaId,
  );
  ShiftKas copyWithCompanion(TabelShiftKasCompanion data) {
    return ShiftKas(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      shiftId: data.shiftId.present ? data.shiftId.value : this.shiftId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      saldo: data.saldo.present ? data.saldo.value : this.saldo,
      keterangan: data.keterangan.present
          ? data.keterangan.value
          : this.keterangan,
      notaId: data.notaId.present ? data.notaId.value : this.notaId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ShiftKas(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('shiftId: $shiftId, ')
          ..write('stafId: $stafId, ')
          ..write('jenis: $jenis, ')
          ..write('jumlah: $jumlah, ')
          ..write('saldo: $saldo, ')
          ..write('keterangan: $keterangan, ')
          ..write('notaId: $notaId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    shiftId,
    stafId,
    jenis,
    jumlah,
    saldo,
    keterangan,
    notaId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ShiftKas &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.shiftId == this.shiftId &&
          other.stafId == this.stafId &&
          other.jenis == this.jenis &&
          other.jumlah == this.jumlah &&
          other.saldo == this.saldo &&
          other.keterangan == this.keterangan &&
          other.notaId == this.notaId);
}

class TabelShiftKasCompanion extends UpdateCompanion<ShiftKas> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> shiftId;
  final Value<String> stafId;
  final Value<JenisKas> jenis;
  final Value<int> jumlah;
  final Value<int> saldo;
  final Value<String?> keterangan;
  final Value<String?> notaId;
  final Value<int> rowid;
  const TabelShiftKasCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.shiftId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.jenis = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.saldo = const Value.absent(),
    this.keterangan = const Value.absent(),
    this.notaId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelShiftKasCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String shiftId,
    required String stafId,
    required JenisKas jenis,
    required int jumlah,
    required int saldo,
    this.keterangan = const Value.absent(),
    this.notaId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       shiftId = Value(shiftId),
       stafId = Value(stafId),
       jenis = Value(jenis),
       jumlah = Value(jumlah),
       saldo = Value(saldo);
  static Insertable<ShiftKas> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? shiftId,
    Expression<String>? stafId,
    Expression<String>? jenis,
    Expression<int>? jumlah,
    Expression<int>? saldo,
    Expression<String>? keterangan,
    Expression<String>? notaId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (shiftId != null) 'shift_id': shiftId,
      if (stafId != null) 'staf_id': stafId,
      if (jenis != null) 'jenis': jenis,
      if (jumlah != null) 'jumlah': jumlah,
      if (saldo != null) 'saldo': saldo,
      if (keterangan != null) 'keterangan': keterangan,
      if (notaId != null) 'nota_id': notaId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelShiftKasCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? shiftId,
    Value<String>? stafId,
    Value<JenisKas>? jenis,
    Value<int>? jumlah,
    Value<int>? saldo,
    Value<String?>? keterangan,
    Value<String?>? notaId,
    Value<int>? rowid,
  }) {
    return TabelShiftKasCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      shiftId: shiftId ?? this.shiftId,
      stafId: stafId ?? this.stafId,
      jenis: jenis ?? this.jenis,
      jumlah: jumlah ?? this.jumlah,
      saldo: saldo ?? this.saldo,
      keterangan: keterangan ?? this.keterangan,
      notaId: notaId ?? this.notaId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelShiftKasTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (shiftId.present) {
      map['shift_id'] = Variable<String>(shiftId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelShiftKasTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (saldo.present) {
      map['saldo'] = Variable<int>(saldo.value);
    }
    if (keterangan.present) {
      map['keterangan'] = Variable<String>(keterangan.value);
    }
    if (notaId.present) {
      map['nota_id'] = Variable<String>(notaId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelShiftKasCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('shiftId: $shiftId, ')
          ..write('stafId: $stafId, ')
          ..write('jenis: $jenis, ')
          ..write('jumlah: $jumlah, ')
          ..write('saldo: $saldo, ')
          ..write('keterangan: $keterangan, ')
          ..write('notaId: $notaId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPrinterTable extends TabelPrinter
    with TableInfo<$TabelPrinterTable, Printer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPrinterTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPrinterTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPrinterTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelPrinterTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Sambungan, String> sambungan =
      GeneratedColumn<String>(
        'sambungan',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Sambungan>($TabelPrinterTable.$convertersambungan);
  static const VerificationMeta _alamatMeta = const VerificationMeta('alamat');
  @override
  late final GeneratedColumn<String> alamat = GeneratedColumn<String>(
    'alamat',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lebarKertasMeta = const VerificationMeta(
    'lebarKertas',
  );
  @override
  late final GeneratedColumn<int> lebarKertas = GeneratedColumn<int>(
    'lebar_kertas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(58),
  );
  static const VerificationMeta _hurufPerBarisMeta = const VerificationMeta(
    'hurufPerBaris',
  );
  @override
  late final GeneratedColumn<int> hurufPerBaris = GeneratedColumn<int>(
    'huruf_per_baris',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(32),
  );
  static const VerificationMeta _barisKosongMeta = const VerificationMeta(
    'barisKosong',
  );
  @override
  late final GeneratedColumn<int> barisKosong = GeneratedColumn<int>(
    'baris_kosong',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _lembarMeta = const VerificationMeta('lembar');
  @override
  late final GeneratedColumn<int> lembar = GeneratedColumn<int>(
    'lembar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _utamaMeta = const VerificationMeta('utama');
  @override
  late final GeneratedColumn<bool> utama = GeneratedColumn<bool>(
    'utama',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("utama" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cetakOtomatisMeta = const VerificationMeta(
    'cetakOtomatis',
  );
  @override
  late final GeneratedColumn<bool> cetakOtomatis = GeneratedColumn<bool>(
    'cetak_otomatis',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("cetak_otomatis" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _strukPembeliMeta = const VerificationMeta(
    'strukPembeli',
  );
  @override
  late final GeneratedColumn<bool> strukPembeli = GeneratedColumn<bool>(
    'struk_pembeli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("struk_pembeli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _strukDapurMeta = const VerificationMeta(
    'strukDapur',
  );
  @override
  late final GeneratedColumn<bool> strukDapur = GeneratedColumn<bool>(
    'struk_dapur',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("struk_dapur" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    perangkatId,
    nama,
    sambungan,
    alamat,
    lebarKertas,
    hurufPerBaris,
    barisKosong,
    lembar,
    utama,
    cetakOtomatis,
    strukPembeli,
    strukDapur,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'printer';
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
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('alamat')) {
      context.handle(
        _alamatMeta,
        alamat.isAcceptableOrUnknown(data['alamat']!, _alamatMeta),
      );
    } else if (isInserting) {
      context.missing(_alamatMeta);
    }
    if (data.containsKey('lebar_kertas')) {
      context.handle(
        _lebarKertasMeta,
        lebarKertas.isAcceptableOrUnknown(
          data['lebar_kertas']!,
          _lebarKertasMeta,
        ),
      );
    }
    if (data.containsKey('huruf_per_baris')) {
      context.handle(
        _hurufPerBarisMeta,
        hurufPerBaris.isAcceptableOrUnknown(
          data['huruf_per_baris']!,
          _hurufPerBarisMeta,
        ),
      );
    }
    if (data.containsKey('baris_kosong')) {
      context.handle(
        _barisKosongMeta,
        barisKosong.isAcceptableOrUnknown(
          data['baris_kosong']!,
          _barisKosongMeta,
        ),
      );
    }
    if (data.containsKey('lembar')) {
      context.handle(
        _lembarMeta,
        lembar.isAcceptableOrUnknown(data['lembar']!, _lembarMeta),
      );
    }
    if (data.containsKey('utama')) {
      context.handle(
        _utamaMeta,
        utama.isAcceptableOrUnknown(data['utama']!, _utamaMeta),
      );
    }
    if (data.containsKey('cetak_otomatis')) {
      context.handle(
        _cetakOtomatisMeta,
        cetakOtomatis.isAcceptableOrUnknown(
          data['cetak_otomatis']!,
          _cetakOtomatisMeta,
        ),
      );
    }
    if (data.containsKey('struk_pembeli')) {
      context.handle(
        _strukPembeliMeta,
        strukPembeli.isAcceptableOrUnknown(
          data['struk_pembeli']!,
          _strukPembeliMeta,
        ),
      );
    }
    if (data.containsKey('struk_dapur')) {
      context.handle(
        _strukDapurMeta,
        strukDapur.isAcceptableOrUnknown(data['struk_dapur']!, _strukDapurMeta),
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
      dibuatPada: $TabelPrinterTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPrinterTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPrinterTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      sambungan: $TabelPrinterTable.$convertersambungan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sambungan'],
        )!,
      ),
      alamat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alamat'],
      )!,
      lebarKertas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lebar_kertas'],
      )!,
      hurufPerBaris: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}huruf_per_baris'],
      )!,
      barisKosong: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}baris_kosong'],
      )!,
      lembar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lembar'],
      )!,
      utama: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}utama'],
      )!,
      cetakOtomatis: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}cetak_otomatis'],
      )!,
      strukPembeli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}struk_pembeli'],
      )!,
      strukDapur: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}struk_dapur'],
      )!,
    );
  }

  @override
  $TabelPrinterTable createAlias(String alias) {
    return $TabelPrinterTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<Sambungan, String> $convertersambungan =
      const PengubahKode(Sambungan.values, cadangan: Sambungan.jaringan);
  @override
  bool get isStrict => true;
}

class Printer extends DataClass implements Insertable<Printer> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final String perangkatId;
  final String nama;
  final Sambungan sambungan;

  /// Alamat Bluetooth, USB, atau IP, sesuai [sambungan].
  final String alamat;
  final int lebarKertas;
  final int hurufPerBaris;
  final int barisKosong;
  final int lembar;
  final bool utama;
  final bool cetakOtomatis;
  final bool strukPembeli;
  final bool strukDapur;
  const Printer({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    required this.nama,
    required this.sambungan,
    required this.alamat,
    required this.lebarKertas,
    required this.hurufPerBaris,
    required this.barisKosong,
    required this.lembar,
    required this.utama,
    required this.cetakOtomatis,
    required this.strukPembeli,
    required this.strukDapur,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPrinterTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPrinterTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPrinterTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['nama'] = Variable<String>(nama);
    {
      map['sambungan'] = Variable<String>(
        $TabelPrinterTable.$convertersambungan.toSql(sambungan),
      );
    }
    map['alamat'] = Variable<String>(alamat);
    map['lebar_kertas'] = Variable<int>(lebarKertas);
    map['huruf_per_baris'] = Variable<int>(hurufPerBaris);
    map['baris_kosong'] = Variable<int>(barisKosong);
    map['lembar'] = Variable<int>(lembar);
    map['utama'] = Variable<bool>(utama);
    map['cetak_otomatis'] = Variable<bool>(cetakOtomatis);
    map['struk_pembeli'] = Variable<bool>(strukPembeli);
    map['struk_dapur'] = Variable<bool>(strukDapur);
    return map;
  }

  TabelPrinterCompanion toCompanion(bool nullToAbsent) {
    return TabelPrinterCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      nama: Value(nama),
      sambungan: Value(sambungan),
      alamat: Value(alamat),
      lebarKertas: Value(lebarKertas),
      hurufPerBaris: Value(hurufPerBaris),
      barisKosong: Value(barisKosong),
      lembar: Value(lembar),
      utama: Value(utama),
      cetakOtomatis: Value(cetakOtomatis),
      strukPembeli: Value(strukPembeli),
      strukDapur: Value(strukDapur),
    );
  }

  factory Printer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Printer(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      nama: serializer.fromJson<String>(json['nama']),
      sambungan: serializer.fromJson<Sambungan>(json['sambungan']),
      alamat: serializer.fromJson<String>(json['alamat']),
      lebarKertas: serializer.fromJson<int>(json['lebarKertas']),
      hurufPerBaris: serializer.fromJson<int>(json['hurufPerBaris']),
      barisKosong: serializer.fromJson<int>(json['barisKosong']),
      lembar: serializer.fromJson<int>(json['lembar']),
      utama: serializer.fromJson<bool>(json['utama']),
      cetakOtomatis: serializer.fromJson<bool>(json['cetakOtomatis']),
      strukPembeli: serializer.fromJson<bool>(json['strukPembeli']),
      strukDapur: serializer.fromJson<bool>(json['strukDapur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'nama': serializer.toJson<String>(nama),
      'sambungan': serializer.toJson<Sambungan>(sambungan),
      'alamat': serializer.toJson<String>(alamat),
      'lebarKertas': serializer.toJson<int>(lebarKertas),
      'hurufPerBaris': serializer.toJson<int>(hurufPerBaris),
      'barisKosong': serializer.toJson<int>(barisKosong),
      'lembar': serializer.toJson<int>(lembar),
      'utama': serializer.toJson<bool>(utama),
      'cetakOtomatis': serializer.toJson<bool>(cetakOtomatis),
      'strukPembeli': serializer.toJson<bool>(strukPembeli),
      'strukDapur': serializer.toJson<bool>(strukDapur),
    };
  }

  Printer copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    String? nama,
    Sambungan? sambungan,
    String? alamat,
    int? lebarKertas,
    int? hurufPerBaris,
    int? barisKosong,
    int? lembar,
    bool? utama,
    bool? cetakOtomatis,
    bool? strukPembeli,
    bool? strukDapur,
  }) => Printer(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    nama: nama ?? this.nama,
    sambungan: sambungan ?? this.sambungan,
    alamat: alamat ?? this.alamat,
    lebarKertas: lebarKertas ?? this.lebarKertas,
    hurufPerBaris: hurufPerBaris ?? this.hurufPerBaris,
    barisKosong: barisKosong ?? this.barisKosong,
    lembar: lembar ?? this.lembar,
    utama: utama ?? this.utama,
    cetakOtomatis: cetakOtomatis ?? this.cetakOtomatis,
    strukPembeli: strukPembeli ?? this.strukPembeli,
    strukDapur: strukDapur ?? this.strukDapur,
  );
  Printer copyWithCompanion(TabelPrinterCompanion data) {
    return Printer(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      nama: data.nama.present ? data.nama.value : this.nama,
      sambungan: data.sambungan.present ? data.sambungan.value : this.sambungan,
      alamat: data.alamat.present ? data.alamat.value : this.alamat,
      lebarKertas: data.lebarKertas.present
          ? data.lebarKertas.value
          : this.lebarKertas,
      hurufPerBaris: data.hurufPerBaris.present
          ? data.hurufPerBaris.value
          : this.hurufPerBaris,
      barisKosong: data.barisKosong.present
          ? data.barisKosong.value
          : this.barisKosong,
      lembar: data.lembar.present ? data.lembar.value : this.lembar,
      utama: data.utama.present ? data.utama.value : this.utama,
      cetakOtomatis: data.cetakOtomatis.present
          ? data.cetakOtomatis.value
          : this.cetakOtomatis,
      strukPembeli: data.strukPembeli.present
          ? data.strukPembeli.value
          : this.strukPembeli,
      strukDapur: data.strukDapur.present
          ? data.strukDapur.value
          : this.strukDapur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Printer(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('nama: $nama, ')
          ..write('sambungan: $sambungan, ')
          ..write('alamat: $alamat, ')
          ..write('lebarKertas: $lebarKertas, ')
          ..write('hurufPerBaris: $hurufPerBaris, ')
          ..write('barisKosong: $barisKosong, ')
          ..write('lembar: $lembar, ')
          ..write('utama: $utama, ')
          ..write('cetakOtomatis: $cetakOtomatis, ')
          ..write('strukPembeli: $strukPembeli, ')
          ..write('strukDapur: $strukDapur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    perangkatId,
    nama,
    sambungan,
    alamat,
    lebarKertas,
    hurufPerBaris,
    barisKosong,
    lembar,
    utama,
    cetakOtomatis,
    strukPembeli,
    strukDapur,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Printer &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.nama == this.nama &&
          other.sambungan == this.sambungan &&
          other.alamat == this.alamat &&
          other.lebarKertas == this.lebarKertas &&
          other.hurufPerBaris == this.hurufPerBaris &&
          other.barisKosong == this.barisKosong &&
          other.lembar == this.lembar &&
          other.utama == this.utama &&
          other.cetakOtomatis == this.cetakOtomatis &&
          other.strukPembeli == this.strukPembeli &&
          other.strukDapur == this.strukDapur);
}

class TabelPrinterCompanion extends UpdateCompanion<Printer> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String> nama;
  final Value<Sambungan> sambungan;
  final Value<String> alamat;
  final Value<int> lebarKertas;
  final Value<int> hurufPerBaris;
  final Value<int> barisKosong;
  final Value<int> lembar;
  final Value<bool> utama;
  final Value<bool> cetakOtomatis;
  final Value<bool> strukPembeli;
  final Value<bool> strukDapur;
  final Value<int> rowid;
  const TabelPrinterCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.nama = const Value.absent(),
    this.sambungan = const Value.absent(),
    this.alamat = const Value.absent(),
    this.lebarKertas = const Value.absent(),
    this.hurufPerBaris = const Value.absent(),
    this.barisKosong = const Value.absent(),
    this.lembar = const Value.absent(),
    this.utama = const Value.absent(),
    this.cetakOtomatis = const Value.absent(),
    this.strukPembeli = const Value.absent(),
    this.strukDapur = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPrinterCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    required String nama,
    required Sambungan sambungan,
    required String alamat,
    this.lebarKertas = const Value.absent(),
    this.hurufPerBaris = const Value.absent(),
    this.barisKosong = const Value.absent(),
    this.lembar = const Value.absent(),
    this.utama = const Value.absent(),
    this.cetakOtomatis = const Value.absent(),
    this.strukPembeli = const Value.absent(),
    this.strukDapur = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       nama = Value(nama),
       sambungan = Value(sambungan),
       alamat = Value(alamat);
  static Insertable<Printer> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? nama,
    Expression<String>? sambungan,
    Expression<String>? alamat,
    Expression<int>? lebarKertas,
    Expression<int>? hurufPerBaris,
    Expression<int>? barisKosong,
    Expression<int>? lembar,
    Expression<bool>? utama,
    Expression<bool>? cetakOtomatis,
    Expression<bool>? strukPembeli,
    Expression<bool>? strukDapur,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (nama != null) 'nama': nama,
      if (sambungan != null) 'sambungan': sambungan,
      if (alamat != null) 'alamat': alamat,
      if (lebarKertas != null) 'lebar_kertas': lebarKertas,
      if (hurufPerBaris != null) 'huruf_per_baris': hurufPerBaris,
      if (barisKosong != null) 'baris_kosong': barisKosong,
      if (lembar != null) 'lembar': lembar,
      if (utama != null) 'utama': utama,
      if (cetakOtomatis != null) 'cetak_otomatis': cetakOtomatis,
      if (strukPembeli != null) 'struk_pembeli': strukPembeli,
      if (strukDapur != null) 'struk_dapur': strukDapur,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPrinterCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String>? nama,
    Value<Sambungan>? sambungan,
    Value<String>? alamat,
    Value<int>? lebarKertas,
    Value<int>? hurufPerBaris,
    Value<int>? barisKosong,
    Value<int>? lembar,
    Value<bool>? utama,
    Value<bool>? cetakOtomatis,
    Value<bool>? strukPembeli,
    Value<bool>? strukDapur,
    Value<int>? rowid,
  }) {
    return TabelPrinterCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      nama: nama ?? this.nama,
      sambungan: sambungan ?? this.sambungan,
      alamat: alamat ?? this.alamat,
      lebarKertas: lebarKertas ?? this.lebarKertas,
      hurufPerBaris: hurufPerBaris ?? this.hurufPerBaris,
      barisKosong: barisKosong ?? this.barisKosong,
      lembar: lembar ?? this.lembar,
      utama: utama ?? this.utama,
      cetakOtomatis: cetakOtomatis ?? this.cetakOtomatis,
      strukPembeli: strukPembeli ?? this.strukPembeli,
      strukDapur: strukDapur ?? this.strukDapur,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPrinterTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPrinterTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPrinterTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (sambungan.present) {
      map['sambungan'] = Variable<String>(
        $TabelPrinterTable.$convertersambungan.toSql(sambungan.value),
      );
    }
    if (alamat.present) {
      map['alamat'] = Variable<String>(alamat.value);
    }
    if (lebarKertas.present) {
      map['lebar_kertas'] = Variable<int>(lebarKertas.value);
    }
    if (hurufPerBaris.present) {
      map['huruf_per_baris'] = Variable<int>(hurufPerBaris.value);
    }
    if (barisKosong.present) {
      map['baris_kosong'] = Variable<int>(barisKosong.value);
    }
    if (lembar.present) {
      map['lembar'] = Variable<int>(lembar.value);
    }
    if (utama.present) {
      map['utama'] = Variable<bool>(utama.value);
    }
    if (cetakOtomatis.present) {
      map['cetak_otomatis'] = Variable<bool>(cetakOtomatis.value);
    }
    if (strukPembeli.present) {
      map['struk_pembeli'] = Variable<bool>(strukPembeli.value);
    }
    if (strukDapur.present) {
      map['struk_dapur'] = Variable<bool>(strukDapur.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPrinterCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('nama: $nama, ')
          ..write('sambungan: $sambungan, ')
          ..write('alamat: $alamat, ')
          ..write('lebarKertas: $lebarKertas, ')
          ..write('hurufPerBaris: $hurufPerBaris, ')
          ..write('barisKosong: $barisKosong, ')
          ..write('lembar: $lembar, ')
          ..write('utama: $utama, ')
          ..write('cetakOtomatis: $cetakOtomatis, ')
          ..write('strukPembeli: $strukPembeli, ')
          ..write('strukDapur: $strukDapur, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelCetakStrukTable extends TabelCetakStruk
    with TableInfo<$TabelCetakStrukTable, CetakStruk> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelCetakStrukTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelCetakStrukTable.$converterdibuatPada);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _notaIdMeta = const VerificationMeta('notaId');
  @override
  late final GeneratedColumn<String> notaId = GeneratedColumn<String>(
    'nota_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES nota (id)',
    ),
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
      'REFERENCES printer (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<HasilCetak, String> hasil =
      GeneratedColumn<String>(
        'hasil',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<HasilCetak>($TabelCetakStrukTable.$converterhasil);
  @override
  late final GeneratedColumnWithTypeConverter<SebabGagalCetak?, String> sebab =
      GeneratedColumn<String>(
        'sebab',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<SebabGagalCetak?>($TabelCetakStrukTable.$convertersebabn);
  static const VerificationMeta _lembarMeta = const VerificationMeta('lembar');
  @override
  late final GeneratedColumn<int> lembar = GeneratedColumn<int>(
    'lembar',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    notaId,
    printerId,
    hasil,
    sebab,
    lembar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cetak_struk';
  @override
  VerificationContext validateIntegrity(
    Insertable<CetakStruk> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('nota_id')) {
      context.handle(
        _notaIdMeta,
        notaId.isAcceptableOrUnknown(data['nota_id']!, _notaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_notaIdMeta);
    }
    if (data.containsKey('printer_id')) {
      context.handle(
        _printerIdMeta,
        printerId.isAcceptableOrUnknown(data['printer_id']!, _printerIdMeta),
      );
    }
    if (data.containsKey('lembar')) {
      context.handle(
        _lembarMeta,
        lembar.isAcceptableOrUnknown(data['lembar']!, _lembarMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CetakStruk map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CetakStruk(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelCetakStrukTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      notaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota_id'],
      )!,
      printerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}printer_id'],
      ),
      hasil: $TabelCetakStrukTable.$converterhasil.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}hasil'],
        )!,
      ),
      sebab: $TabelCetakStrukTable.$convertersebabn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sebab'],
        ),
      ),
      lembar: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lembar'],
      )!,
    );
  }

  @override
  $TabelCetakStrukTable createAlias(String alias) {
    return $TabelCetakStrukTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<HasilCetak, String> $converterhasil = const PengubahKode(
    HasilCetak.values,
    cadangan: HasilCetak.gagal,
  );
  static TypeConverter<SebabGagalCetak, String> $convertersebab =
      const PengubahKode(
        SebabGagalCetak.values,
        cadangan: SebabGagalCetak.lain,
      );
  static TypeConverter<SebabGagalCetak?, String?> $convertersebabn =
      NullAwareTypeConverter.wrap($convertersebab);
  @override
  bool get isStrict => true;
}

class CetakStruk extends DataClass implements Insertable<CetakStruk> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String perangkatId;
  final String stafId;
  final String notaId;
  final String? printerId;
  final HasilCetak hasil;
  final SebabGagalCetak? sebab;
  final int lembar;
  const CetakStruk({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    required this.stafId,
    required this.notaId,
    this.printerId,
    required this.hasil,
    this.sebab,
    required this.lembar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelCetakStrukTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    map['staf_id'] = Variable<String>(stafId);
    map['nota_id'] = Variable<String>(notaId);
    if (!nullToAbsent || printerId != null) {
      map['printer_id'] = Variable<String>(printerId);
    }
    {
      map['hasil'] = Variable<String>(
        $TabelCetakStrukTable.$converterhasil.toSql(hasil),
      );
    }
    if (!nullToAbsent || sebab != null) {
      map['sebab'] = Variable<String>(
        $TabelCetakStrukTable.$convertersebabn.toSql(sebab),
      );
    }
    map['lembar'] = Variable<int>(lembar);
    return map;
  }

  TabelCetakStrukCompanion toCompanion(bool nullToAbsent) {
    return TabelCetakStrukCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      stafId: Value(stafId),
      notaId: Value(notaId),
      printerId: printerId == null && nullToAbsent
          ? const Value.absent()
          : Value(printerId),
      hasil: Value(hasil),
      sebab: sebab == null && nullToAbsent
          ? const Value.absent()
          : Value(sebab),
      lembar: Value(lembar),
    );
  }

  factory CetakStruk.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CetakStruk(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      stafId: serializer.fromJson<String>(json['stafId']),
      notaId: serializer.fromJson<String>(json['notaId']),
      printerId: serializer.fromJson<String?>(json['printerId']),
      hasil: serializer.fromJson<HasilCetak>(json['hasil']),
      sebab: serializer.fromJson<SebabGagalCetak?>(json['sebab']),
      lembar: serializer.fromJson<int>(json['lembar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'stafId': serializer.toJson<String>(stafId),
      'notaId': serializer.toJson<String>(notaId),
      'printerId': serializer.toJson<String?>(printerId),
      'hasil': serializer.toJson<HasilCetak>(hasil),
      'sebab': serializer.toJson<SebabGagalCetak?>(sebab),
      'lembar': serializer.toJson<int>(lembar),
    };
  }

  CetakStruk copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    String? stafId,
    String? notaId,
    Value<String?> printerId = const Value.absent(),
    HasilCetak? hasil,
    Value<SebabGagalCetak?> sebab = const Value.absent(),
    int? lembar,
  }) => CetakStruk(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    stafId: stafId ?? this.stafId,
    notaId: notaId ?? this.notaId,
    printerId: printerId.present ? printerId.value : this.printerId,
    hasil: hasil ?? this.hasil,
    sebab: sebab.present ? sebab.value : this.sebab,
    lembar: lembar ?? this.lembar,
  );
  CetakStruk copyWithCompanion(TabelCetakStrukCompanion data) {
    return CetakStruk(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      notaId: data.notaId.present ? data.notaId.value : this.notaId,
      printerId: data.printerId.present ? data.printerId.value : this.printerId,
      hasil: data.hasil.present ? data.hasil.value : this.hasil,
      sebab: data.sebab.present ? data.sebab.value : this.sebab,
      lembar: data.lembar.present ? data.lembar.value : this.lembar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CetakStruk(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('notaId: $notaId, ')
          ..write('printerId: $printerId, ')
          ..write('hasil: $hasil, ')
          ..write('sebab: $sebab, ')
          ..write('lembar: $lembar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    notaId,
    printerId,
    hasil,
    sebab,
    lembar,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CetakStruk &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.stafId == this.stafId &&
          other.notaId == this.notaId &&
          other.printerId == this.printerId &&
          other.hasil == this.hasil &&
          other.sebab == this.sebab &&
          other.lembar == this.lembar);
}

class TabelCetakStrukCompanion extends UpdateCompanion<CetakStruk> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String> stafId;
  final Value<String> notaId;
  final Value<String?> printerId;
  final Value<HasilCetak> hasil;
  final Value<SebabGagalCetak?> sebab;
  final Value<int> lembar;
  final Value<int> rowid;
  const TabelCetakStrukCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.notaId = const Value.absent(),
    this.printerId = const Value.absent(),
    this.hasil = const Value.absent(),
    this.sebab = const Value.absent(),
    this.lembar = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelCetakStrukCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    required String stafId,
    required String notaId,
    this.printerId = const Value.absent(),
    required HasilCetak hasil,
    this.sebab = const Value.absent(),
    this.lembar = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       stafId = Value(stafId),
       notaId = Value(notaId),
       hasil = Value(hasil);
  static Insertable<CetakStruk> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? stafId,
    Expression<String>? notaId,
    Expression<String>? printerId,
    Expression<String>? hasil,
    Expression<String>? sebab,
    Expression<int>? lembar,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (stafId != null) 'staf_id': stafId,
      if (notaId != null) 'nota_id': notaId,
      if (printerId != null) 'printer_id': printerId,
      if (hasil != null) 'hasil': hasil,
      if (sebab != null) 'sebab': sebab,
      if (lembar != null) 'lembar': lembar,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelCetakStrukCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String>? stafId,
    Value<String>? notaId,
    Value<String?>? printerId,
    Value<HasilCetak>? hasil,
    Value<SebabGagalCetak?>? sebab,
    Value<int>? lembar,
    Value<int>? rowid,
  }) {
    return TabelCetakStrukCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      stafId: stafId ?? this.stafId,
      notaId: notaId ?? this.notaId,
      printerId: printerId ?? this.printerId,
      hasil: hasil ?? this.hasil,
      sebab: sebab ?? this.sebab,
      lembar: lembar ?? this.lembar,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelCetakStrukTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (notaId.present) {
      map['nota_id'] = Variable<String>(notaId.value);
    }
    if (printerId.present) {
      map['printer_id'] = Variable<String>(printerId.value);
    }
    if (hasil.present) {
      map['hasil'] = Variable<String>(
        $TabelCetakStrukTable.$converterhasil.toSql(hasil.value),
      );
    }
    if (sebab.present) {
      map['sebab'] = Variable<String>(
        $TabelCetakStrukTable.$convertersebabn.toSql(sebab.value),
      );
    }
    if (lembar.present) {
      map['lembar'] = Variable<int>(lembar.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelCetakStrukCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('notaId: $notaId, ')
          ..write('printerId: $printerId, ')
          ..write('hasil: $hasil, ')
          ..write('sebab: $sebab, ')
          ..write('lembar: $lembar, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelCadanganCatatanTable extends TabelCadanganCatatan
    with TableInfo<$TabelCadanganCatatanTable, CadanganCatatan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelCadanganCatatanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>(
        $TabelCadanganCatatanTable.$converterdibuatPada,
      );
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<JenisCadangan, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JenisCadangan>(
        $TabelCadanganCatatanTable.$converterjenis,
      );
  static const VerificationMeta _namaFileMeta = const VerificationMeta(
    'namaFile',
  );
  @override
  late final GeneratedColumn<String> namaFile = GeneratedColumn<String>(
    'nama_file',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ukuranByteMeta = const VerificationMeta(
    'ukuranByte',
  );
  @override
  late final GeneratedColumn<int> ukuranByte = GeneratedColumn<int>(
    'ukuran_byte',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    jenis,
    namaFile,
    ukuranByte,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cadangan_catatan';
  @override
  VerificationContext validateIntegrity(
    Insertable<CadanganCatatan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    }
    if (data.containsKey('nama_file')) {
      context.handle(
        _namaFileMeta,
        namaFile.isAcceptableOrUnknown(data['nama_file']!, _namaFileMeta),
      );
    } else if (isInserting) {
      context.missing(_namaFileMeta);
    }
    if (data.containsKey('ukuran_byte')) {
      context.handle(
        _ukuranByteMeta,
        ukuranByte.isAcceptableOrUnknown(data['ukuran_byte']!, _ukuranByteMeta),
      );
    } else if (isInserting) {
      context.missing(_ukuranByteMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CadanganCatatan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CadanganCatatan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelCadanganCatatanTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      ),
      jenis: $TabelCadanganCatatanTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      namaFile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_file'],
      )!,
      ukuranByte: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ukuran_byte'],
      )!,
    );
  }

  @override
  $TabelCadanganCatatanTable createAlias(String alias) {
    return $TabelCadanganCatatanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<JenisCadangan, String> $converterjenis =
      const PengubahKode(
        JenisCadangan.values,
        cadangan: JenisCadangan.otomatis,
      );
  @override
  bool get isStrict => true;
}

class CadanganCatatan extends DataClass implements Insertable<CadanganCatatan> {
  final String id;
  final DateTime dibuatPada;
  final String usahaId;
  final String tokoId;
  final String perangkatId;

  /// Kosong untuk cadangan otomatis.
  final String? stafId;
  final JenisCadangan jenis;
  final String namaFile;
  final int ukuranByte;
  const CadanganCatatan({
    required this.id,
    required this.dibuatPada,
    required this.usahaId,
    required this.tokoId,
    required this.perangkatId,
    this.stafId,
    required this.jenis,
    required this.namaFile,
    required this.ukuranByte,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelCadanganCatatanTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['perangkat_id'] = Variable<String>(perangkatId);
    if (!nullToAbsent || stafId != null) {
      map['staf_id'] = Variable<String>(stafId);
    }
    {
      map['jenis'] = Variable<String>(
        $TabelCadanganCatatanTable.$converterjenis.toSql(jenis),
      );
    }
    map['nama_file'] = Variable<String>(namaFile);
    map['ukuran_byte'] = Variable<int>(ukuranByte);
    return map;
  }

  TabelCadanganCatatanCompanion toCompanion(bool nullToAbsent) {
    return TabelCadanganCatatanCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      perangkatId: Value(perangkatId),
      stafId: stafId == null && nullToAbsent
          ? const Value.absent()
          : Value(stafId),
      jenis: Value(jenis),
      namaFile: Value(namaFile),
      ukuranByte: Value(ukuranByte),
    );
  }

  factory CadanganCatatan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CadanganCatatan(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      stafId: serializer.fromJson<String?>(json['stafId']),
      jenis: serializer.fromJson<JenisCadangan>(json['jenis']),
      namaFile: serializer.fromJson<String>(json['namaFile']),
      ukuranByte: serializer.fromJson<int>(json['ukuranByte']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'stafId': serializer.toJson<String?>(stafId),
      'jenis': serializer.toJson<JenisCadangan>(jenis),
      'namaFile': serializer.toJson<String>(namaFile),
      'ukuranByte': serializer.toJson<int>(ukuranByte),
    };
  }

  CadanganCatatan copyWith({
    String? id,
    DateTime? dibuatPada,
    String? usahaId,
    String? tokoId,
    String? perangkatId,
    Value<String?> stafId = const Value.absent(),
    JenisCadangan? jenis,
    String? namaFile,
    int? ukuranByte,
  }) => CadanganCatatan(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    perangkatId: perangkatId ?? this.perangkatId,
    stafId: stafId.present ? stafId.value : this.stafId,
    jenis: jenis ?? this.jenis,
    namaFile: namaFile ?? this.namaFile,
    ukuranByte: ukuranByte ?? this.ukuranByte,
  );
  CadanganCatatan copyWithCompanion(TabelCadanganCatatanCompanion data) {
    return CadanganCatatan(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      namaFile: data.namaFile.present ? data.namaFile.value : this.namaFile,
      ukuranByte: data.ukuranByte.present
          ? data.ukuranByte.value
          : this.ukuranByte,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CadanganCatatan(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('jenis: $jenis, ')
          ..write('namaFile: $namaFile, ')
          ..write('ukuranByte: $ukuranByte')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    usahaId,
    tokoId,
    perangkatId,
    stafId,
    jenis,
    namaFile,
    ukuranByte,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CadanganCatatan &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.perangkatId == this.perangkatId &&
          other.stafId == this.stafId &&
          other.jenis == this.jenis &&
          other.namaFile == this.namaFile &&
          other.ukuranByte == this.ukuranByte);
}

class TabelCadanganCatatanCompanion extends UpdateCompanion<CadanganCatatan> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> perangkatId;
  final Value<String?> stafId;
  final Value<JenisCadangan> jenis;
  final Value<String> namaFile;
  final Value<int> ukuranByte;
  final Value<int> rowid;
  const TabelCadanganCatatanCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.stafId = const Value.absent(),
    this.jenis = const Value.absent(),
    this.namaFile = const Value.absent(),
    this.ukuranByte = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelCadanganCatatanCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required String usahaId,
    required String tokoId,
    required String perangkatId,
    this.stafId = const Value.absent(),
    required JenisCadangan jenis,
    required String namaFile,
    required int ukuranByte,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       perangkatId = Value(perangkatId),
       jenis = Value(jenis),
       namaFile = Value(namaFile),
       ukuranByte = Value(ukuranByte);
  static Insertable<CadanganCatatan> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? perangkatId,
    Expression<String>? stafId,
    Expression<String>? jenis,
    Expression<String>? namaFile,
    Expression<int>? ukuranByte,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (stafId != null) 'staf_id': stafId,
      if (jenis != null) 'jenis': jenis,
      if (namaFile != null) 'nama_file': namaFile,
      if (ukuranByte != null) 'ukuran_byte': ukuranByte,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelCadanganCatatanCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? perangkatId,
    Value<String?>? stafId,
    Value<JenisCadangan>? jenis,
    Value<String>? namaFile,
    Value<int>? ukuranByte,
    Value<int>? rowid,
  }) {
    return TabelCadanganCatatanCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      perangkatId: perangkatId ?? this.perangkatId,
      stafId: stafId ?? this.stafId,
      jenis: jenis ?? this.jenis,
      namaFile: namaFile ?? this.namaFile,
      ukuranByte: ukuranByte ?? this.ukuranByte,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelCadanganCatatanTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelCadanganCatatanTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (namaFile.present) {
      map['nama_file'] = Variable<String>(namaFile.value);
    }
    if (ukuranByte.present) {
      map['ukuran_byte'] = Variable<int>(ukuranByte.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelCadanganCatatanCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId, ')
          ..write('jenis: $jenis, ')
          ..write('namaFile: $namaFile, ')
          ..write('ukuranByte: $ukuranByte, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelStokTable extends TabelStok with TableInfo<$TabelStokTable, Stok> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelStokTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _barangIdMeta = const VerificationMeta(
    'barangId',
  );
  @override
  late final GeneratedColumn<String> barangId = GeneratedColumn<String>(
    'barang_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES barang (id)',
    ),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelStokTable.$converterdiubahPada);
  @override
  List<GeneratedColumn> get $columns => [
    usahaId,
    tokoId,
    barangId,
    jumlah,
    diubahPada,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stok';
  @override
  VerificationContext validateIntegrity(
    Insertable<Stok> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('barang_id')) {
      context.handle(
        _barangIdMeta,
        barangId.isAcceptableOrUnknown(data['barang_id']!, _barangIdMeta),
      );
    } else if (isInserting) {
      context.missing(_barangIdMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {barangId, tokoId};
  @override
  Stok map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Stok(
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      barangId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barang_id'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      diubahPada: $TabelStokTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
    );
  }

  @override
  $TabelStokTable createAlias(String alias) {
    return $TabelStokTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  @override
  bool get isStrict => true;
}

class Stok extends DataClass implements Insertable<Stok> {
  final String usahaId;
  final String tokoId;
  final String barangId;

  /// Per seribu satuan terkecil. Boleh minus.
  final int jumlah;
  final DateTime diubahPada;
  const Stok({
    required this.usahaId,
    required this.tokoId,
    required this.barangId,
    required this.jumlah,
    required this.diubahPada,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['barang_id'] = Variable<String>(barangId);
    map['jumlah'] = Variable<int>(jumlah);
    {
      map['diubah_pada'] = Variable<int>(
        $TabelStokTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    return map;
  }

  TabelStokCompanion toCompanion(bool nullToAbsent) {
    return TabelStokCompanion(
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      barangId: Value(barangId),
      jumlah: Value(jumlah),
      diubahPada: Value(diubahPada),
    );
  }

  factory Stok.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Stok(
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      barangId: serializer.fromJson<String>(json['barangId']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'barangId': serializer.toJson<String>(barangId),
      'jumlah': serializer.toJson<int>(jumlah),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
    };
  }

  Stok copyWith({
    String? usahaId,
    String? tokoId,
    String? barangId,
    int? jumlah,
    DateTime? diubahPada,
  }) => Stok(
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    barangId: barangId ?? this.barangId,
    jumlah: jumlah ?? this.jumlah,
    diubahPada: diubahPada ?? this.diubahPada,
  );
  Stok copyWithCompanion(TabelStokCompanion data) {
    return Stok(
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      barangId: data.barangId.present ? data.barangId.value : this.barangId,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Stok(')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('barangId: $barangId, ')
          ..write('jumlah: $jumlah, ')
          ..write('diubahPada: $diubahPada')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(usahaId, tokoId, barangId, jumlah, diubahPada);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Stok &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.barangId == this.barangId &&
          other.jumlah == this.jumlah &&
          other.diubahPada == this.diubahPada);
}

class TabelStokCompanion extends UpdateCompanion<Stok> {
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> barangId;
  final Value<int> jumlah;
  final Value<DateTime> diubahPada;
  final Value<int> rowid;
  const TabelStokCompanion({
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.barangId = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelStokCompanion.insert({
    required String usahaId,
    required String tokoId,
    required String barangId,
    required int jumlah,
    required DateTime diubahPada,
    this.rowid = const Value.absent(),
  }) : usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       barangId = Value(barangId),
       jumlah = Value(jumlah),
       diubahPada = Value(diubahPada);
  static Insertable<Stok> custom({
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? barangId,
    Expression<int>? jumlah,
    Expression<int>? diubahPada,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (barangId != null) 'barang_id': barangId,
      if (jumlah != null) 'jumlah': jumlah,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelStokCompanion copyWith({
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? barangId,
    Value<int>? jumlah,
    Value<DateTime>? diubahPada,
    Value<int>? rowid,
  }) {
    return TabelStokCompanion(
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      barangId: barangId ?? this.barangId,
      jumlah: jumlah ?? this.jumlah,
      diubahPada: diubahPada ?? this.diubahPada,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (barangId.present) {
      map['barang_id'] = Variable<String>(barangId.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelStokTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelStokCompanion(')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('barangId: $barangId, ')
          ..write('jumlah: $jumlah, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPerangkatIniTable extends TabelPerangkatIni
    with TableInfo<$TabelPerangkatIniTable, PerangkatIni> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPerangkatIniTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(1),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, perangkatId, stafId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perangkat_ini';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerangkatIni> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerangkatIni map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerangkatIni(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      ),
    );
  }

  @override
  $TabelPerangkatIniTable createAlias(String alias) {
    return $TabelPerangkatIniTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class PerangkatIni extends DataClass implements Insertable<PerangkatIni> {
  final int id;
  final String perangkatId;

  /// Kosong berarti terkunci dan menunggu orang berikutnya masuk.
  final String? stafId;
  const PerangkatIni({
    required this.id,
    required this.perangkatId,
    this.stafId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['perangkat_id'] = Variable<String>(perangkatId);
    if (!nullToAbsent || stafId != null) {
      map['staf_id'] = Variable<String>(stafId);
    }
    return map;
  }

  TabelPerangkatIniCompanion toCompanion(bool nullToAbsent) {
    return TabelPerangkatIniCompanion(
      id: Value(id),
      perangkatId: Value(perangkatId),
      stafId: stafId == null && nullToAbsent
          ? const Value.absent()
          : Value(stafId),
    );
  }

  factory PerangkatIni.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerangkatIni(
      id: serializer.fromJson<int>(json['id']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      stafId: serializer.fromJson<String?>(json['stafId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'stafId': serializer.toJson<String?>(stafId),
    };
  }

  PerangkatIni copyWith({
    int? id,
    String? perangkatId,
    Value<String?> stafId = const Value.absent(),
  }) => PerangkatIni(
    id: id ?? this.id,
    perangkatId: perangkatId ?? this.perangkatId,
    stafId: stafId.present ? stafId.value : this.stafId,
  );
  PerangkatIni copyWithCompanion(TabelPerangkatIniCompanion data) {
    return PerangkatIni(
      id: data.id.present ? data.id.value : this.id,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerangkatIni(')
          ..write('id: $id, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, perangkatId, stafId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerangkatIni &&
          other.id == this.id &&
          other.perangkatId == this.perangkatId &&
          other.stafId == this.stafId);
}

class TabelPerangkatIniCompanion extends UpdateCompanion<PerangkatIni> {
  final Value<int> id;
  final Value<String> perangkatId;
  final Value<String?> stafId;
  const TabelPerangkatIniCompanion({
    this.id = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.stafId = const Value.absent(),
  });
  TabelPerangkatIniCompanion.insert({
    this.id = const Value.absent(),
    required String perangkatId,
    this.stafId = const Value.absent(),
  }) : perangkatId = Value(perangkatId);
  static Insertable<PerangkatIni> custom({
    Expression<int>? id,
    Expression<String>? perangkatId,
    Expression<String>? stafId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (stafId != null) 'staf_id': stafId,
    });
  }

  TabelPerangkatIniCompanion copyWith({
    Value<int>? id,
    Value<String>? perangkatId,
    Value<String?>? stafId,
  }) {
    return TabelPerangkatIniCompanion(
      id: id ?? this.id,
      perangkatId: perangkatId ?? this.perangkatId,
      stafId: stafId ?? this.stafId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPerangkatIniCompanion(')
          ..write('id: $id, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('stafId: $stafId')
          ..write(')'))
        .toString();
  }
}

class $TabelPercobaanPinTable extends TabelPercobaanPin
    with TableInfo<$TabelPercobaanPinTable, PercobaanPin> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPercobaanPinTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _stafIdMeta = const VerificationMeta('stafId');
  @override
  late final GeneratedColumn<String> stafId = GeneratedColumn<String>(
    'staf_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES staf (id)',
    ),
  );
  static const VerificationMeta _salahMeta = const VerificationMeta('salah');
  @override
  late final GeneratedColumn<int> salah = GeneratedColumn<int>(
    'salah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> tungguSampai =
      GeneratedColumn<int>(
        'tunggu_sampai',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>(
        $TabelPercobaanPinTable.$convertertungguSampain,
      );
  @override
  List<GeneratedColumn> get $columns => [stafId, salah, tungguSampai];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'percobaan_pin';
  @override
  VerificationContext validateIntegrity(
    Insertable<PercobaanPin> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('staf_id')) {
      context.handle(
        _stafIdMeta,
        stafId.isAcceptableOrUnknown(data['staf_id']!, _stafIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stafIdMeta);
    }
    if (data.containsKey('salah')) {
      context.handle(
        _salahMeta,
        salah.isAcceptableOrUnknown(data['salah']!, _salahMeta),
      );
    } else if (isInserting) {
      context.missing(_salahMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {stafId};
  @override
  PercobaanPin map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PercobaanPin(
      stafId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}staf_id'],
      )!,
      salah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}salah'],
      )!,
      tungguSampai: $TabelPercobaanPinTable.$convertertungguSampain.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}tunggu_sampai'],
        ),
      ),
    );
  }

  @override
  $TabelPercobaanPinTable createAlias(String alias) {
    return $TabelPercobaanPinTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertertungguSampai =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $convertertungguSampain =
      NullAwareTypeConverter.wrap($convertertungguSampai);
  @override
  bool get isStrict => true;
}

class PercobaanPin extends DataClass implements Insertable<PercobaanPin> {
  final String stafId;
  final int salah;
  final DateTime? tungguSampai;
  const PercobaanPin({
    required this.stafId,
    required this.salah,
    this.tungguSampai,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['staf_id'] = Variable<String>(stafId);
    map['salah'] = Variable<int>(salah);
    if (!nullToAbsent || tungguSampai != null) {
      map['tunggu_sampai'] = Variable<int>(
        $TabelPercobaanPinTable.$convertertungguSampain.toSql(tungguSampai),
      );
    }
    return map;
  }

  TabelPercobaanPinCompanion toCompanion(bool nullToAbsent) {
    return TabelPercobaanPinCompanion(
      stafId: Value(stafId),
      salah: Value(salah),
      tungguSampai: tungguSampai == null && nullToAbsent
          ? const Value.absent()
          : Value(tungguSampai),
    );
  }

  factory PercobaanPin.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PercobaanPin(
      stafId: serializer.fromJson<String>(json['stafId']),
      salah: serializer.fromJson<int>(json['salah']),
      tungguSampai: serializer.fromJson<DateTime?>(json['tungguSampai']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'stafId': serializer.toJson<String>(stafId),
      'salah': serializer.toJson<int>(salah),
      'tungguSampai': serializer.toJson<DateTime?>(tungguSampai),
    };
  }

  PercobaanPin copyWith({
    String? stafId,
    int? salah,
    Value<DateTime?> tungguSampai = const Value.absent(),
  }) => PercobaanPin(
    stafId: stafId ?? this.stafId,
    salah: salah ?? this.salah,
    tungguSampai: tungguSampai.present ? tungguSampai.value : this.tungguSampai,
  );
  PercobaanPin copyWithCompanion(TabelPercobaanPinCompanion data) {
    return PercobaanPin(
      stafId: data.stafId.present ? data.stafId.value : this.stafId,
      salah: data.salah.present ? data.salah.value : this.salah,
      tungguSampai: data.tungguSampai.present
          ? data.tungguSampai.value
          : this.tungguSampai,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PercobaanPin(')
          ..write('stafId: $stafId, ')
          ..write('salah: $salah, ')
          ..write('tungguSampai: $tungguSampai')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(stafId, salah, tungguSampai);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PercobaanPin &&
          other.stafId == this.stafId &&
          other.salah == this.salah &&
          other.tungguSampai == this.tungguSampai);
}

class TabelPercobaanPinCompanion extends UpdateCompanion<PercobaanPin> {
  final Value<String> stafId;
  final Value<int> salah;
  final Value<DateTime?> tungguSampai;
  final Value<int> rowid;
  const TabelPercobaanPinCompanion({
    this.stafId = const Value.absent(),
    this.salah = const Value.absent(),
    this.tungguSampai = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPercobaanPinCompanion.insert({
    required String stafId,
    required int salah,
    this.tungguSampai = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : stafId = Value(stafId),
       salah = Value(salah);
  static Insertable<PercobaanPin> custom({
    Expression<String>? stafId,
    Expression<int>? salah,
    Expression<int>? tungguSampai,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (stafId != null) 'staf_id': stafId,
      if (salah != null) 'salah': salah,
      if (tungguSampai != null) 'tunggu_sampai': tungguSampai,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPercobaanPinCompanion copyWith({
    Value<String>? stafId,
    Value<int>? salah,
    Value<DateTime?>? tungguSampai,
    Value<int>? rowid,
  }) {
    return TabelPercobaanPinCompanion(
      stafId: stafId ?? this.stafId,
      salah: salah ?? this.salah,
      tungguSampai: tungguSampai ?? this.tungguSampai,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (stafId.present) {
      map['staf_id'] = Variable<String>(stafId.value);
    }
    if (salah.present) {
      map['salah'] = Variable<int>(salah.value);
    }
    if (tungguSampai.present) {
      map['tunggu_sampai'] = Variable<int>(
        $TabelPercobaanPinTable.$convertertungguSampain.toSql(
          tungguSampai.value,
        ),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPercobaanPinCompanion(')
          ..write('stafId: $stafId, ')
          ..write('salah: $salah, ')
          ..write('tungguSampai: $tungguSampai, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPrinterKategoriTable extends TabelPrinterKategori
    with TableInfo<$TabelPrinterKategoriTable, PrinterKategori> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPrinterKategoriTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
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
      'REFERENCES printer (id)',
    ),
  );
  static const VerificationMeta _kategoriIdMeta = const VerificationMeta(
    'kategoriId',
  );
  @override
  late final GeneratedColumn<String> kategoriId = GeneratedColumn<String>(
    'kategori_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES kategori (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    usahaId,
    tokoId,
    printerId,
    kategoriId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'printer_kategori';
  @override
  VerificationContext validateIntegrity(
    Insertable<PrinterKategori> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('printer_id')) {
      context.handle(
        _printerIdMeta,
        printerId.isAcceptableOrUnknown(data['printer_id']!, _printerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_printerIdMeta);
    }
    if (data.containsKey('kategori_id')) {
      context.handle(
        _kategoriIdMeta,
        kategoriId.isAcceptableOrUnknown(data['kategori_id']!, _kategoriIdMeta),
      );
    } else if (isInserting) {
      context.missing(_kategoriIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {printerId, kategoriId};
  @override
  PrinterKategori map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PrinterKategori(
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      printerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}printer_id'],
      )!,
      kategoriId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kategori_id'],
      )!,
    );
  }

  @override
  $TabelPrinterKategoriTable createAlias(String alias) {
    return $TabelPrinterKategoriTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class PrinterKategori extends DataClass implements Insertable<PrinterKategori> {
  final String usahaId;
  final String tokoId;
  final String printerId;
  final String kategoriId;
  const PrinterKategori({
    required this.usahaId,
    required this.tokoId,
    required this.printerId,
    required this.kategoriId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['printer_id'] = Variable<String>(printerId);
    map['kategori_id'] = Variable<String>(kategoriId);
    return map;
  }

  TabelPrinterKategoriCompanion toCompanion(bool nullToAbsent) {
    return TabelPrinterKategoriCompanion(
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      printerId: Value(printerId),
      kategoriId: Value(kategoriId),
    );
  }

  factory PrinterKategori.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PrinterKategori(
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      printerId: serializer.fromJson<String>(json['printerId']),
      kategoriId: serializer.fromJson<String>(json['kategoriId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'printerId': serializer.toJson<String>(printerId),
      'kategoriId': serializer.toJson<String>(kategoriId),
    };
  }

  PrinterKategori copyWith({
    String? usahaId,
    String? tokoId,
    String? printerId,
    String? kategoriId,
  }) => PrinterKategori(
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    printerId: printerId ?? this.printerId,
    kategoriId: kategoriId ?? this.kategoriId,
  );
  PrinterKategori copyWithCompanion(TabelPrinterKategoriCompanion data) {
    return PrinterKategori(
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      printerId: data.printerId.present ? data.printerId.value : this.printerId,
      kategoriId: data.kategoriId.present
          ? data.kategoriId.value
          : this.kategoriId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PrinterKategori(')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('printerId: $printerId, ')
          ..write('kategoriId: $kategoriId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(usahaId, tokoId, printerId, kategoriId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PrinterKategori &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.printerId == this.printerId &&
          other.kategoriId == this.kategoriId);
}

class TabelPrinterKategoriCompanion extends UpdateCompanion<PrinterKategori> {
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> printerId;
  final Value<String> kategoriId;
  final Value<int> rowid;
  const TabelPrinterKategoriCompanion({
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.printerId = const Value.absent(),
    this.kategoriId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPrinterKategoriCompanion.insert({
    required String usahaId,
    required String tokoId,
    required String printerId,
    required String kategoriId,
    this.rowid = const Value.absent(),
  }) : usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       printerId = Value(printerId),
       kategoriId = Value(kategoriId);
  static Insertable<PrinterKategori> custom({
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? printerId,
    Expression<String>? kategoriId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (printerId != null) 'printer_id': printerId,
      if (kategoriId != null) 'kategori_id': kategoriId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPrinterKategoriCompanion copyWith({
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? printerId,
    Value<String>? kategoriId,
    Value<int>? rowid,
  }) {
    return TabelPrinterKategoriCompanion(
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      printerId: printerId ?? this.printerId,
      kategoriId: kategoriId ?? this.kategoriId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (printerId.present) {
      map['printer_id'] = Variable<String>(printerId.value);
    }
    if (kategoriId.present) {
      map['kategori_id'] = Variable<String>(kategoriId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPrinterKategoriCompanion(')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('printerId: $printerId, ')
          ..write('kategoriId: $kategoriId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPesananBarisTable extends TabelPesananBaris
    with TableInfo<$TabelPesananBarisTable, PesananBaris> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPesananBarisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPesananBarisTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPesananBarisTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>(
        $TabelPesananBarisTable.$converterdihapusPadan,
      );
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barangIdMeta = const VerificationMeta(
    'barangId',
  );
  @override
  late final GeneratedColumn<String> barangId = GeneratedColumn<String>(
    'barang_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES barang (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isiMeta = const VerificationMeta('isi');
  @override
  late final GeneratedColumn<int> isi = GeneratedColumn<int>(
    'isi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaMeta = const VerificationMeta('harga');
  @override
  late final GeneratedColumn<int> harga = GeneratedColumn<int>(
    'harga',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaAsalMeta = const VerificationMeta(
    'hargaAsal',
  );
  @override
  late final GeneratedColumn<int> hargaAsal = GeneratedColumn<int>(
    'harga_asal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nominalMeta = const VerificationMeta(
    'nominal',
  );
  @override
  late final GeneratedColumn<int> nominal = GeneratedColumn<int>(
    'nominal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonPersenMeta = const VerificationMeta(
    'diskonPersen',
  );
  @override
  late final GeneratedColumn<int> diskonPersen = GeneratedColumn<int>(
    'diskon_persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonRupiahMeta = const VerificationMeta(
    'diskonRupiah',
  );
  @override
  late final GeneratedColumn<int> diskonRupiah = GeneratedColumn<int>(
    'diskon_rupiah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pesananIdMeta = const VerificationMeta(
    'pesananId',
  );
  @override
  late final GeneratedColumn<String> pesananId = GeneratedColumn<String>(
    'pesanan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pesanan_tertahan (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    urutan,
    barangId,
    nama,
    satuan,
    isi,
    jumlah,
    harga,
    hargaAsal,
    nominal,
    diskonPersen,
    diskonRupiah,
    catatan,
    pesananId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pesanan_baris';
  @override
  VerificationContext validateIntegrity(
    Insertable<PesananBaris> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('barang_id')) {
      context.handle(
        _barangIdMeta,
        barangId.isAcceptableOrUnknown(data['barang_id']!, _barangIdMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    }
    if (data.containsKey('isi')) {
      context.handle(
        _isiMeta,
        isi.isAcceptableOrUnknown(data['isi']!, _isiMeta),
      );
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('harga')) {
      context.handle(
        _hargaMeta,
        harga.isAcceptableOrUnknown(data['harga']!, _hargaMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaMeta);
    }
    if (data.containsKey('harga_asal')) {
      context.handle(
        _hargaAsalMeta,
        hargaAsal.isAcceptableOrUnknown(data['harga_asal']!, _hargaAsalMeta),
      );
    }
    if (data.containsKey('nominal')) {
      context.handle(
        _nominalMeta,
        nominal.isAcceptableOrUnknown(data['nominal']!, _nominalMeta),
      );
    }
    if (data.containsKey('diskon_persen')) {
      context.handle(
        _diskonPersenMeta,
        diskonPersen.isAcceptableOrUnknown(
          data['diskon_persen']!,
          _diskonPersenMeta,
        ),
      );
    }
    if (data.containsKey('diskon_rupiah')) {
      context.handle(
        _diskonRupiahMeta,
        diskonRupiah.isAcceptableOrUnknown(
          data['diskon_rupiah']!,
          _diskonRupiahMeta,
        ),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('pesanan_id')) {
      context.handle(
        _pesananIdMeta,
        pesananId.isAcceptableOrUnknown(data['pesanan_id']!, _pesananIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pesananIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PesananBaris map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PesananBaris(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelPesananBarisTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPesananBarisTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPesananBarisTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      barangId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barang_id'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      ),
      isi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}isi'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      harga: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga'],
      )!,
      hargaAsal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_asal'],
      ),
      nominal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal'],
      ),
      diskonPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_persen'],
      ),
      diskonRupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_rupiah'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      pesananId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesanan_id'],
      )!,
    );
  }

  @override
  $TabelPesananBarisTable createAlias(String alias) {
    return $TabelPesananBarisTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class PesananBaris extends DataClass implements Insertable<PesananBaris> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final int urutan;

  /// Kosong untuk "Ketik harga saja".
  final String? barangId;
  final String nama;
  final String? satuan;
  final int isi;

  /// Per seribu, dalam [satuan].
  final int jumlah;

  /// Rupiah per [satuan].
  final int harga;

  /// Harga sebelum diganti kasir. Kosong berarti bukan harga sementara.
  final int? hargaAsal;

  /// Rupiah yang diketik di "Jual menurut nominal". Yang ditagih tepat sebesar
  /// ini, karena [jumlah] sudah dibulatkan.
  final int? nominal;
  final int? diskonPersen;
  final int? diskonRupiah;
  final String? catatan;
  final String pesananId;
  const PesananBaris({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.urutan,
    this.barangId,
    required this.nama,
    this.satuan,
    required this.isi,
    required this.jumlah,
    required this.harga,
    this.hargaAsal,
    this.nominal,
    this.diskonPersen,
    this.diskonRupiah,
    this.catatan,
    required this.pesananId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPesananBarisTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPesananBarisTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPesananBarisTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['urutan'] = Variable<int>(urutan);
    if (!nullToAbsent || barangId != null) {
      map['barang_id'] = Variable<String>(barangId);
    }
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || satuan != null) {
      map['satuan'] = Variable<String>(satuan);
    }
    map['isi'] = Variable<int>(isi);
    map['jumlah'] = Variable<int>(jumlah);
    map['harga'] = Variable<int>(harga);
    if (!nullToAbsent || hargaAsal != null) {
      map['harga_asal'] = Variable<int>(hargaAsal);
    }
    if (!nullToAbsent || nominal != null) {
      map['nominal'] = Variable<int>(nominal);
    }
    if (!nullToAbsent || diskonPersen != null) {
      map['diskon_persen'] = Variable<int>(diskonPersen);
    }
    if (!nullToAbsent || diskonRupiah != null) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    map['pesanan_id'] = Variable<String>(pesananId);
    return map;
  }

  TabelPesananBarisCompanion toCompanion(bool nullToAbsent) {
    return TabelPesananBarisCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      urutan: Value(urutan),
      barangId: barangId == null && nullToAbsent
          ? const Value.absent()
          : Value(barangId),
      nama: Value(nama),
      satuan: satuan == null && nullToAbsent
          ? const Value.absent()
          : Value(satuan),
      isi: Value(isi),
      jumlah: Value(jumlah),
      harga: Value(harga),
      hargaAsal: hargaAsal == null && nullToAbsent
          ? const Value.absent()
          : Value(hargaAsal),
      nominal: nominal == null && nullToAbsent
          ? const Value.absent()
          : Value(nominal),
      diskonPersen: diskonPersen == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonPersen),
      diskonRupiah: diskonRupiah == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonRupiah),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      pesananId: Value(pesananId),
    );
  }

  factory PesananBaris.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PesananBaris(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      urutan: serializer.fromJson<int>(json['urutan']),
      barangId: serializer.fromJson<String?>(json['barangId']),
      nama: serializer.fromJson<String>(json['nama']),
      satuan: serializer.fromJson<String?>(json['satuan']),
      isi: serializer.fromJson<int>(json['isi']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      harga: serializer.fromJson<int>(json['harga']),
      hargaAsal: serializer.fromJson<int?>(json['hargaAsal']),
      nominal: serializer.fromJson<int?>(json['nominal']),
      diskonPersen: serializer.fromJson<int?>(json['diskonPersen']),
      diskonRupiah: serializer.fromJson<int?>(json['diskonRupiah']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      pesananId: serializer.fromJson<String>(json['pesananId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'urutan': serializer.toJson<int>(urutan),
      'barangId': serializer.toJson<String?>(barangId),
      'nama': serializer.toJson<String>(nama),
      'satuan': serializer.toJson<String?>(satuan),
      'isi': serializer.toJson<int>(isi),
      'jumlah': serializer.toJson<int>(jumlah),
      'harga': serializer.toJson<int>(harga),
      'hargaAsal': serializer.toJson<int?>(hargaAsal),
      'nominal': serializer.toJson<int?>(nominal),
      'diskonPersen': serializer.toJson<int?>(diskonPersen),
      'diskonRupiah': serializer.toJson<int?>(diskonRupiah),
      'catatan': serializer.toJson<String?>(catatan),
      'pesananId': serializer.toJson<String>(pesananId),
    };
  }

  PesananBaris copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    int? urutan,
    Value<String?> barangId = const Value.absent(),
    String? nama,
    Value<String?> satuan = const Value.absent(),
    int? isi,
    int? jumlah,
    int? harga,
    Value<int?> hargaAsal = const Value.absent(),
    Value<int?> nominal = const Value.absent(),
    Value<int?> diskonPersen = const Value.absent(),
    Value<int?> diskonRupiah = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
    String? pesananId,
  }) => PesananBaris(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    urutan: urutan ?? this.urutan,
    barangId: barangId.present ? barangId.value : this.barangId,
    nama: nama ?? this.nama,
    satuan: satuan.present ? satuan.value : this.satuan,
    isi: isi ?? this.isi,
    jumlah: jumlah ?? this.jumlah,
    harga: harga ?? this.harga,
    hargaAsal: hargaAsal.present ? hargaAsal.value : this.hargaAsal,
    nominal: nominal.present ? nominal.value : this.nominal,
    diskonPersen: diskonPersen.present ? diskonPersen.value : this.diskonPersen,
    diskonRupiah: diskonRupiah.present ? diskonRupiah.value : this.diskonRupiah,
    catatan: catatan.present ? catatan.value : this.catatan,
    pesananId: pesananId ?? this.pesananId,
  );
  PesananBaris copyWithCompanion(TabelPesananBarisCompanion data) {
    return PesananBaris(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      barangId: data.barangId.present ? data.barangId.value : this.barangId,
      nama: data.nama.present ? data.nama.value : this.nama,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      isi: data.isi.present ? data.isi.value : this.isi,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      harga: data.harga.present ? data.harga.value : this.harga,
      hargaAsal: data.hargaAsal.present ? data.hargaAsal.value : this.hargaAsal,
      nominal: data.nominal.present ? data.nominal.value : this.nominal,
      diskonPersen: data.diskonPersen.present
          ? data.diskonPersen.value
          : this.diskonPersen,
      diskonRupiah: data.diskonRupiah.present
          ? data.diskonRupiah.value
          : this.diskonRupiah,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      pesananId: data.pesananId.present ? data.pesananId.value : this.pesananId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PesananBaris(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('urutan: $urutan, ')
          ..write('barangId: $barangId, ')
          ..write('nama: $nama, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('jumlah: $jumlah, ')
          ..write('harga: $harga, ')
          ..write('hargaAsal: $hargaAsal, ')
          ..write('nominal: $nominal, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('catatan: $catatan, ')
          ..write('pesananId: $pesananId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    urutan,
    barangId,
    nama,
    satuan,
    isi,
    jumlah,
    harga,
    hargaAsal,
    nominal,
    diskonPersen,
    diskonRupiah,
    catatan,
    pesananId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PesananBaris &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.urutan == this.urutan &&
          other.barangId == this.barangId &&
          other.nama == this.nama &&
          other.satuan == this.satuan &&
          other.isi == this.isi &&
          other.jumlah == this.jumlah &&
          other.harga == this.harga &&
          other.hargaAsal == this.hargaAsal &&
          other.nominal == this.nominal &&
          other.diskonPersen == this.diskonPersen &&
          other.diskonRupiah == this.diskonRupiah &&
          other.catatan == this.catatan &&
          other.pesananId == this.pesananId);
}

class TabelPesananBarisCompanion extends UpdateCompanion<PesananBaris> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<int> urutan;
  final Value<String?> barangId;
  final Value<String> nama;
  final Value<String?> satuan;
  final Value<int> isi;
  final Value<int> jumlah;
  final Value<int> harga;
  final Value<int?> hargaAsal;
  final Value<int?> nominal;
  final Value<int?> diskonPersen;
  final Value<int?> diskonRupiah;
  final Value<String?> catatan;
  final Value<String> pesananId;
  final Value<int> rowid;
  const TabelPesananBarisCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.urutan = const Value.absent(),
    this.barangId = const Value.absent(),
    this.nama = const Value.absent(),
    this.satuan = const Value.absent(),
    this.isi = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.harga = const Value.absent(),
    this.hargaAsal = const Value.absent(),
    this.nominal = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.catatan = const Value.absent(),
    this.pesananId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPesananBarisCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required int urutan,
    this.barangId = const Value.absent(),
    required String nama,
    this.satuan = const Value.absent(),
    this.isi = const Value.absent(),
    required int jumlah,
    required int harga,
    this.hargaAsal = const Value.absent(),
    this.nominal = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.catatan = const Value.absent(),
    required String pesananId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       urutan = Value(urutan),
       nama = Value(nama),
       jumlah = Value(jumlah),
       harga = Value(harga),
       pesananId = Value(pesananId);
  static Insertable<PesananBaris> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<int>? urutan,
    Expression<String>? barangId,
    Expression<String>? nama,
    Expression<String>? satuan,
    Expression<int>? isi,
    Expression<int>? jumlah,
    Expression<int>? harga,
    Expression<int>? hargaAsal,
    Expression<int>? nominal,
    Expression<int>? diskonPersen,
    Expression<int>? diskonRupiah,
    Expression<String>? catatan,
    Expression<String>? pesananId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (urutan != null) 'urutan': urutan,
      if (barangId != null) 'barang_id': barangId,
      if (nama != null) 'nama': nama,
      if (satuan != null) 'satuan': satuan,
      if (isi != null) 'isi': isi,
      if (jumlah != null) 'jumlah': jumlah,
      if (harga != null) 'harga': harga,
      if (hargaAsal != null) 'harga_asal': hargaAsal,
      if (nominal != null) 'nominal': nominal,
      if (diskonPersen != null) 'diskon_persen': diskonPersen,
      if (diskonRupiah != null) 'diskon_rupiah': diskonRupiah,
      if (catatan != null) 'catatan': catatan,
      if (pesananId != null) 'pesanan_id': pesananId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPesananBarisCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<int>? urutan,
    Value<String?>? barangId,
    Value<String>? nama,
    Value<String?>? satuan,
    Value<int>? isi,
    Value<int>? jumlah,
    Value<int>? harga,
    Value<int?>? hargaAsal,
    Value<int?>? nominal,
    Value<int?>? diskonPersen,
    Value<int?>? diskonRupiah,
    Value<String?>? catatan,
    Value<String>? pesananId,
    Value<int>? rowid,
  }) {
    return TabelPesananBarisCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      urutan: urutan ?? this.urutan,
      barangId: barangId ?? this.barangId,
      nama: nama ?? this.nama,
      satuan: satuan ?? this.satuan,
      isi: isi ?? this.isi,
      jumlah: jumlah ?? this.jumlah,
      harga: harga ?? this.harga,
      hargaAsal: hargaAsal ?? this.hargaAsal,
      nominal: nominal ?? this.nominal,
      diskonPersen: diskonPersen ?? this.diskonPersen,
      diskonRupiah: diskonRupiah ?? this.diskonRupiah,
      catatan: catatan ?? this.catatan,
      pesananId: pesananId ?? this.pesananId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPesananBarisTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPesananBarisTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPesananBarisTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (barangId.present) {
      map['barang_id'] = Variable<String>(barangId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (isi.present) {
      map['isi'] = Variable<int>(isi.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (harga.present) {
      map['harga'] = Variable<int>(harga.value);
    }
    if (hargaAsal.present) {
      map['harga_asal'] = Variable<int>(hargaAsal.value);
    }
    if (nominal.present) {
      map['nominal'] = Variable<int>(nominal.value);
    }
    if (diskonPersen.present) {
      map['diskon_persen'] = Variable<int>(diskonPersen.value);
    }
    if (diskonRupiah.present) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (pesananId.present) {
      map['pesanan_id'] = Variable<String>(pesananId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPesananBarisCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('urutan: $urutan, ')
          ..write('barangId: $barangId, ')
          ..write('nama: $nama, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('jumlah: $jumlah, ')
          ..write('harga: $harga, ')
          ..write('hargaAsal: $hargaAsal, ')
          ..write('nominal: $nominal, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('catatan: $catatan, ')
          ..write('pesananId: $pesananId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPesananBiayaTable extends TabelPesananBiaya
    with TableInfo<$TabelPesananBiayaTable, PesananBiaya> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPesananBiayaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPesananBiayaTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPesananBiayaTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>(
        $TabelPesananBiayaTable.$converterdihapusPadan,
      );
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pesananIdMeta = const VerificationMeta(
    'pesananId',
  );
  @override
  late final GeneratedColumn<String> pesananId = GeneratedColumn<String>(
    'pesanan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pesanan_tertahan (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    urutan,
    nama,
    jumlah,
    pesananId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pesanan_biaya';
  @override
  VerificationContext validateIntegrity(
    Insertable<PesananBiaya> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('pesanan_id')) {
      context.handle(
        _pesananIdMeta,
        pesananId.isAcceptableOrUnknown(data['pesanan_id']!, _pesananIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pesananIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PesananBiaya map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PesananBiaya(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelPesananBiayaTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPesananBiayaTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPesananBiayaTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      pesananId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesanan_id'],
      )!,
    );
  }

  @override
  $TabelPesananBiayaTable createAlias(String alias) {
    return $TabelPesananBiayaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class PesananBiaya extends DataClass implements Insertable<PesananBiaya> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final int urutan;
  final String nama;
  final int jumlah;
  final String pesananId;
  const PesananBiaya({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.urutan,
    required this.nama,
    required this.jumlah,
    required this.pesananId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPesananBiayaTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPesananBiayaTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPesananBiayaTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['urutan'] = Variable<int>(urutan);
    map['nama'] = Variable<String>(nama);
    map['jumlah'] = Variable<int>(jumlah);
    map['pesanan_id'] = Variable<String>(pesananId);
    return map;
  }

  TabelPesananBiayaCompanion toCompanion(bool nullToAbsent) {
    return TabelPesananBiayaCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      urutan: Value(urutan),
      nama: Value(nama),
      jumlah: Value(jumlah),
      pesananId: Value(pesananId),
    );
  }

  factory PesananBiaya.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PesananBiaya(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      urutan: serializer.fromJson<int>(json['urutan']),
      nama: serializer.fromJson<String>(json['nama']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      pesananId: serializer.fromJson<String>(json['pesananId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'urutan': serializer.toJson<int>(urutan),
      'nama': serializer.toJson<String>(nama),
      'jumlah': serializer.toJson<int>(jumlah),
      'pesananId': serializer.toJson<String>(pesananId),
    };
  }

  PesananBiaya copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    int? urutan,
    String? nama,
    int? jumlah,
    String? pesananId,
  }) => PesananBiaya(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    urutan: urutan ?? this.urutan,
    nama: nama ?? this.nama,
    jumlah: jumlah ?? this.jumlah,
    pesananId: pesananId ?? this.pesananId,
  );
  PesananBiaya copyWithCompanion(TabelPesananBiayaCompanion data) {
    return PesananBiaya(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      nama: data.nama.present ? data.nama.value : this.nama,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      pesananId: data.pesananId.present ? data.pesananId.value : this.pesananId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PesananBiaya(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('urutan: $urutan, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah, ')
          ..write('pesananId: $pesananId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    urutan,
    nama,
    jumlah,
    pesananId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PesananBiaya &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.urutan == this.urutan &&
          other.nama == this.nama &&
          other.jumlah == this.jumlah &&
          other.pesananId == this.pesananId);
}

class TabelPesananBiayaCompanion extends UpdateCompanion<PesananBiaya> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<int> urutan;
  final Value<String> nama;
  final Value<int> jumlah;
  final Value<String> pesananId;
  final Value<int> rowid;
  const TabelPesananBiayaCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.urutan = const Value.absent(),
    this.nama = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.pesananId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPesananBiayaCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required int urutan,
    required String nama,
    required int jumlah,
    required String pesananId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       urutan = Value(urutan),
       nama = Value(nama),
       jumlah = Value(jumlah),
       pesananId = Value(pesananId);
  static Insertable<PesananBiaya> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<int>? urutan,
    Expression<String>? nama,
    Expression<int>? jumlah,
    Expression<String>? pesananId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (urutan != null) 'urutan': urutan,
      if (nama != null) 'nama': nama,
      if (jumlah != null) 'jumlah': jumlah,
      if (pesananId != null) 'pesanan_id': pesananId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPesananBiayaCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<int>? urutan,
    Value<String>? nama,
    Value<int>? jumlah,
    Value<String>? pesananId,
    Value<int>? rowid,
  }) {
    return TabelPesananBiayaCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      urutan: urutan ?? this.urutan,
      nama: nama ?? this.nama,
      jumlah: jumlah ?? this.jumlah,
      pesananId: pesananId ?? this.pesananId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPesananBiayaTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPesananBiayaTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPesananBiayaTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (pesananId.present) {
      map['pesanan_id'] = Variable<String>(pesananId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPesananBiayaCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('urutan: $urutan, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah, ')
          ..write('pesananId: $pesananId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelKeranjangTable extends TabelKeranjang
    with TableInfo<$TabelKeranjangTable, Keranjang> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelKeranjangTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<JenisPesanan, String> jenis =
      GeneratedColumn<String>(
        'jenis',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<JenisPesanan>($TabelKeranjangTable.$converterjenis);
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mejaMeta = const VerificationMeta('meja');
  @override
  late final GeneratedColumn<String> meja = GeneratedColumn<String>(
    'meja',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pelangganIdMeta = const VerificationMeta(
    'pelangganId',
  );
  @override
  late final GeneratedColumn<String> pelangganId = GeneratedColumn<String>(
    'pelanggan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pelanggan (id)',
    ),
  );
  static const VerificationMeta _namaDiskonMeta = const VerificationMeta(
    'namaDiskon',
  );
  @override
  late final GeneratedColumn<String> namaDiskon = GeneratedColumn<String>(
    'nama_diskon',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonPersenMeta = const VerificationMeta(
    'diskonPersen',
  );
  @override
  late final GeneratedColumn<int> diskonPersen = GeneratedColumn<int>(
    'diskon_persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonRupiahMeta = const VerificationMeta(
    'diskonRupiah',
  );
  @override
  late final GeneratedColumn<int> diskonRupiah = GeneratedColumn<int>(
    'diskon_rupiah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _layananPersenMeta = const VerificationMeta(
    'layananPersen',
  );
  @override
  late final GeneratedColumn<int> layananPersen = GeneratedColumn<int>(
    'layanan_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _namaPajakMeta = const VerificationMeta(
    'namaPajak',
  );
  @override
  late final GeneratedColumn<String> namaPajak = GeneratedColumn<String>(
    'nama_pajak',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pajakPersenMeta = const VerificationMeta(
    'pajakPersen',
  );
  @override
  late final GeneratedColumn<int> pajakPersen = GeneratedColumn<int>(
    'pajak_persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perangkat (id)',
    ),
  );
  static const VerificationMeta _pesananIdMeta = const VerificationMeta(
    'pesananId',
  );
  @override
  late final GeneratedColumn<String> pesananId = GeneratedColumn<String>(
    'pesanan_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES pesanan_tertahan (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    jenis,
    nama,
    meja,
    catatan,
    pelangganId,
    namaDiskon,
    diskonPersen,
    diskonRupiah,
    layananPersen,
    namaPajak,
    pajakPersen,
    perangkatId,
    pesananId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'keranjang';
  @override
  VerificationContext validateIntegrity(
    Insertable<Keranjang> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    }
    if (data.containsKey('meja')) {
      context.handle(
        _mejaMeta,
        meja.isAcceptableOrUnknown(data['meja']!, _mejaMeta),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('pelanggan_id')) {
      context.handle(
        _pelangganIdMeta,
        pelangganId.isAcceptableOrUnknown(
          data['pelanggan_id']!,
          _pelangganIdMeta,
        ),
      );
    }
    if (data.containsKey('nama_diskon')) {
      context.handle(
        _namaDiskonMeta,
        namaDiskon.isAcceptableOrUnknown(data['nama_diskon']!, _namaDiskonMeta),
      );
    }
    if (data.containsKey('diskon_persen')) {
      context.handle(
        _diskonPersenMeta,
        diskonPersen.isAcceptableOrUnknown(
          data['diskon_persen']!,
          _diskonPersenMeta,
        ),
      );
    }
    if (data.containsKey('diskon_rupiah')) {
      context.handle(
        _diskonRupiahMeta,
        diskonRupiah.isAcceptableOrUnknown(
          data['diskon_rupiah']!,
          _diskonRupiahMeta,
        ),
      );
    }
    if (data.containsKey('layanan_persen')) {
      context.handle(
        _layananPersenMeta,
        layananPersen.isAcceptableOrUnknown(
          data['layanan_persen']!,
          _layananPersenMeta,
        ),
      );
    }
    if (data.containsKey('nama_pajak')) {
      context.handle(
        _namaPajakMeta,
        namaPajak.isAcceptableOrUnknown(data['nama_pajak']!, _namaPajakMeta),
      );
    }
    if (data.containsKey('pajak_persen')) {
      context.handle(
        _pajakPersenMeta,
        pajakPersen.isAcceptableOrUnknown(
          data['pajak_persen']!,
          _pajakPersenMeta,
        ),
      );
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    if (data.containsKey('pesanan_id')) {
      context.handle(
        _pesananIdMeta,
        pesananId.isAcceptableOrUnknown(data['pesanan_id']!, _pesananIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perangkatId};
  @override
  Keranjang map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Keranjang(
      jenis: $TabelKeranjangTable.$converterjenis.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}jenis'],
        )!,
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      ),
      meja: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meja'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      pelangganId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pelanggan_id'],
      ),
      namaDiskon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_diskon'],
      ),
      diskonPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_persen'],
      ),
      diskonRupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_rupiah'],
      ),
      layananPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}layanan_persen'],
      )!,
      namaPajak: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama_pajak'],
      ),
      pajakPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pajak_persen'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
      pesananId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pesanan_id'],
      ),
    );
  }

  @override
  $TabelKeranjangTable createAlias(String alias) {
    return $TabelKeranjangTable(attachedDatabase, alias);
  }

  static TypeConverter<JenisPesanan, String> $converterjenis =
      const PengubahKode(JenisPesanan.values, cadangan: JenisPesanan.umum);
  @override
  bool get isStrict => true;
}

class Keranjang extends DataClass implements Insertable<Keranjang> {
  final JenisPesanan jenis;
  final String? nama;
  final String? meja;
  final String? catatan;
  final String? pelangganId;
  final String? namaDiskon;
  final int? diskonPersen;
  final int? diskonRupiah;
  final int layananPersen;
  final String? namaPajak;
  final int pajakPersen;
  final String perangkatId;

  /// Pesanan tertahan yang sedang dibuka. Kosong berarti jualan baru.
  final String? pesananId;
  const Keranjang({
    required this.jenis,
    this.nama,
    this.meja,
    this.catatan,
    this.pelangganId,
    this.namaDiskon,
    this.diskonPersen,
    this.diskonRupiah,
    required this.layananPersen,
    this.namaPajak,
    required this.pajakPersen,
    required this.perangkatId,
    this.pesananId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['jenis'] = Variable<String>(
        $TabelKeranjangTable.$converterjenis.toSql(jenis),
      );
    }
    if (!nullToAbsent || nama != null) {
      map['nama'] = Variable<String>(nama);
    }
    if (!nullToAbsent || meja != null) {
      map['meja'] = Variable<String>(meja);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    if (!nullToAbsent || pelangganId != null) {
      map['pelanggan_id'] = Variable<String>(pelangganId);
    }
    if (!nullToAbsent || namaDiskon != null) {
      map['nama_diskon'] = Variable<String>(namaDiskon);
    }
    if (!nullToAbsent || diskonPersen != null) {
      map['diskon_persen'] = Variable<int>(diskonPersen);
    }
    if (!nullToAbsent || diskonRupiah != null) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah);
    }
    map['layanan_persen'] = Variable<int>(layananPersen);
    if (!nullToAbsent || namaPajak != null) {
      map['nama_pajak'] = Variable<String>(namaPajak);
    }
    map['pajak_persen'] = Variable<int>(pajakPersen);
    map['perangkat_id'] = Variable<String>(perangkatId);
    if (!nullToAbsent || pesananId != null) {
      map['pesanan_id'] = Variable<String>(pesananId);
    }
    return map;
  }

  TabelKeranjangCompanion toCompanion(bool nullToAbsent) {
    return TabelKeranjangCompanion(
      jenis: Value(jenis),
      nama: nama == null && nullToAbsent ? const Value.absent() : Value(nama),
      meja: meja == null && nullToAbsent ? const Value.absent() : Value(meja),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      pelangganId: pelangganId == null && nullToAbsent
          ? const Value.absent()
          : Value(pelangganId),
      namaDiskon: namaDiskon == null && nullToAbsent
          ? const Value.absent()
          : Value(namaDiskon),
      diskonPersen: diskonPersen == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonPersen),
      diskonRupiah: diskonRupiah == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonRupiah),
      layananPersen: Value(layananPersen),
      namaPajak: namaPajak == null && nullToAbsent
          ? const Value.absent()
          : Value(namaPajak),
      pajakPersen: Value(pajakPersen),
      perangkatId: Value(perangkatId),
      pesananId: pesananId == null && nullToAbsent
          ? const Value.absent()
          : Value(pesananId),
    );
  }

  factory Keranjang.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Keranjang(
      jenis: serializer.fromJson<JenisPesanan>(json['jenis']),
      nama: serializer.fromJson<String?>(json['nama']),
      meja: serializer.fromJson<String?>(json['meja']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      pelangganId: serializer.fromJson<String?>(json['pelangganId']),
      namaDiskon: serializer.fromJson<String?>(json['namaDiskon']),
      diskonPersen: serializer.fromJson<int?>(json['diskonPersen']),
      diskonRupiah: serializer.fromJson<int?>(json['diskonRupiah']),
      layananPersen: serializer.fromJson<int>(json['layananPersen']),
      namaPajak: serializer.fromJson<String?>(json['namaPajak']),
      pajakPersen: serializer.fromJson<int>(json['pajakPersen']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
      pesananId: serializer.fromJson<String?>(json['pesananId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'jenis': serializer.toJson<JenisPesanan>(jenis),
      'nama': serializer.toJson<String?>(nama),
      'meja': serializer.toJson<String?>(meja),
      'catatan': serializer.toJson<String?>(catatan),
      'pelangganId': serializer.toJson<String?>(pelangganId),
      'namaDiskon': serializer.toJson<String?>(namaDiskon),
      'diskonPersen': serializer.toJson<int?>(diskonPersen),
      'diskonRupiah': serializer.toJson<int?>(diskonRupiah),
      'layananPersen': serializer.toJson<int>(layananPersen),
      'namaPajak': serializer.toJson<String?>(namaPajak),
      'pajakPersen': serializer.toJson<int>(pajakPersen),
      'perangkatId': serializer.toJson<String>(perangkatId),
      'pesananId': serializer.toJson<String?>(pesananId),
    };
  }

  Keranjang copyWith({
    JenisPesanan? jenis,
    Value<String?> nama = const Value.absent(),
    Value<String?> meja = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
    Value<String?> pelangganId = const Value.absent(),
    Value<String?> namaDiskon = const Value.absent(),
    Value<int?> diskonPersen = const Value.absent(),
    Value<int?> diskonRupiah = const Value.absent(),
    int? layananPersen,
    Value<String?> namaPajak = const Value.absent(),
    int? pajakPersen,
    String? perangkatId,
    Value<String?> pesananId = const Value.absent(),
  }) => Keranjang(
    jenis: jenis ?? this.jenis,
    nama: nama.present ? nama.value : this.nama,
    meja: meja.present ? meja.value : this.meja,
    catatan: catatan.present ? catatan.value : this.catatan,
    pelangganId: pelangganId.present ? pelangganId.value : this.pelangganId,
    namaDiskon: namaDiskon.present ? namaDiskon.value : this.namaDiskon,
    diskonPersen: diskonPersen.present ? diskonPersen.value : this.diskonPersen,
    diskonRupiah: diskonRupiah.present ? diskonRupiah.value : this.diskonRupiah,
    layananPersen: layananPersen ?? this.layananPersen,
    namaPajak: namaPajak.present ? namaPajak.value : this.namaPajak,
    pajakPersen: pajakPersen ?? this.pajakPersen,
    perangkatId: perangkatId ?? this.perangkatId,
    pesananId: pesananId.present ? pesananId.value : this.pesananId,
  );
  Keranjang copyWithCompanion(TabelKeranjangCompanion data) {
    return Keranjang(
      jenis: data.jenis.present ? data.jenis.value : this.jenis,
      nama: data.nama.present ? data.nama.value : this.nama,
      meja: data.meja.present ? data.meja.value : this.meja,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      pelangganId: data.pelangganId.present
          ? data.pelangganId.value
          : this.pelangganId,
      namaDiskon: data.namaDiskon.present
          ? data.namaDiskon.value
          : this.namaDiskon,
      diskonPersen: data.diskonPersen.present
          ? data.diskonPersen.value
          : this.diskonPersen,
      diskonRupiah: data.diskonRupiah.present
          ? data.diskonRupiah.value
          : this.diskonRupiah,
      layananPersen: data.layananPersen.present
          ? data.layananPersen.value
          : this.layananPersen,
      namaPajak: data.namaPajak.present ? data.namaPajak.value : this.namaPajak,
      pajakPersen: data.pajakPersen.present
          ? data.pajakPersen.value
          : this.pajakPersen,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
      pesananId: data.pesananId.present ? data.pesananId.value : this.pesananId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Keranjang(')
          ..write('jenis: $jenis, ')
          ..write('nama: $nama, ')
          ..write('meja: $meja, ')
          ..write('catatan: $catatan, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('namaDiskon: $namaDiskon, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('layananPersen: $layananPersen, ')
          ..write('namaPajak: $namaPajak, ')
          ..write('pajakPersen: $pajakPersen, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('pesananId: $pesananId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    jenis,
    nama,
    meja,
    catatan,
    pelangganId,
    namaDiskon,
    diskonPersen,
    diskonRupiah,
    layananPersen,
    namaPajak,
    pajakPersen,
    perangkatId,
    pesananId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Keranjang &&
          other.jenis == this.jenis &&
          other.nama == this.nama &&
          other.meja == this.meja &&
          other.catatan == this.catatan &&
          other.pelangganId == this.pelangganId &&
          other.namaDiskon == this.namaDiskon &&
          other.diskonPersen == this.diskonPersen &&
          other.diskonRupiah == this.diskonRupiah &&
          other.layananPersen == this.layananPersen &&
          other.namaPajak == this.namaPajak &&
          other.pajakPersen == this.pajakPersen &&
          other.perangkatId == this.perangkatId &&
          other.pesananId == this.pesananId);
}

class TabelKeranjangCompanion extends UpdateCompanion<Keranjang> {
  final Value<JenisPesanan> jenis;
  final Value<String?> nama;
  final Value<String?> meja;
  final Value<String?> catatan;
  final Value<String?> pelangganId;
  final Value<String?> namaDiskon;
  final Value<int?> diskonPersen;
  final Value<int?> diskonRupiah;
  final Value<int> layananPersen;
  final Value<String?> namaPajak;
  final Value<int> pajakPersen;
  final Value<String> perangkatId;
  final Value<String?> pesananId;
  final Value<int> rowid;
  const TabelKeranjangCompanion({
    this.jenis = const Value.absent(),
    this.nama = const Value.absent(),
    this.meja = const Value.absent(),
    this.catatan = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.namaDiskon = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.layananPersen = const Value.absent(),
    this.namaPajak = const Value.absent(),
    this.pajakPersen = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.pesananId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelKeranjangCompanion.insert({
    required JenisPesanan jenis,
    this.nama = const Value.absent(),
    this.meja = const Value.absent(),
    this.catatan = const Value.absent(),
    this.pelangganId = const Value.absent(),
    this.namaDiskon = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.layananPersen = const Value.absent(),
    this.namaPajak = const Value.absent(),
    this.pajakPersen = const Value.absent(),
    required String perangkatId,
    this.pesananId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : jenis = Value(jenis),
       perangkatId = Value(perangkatId);
  static Insertable<Keranjang> custom({
    Expression<String>? jenis,
    Expression<String>? nama,
    Expression<String>? meja,
    Expression<String>? catatan,
    Expression<String>? pelangganId,
    Expression<String>? namaDiskon,
    Expression<int>? diskonPersen,
    Expression<int>? diskonRupiah,
    Expression<int>? layananPersen,
    Expression<String>? namaPajak,
    Expression<int>? pajakPersen,
    Expression<String>? perangkatId,
    Expression<String>? pesananId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (jenis != null) 'jenis': jenis,
      if (nama != null) 'nama': nama,
      if (meja != null) 'meja': meja,
      if (catatan != null) 'catatan': catatan,
      if (pelangganId != null) 'pelanggan_id': pelangganId,
      if (namaDiskon != null) 'nama_diskon': namaDiskon,
      if (diskonPersen != null) 'diskon_persen': diskonPersen,
      if (diskonRupiah != null) 'diskon_rupiah': diskonRupiah,
      if (layananPersen != null) 'layanan_persen': layananPersen,
      if (namaPajak != null) 'nama_pajak': namaPajak,
      if (pajakPersen != null) 'pajak_persen': pajakPersen,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (pesananId != null) 'pesanan_id': pesananId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelKeranjangCompanion copyWith({
    Value<JenisPesanan>? jenis,
    Value<String?>? nama,
    Value<String?>? meja,
    Value<String?>? catatan,
    Value<String?>? pelangganId,
    Value<String?>? namaDiskon,
    Value<int?>? diskonPersen,
    Value<int?>? diskonRupiah,
    Value<int>? layananPersen,
    Value<String?>? namaPajak,
    Value<int>? pajakPersen,
    Value<String>? perangkatId,
    Value<String?>? pesananId,
    Value<int>? rowid,
  }) {
    return TabelKeranjangCompanion(
      jenis: jenis ?? this.jenis,
      nama: nama ?? this.nama,
      meja: meja ?? this.meja,
      catatan: catatan ?? this.catatan,
      pelangganId: pelangganId ?? this.pelangganId,
      namaDiskon: namaDiskon ?? this.namaDiskon,
      diskonPersen: diskonPersen ?? this.diskonPersen,
      diskonRupiah: diskonRupiah ?? this.diskonRupiah,
      layananPersen: layananPersen ?? this.layananPersen,
      namaPajak: namaPajak ?? this.namaPajak,
      pajakPersen: pajakPersen ?? this.pajakPersen,
      perangkatId: perangkatId ?? this.perangkatId,
      pesananId: pesananId ?? this.pesananId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (jenis.present) {
      map['jenis'] = Variable<String>(
        $TabelKeranjangTable.$converterjenis.toSql(jenis.value),
      );
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (meja.present) {
      map['meja'] = Variable<String>(meja.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (pelangganId.present) {
      map['pelanggan_id'] = Variable<String>(pelangganId.value);
    }
    if (namaDiskon.present) {
      map['nama_diskon'] = Variable<String>(namaDiskon.value);
    }
    if (diskonPersen.present) {
      map['diskon_persen'] = Variable<int>(diskonPersen.value);
    }
    if (diskonRupiah.present) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah.value);
    }
    if (layananPersen.present) {
      map['layanan_persen'] = Variable<int>(layananPersen.value);
    }
    if (namaPajak.present) {
      map['nama_pajak'] = Variable<String>(namaPajak.value);
    }
    if (pajakPersen.present) {
      map['pajak_persen'] = Variable<int>(pajakPersen.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (pesananId.present) {
      map['pesanan_id'] = Variable<String>(pesananId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelKeranjangCompanion(')
          ..write('jenis: $jenis, ')
          ..write('nama: $nama, ')
          ..write('meja: $meja, ')
          ..write('catatan: $catatan, ')
          ..write('pelangganId: $pelangganId, ')
          ..write('namaDiskon: $namaDiskon, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('layananPersen: $layananPersen, ')
          ..write('namaPajak: $namaPajak, ')
          ..write('pajakPersen: $pajakPersen, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('pesananId: $pesananId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelKeranjangBarisTable extends TabelKeranjangBaris
    with TableInfo<$TabelKeranjangBarisTable, KeranjangBaris> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelKeranjangBarisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _barangIdMeta = const VerificationMeta(
    'barangId',
  );
  @override
  late final GeneratedColumn<String> barangId = GeneratedColumn<String>(
    'barang_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES barang (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _satuanMeta = const VerificationMeta('satuan');
  @override
  late final GeneratedColumn<String> satuan = GeneratedColumn<String>(
    'satuan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isiMeta = const VerificationMeta('isi');
  @override
  late final GeneratedColumn<int> isi = GeneratedColumn<int>(
    'isi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaMeta = const VerificationMeta('harga');
  @override
  late final GeneratedColumn<int> harga = GeneratedColumn<int>(
    'harga',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hargaAsalMeta = const VerificationMeta(
    'hargaAsal',
  );
  @override
  late final GeneratedColumn<int> hargaAsal = GeneratedColumn<int>(
    'harga_asal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nominalMeta = const VerificationMeta(
    'nominal',
  );
  @override
  late final GeneratedColumn<int> nominal = GeneratedColumn<int>(
    'nominal',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonPersenMeta = const VerificationMeta(
    'diskonPersen',
  );
  @override
  late final GeneratedColumn<int> diskonPersen = GeneratedColumn<int>(
    'diskon_persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diskonRupiahMeta = const VerificationMeta(
    'diskonRupiah',
  );
  @override
  late final GeneratedColumn<int> diskonRupiah = GeneratedColumn<int>(
    'diskon_rupiah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _catatanMeta = const VerificationMeta(
    'catatan',
  );
  @override
  late final GeneratedColumn<String> catatan = GeneratedColumn<String>(
    'catatan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES keranjang (perangkat_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    urutan,
    barangId,
    nama,
    satuan,
    isi,
    jumlah,
    harga,
    hargaAsal,
    nominal,
    diskonPersen,
    diskonRupiah,
    catatan,
    perangkatId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'keranjang_baris';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeranjangBaris> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('barang_id')) {
      context.handle(
        _barangIdMeta,
        barangId.isAcceptableOrUnknown(data['barang_id']!, _barangIdMeta),
      );
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('satuan')) {
      context.handle(
        _satuanMeta,
        satuan.isAcceptableOrUnknown(data['satuan']!, _satuanMeta),
      );
    }
    if (data.containsKey('isi')) {
      context.handle(
        _isiMeta,
        isi.isAcceptableOrUnknown(data['isi']!, _isiMeta),
      );
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('harga')) {
      context.handle(
        _hargaMeta,
        harga.isAcceptableOrUnknown(data['harga']!, _hargaMeta),
      );
    } else if (isInserting) {
      context.missing(_hargaMeta);
    }
    if (data.containsKey('harga_asal')) {
      context.handle(
        _hargaAsalMeta,
        hargaAsal.isAcceptableOrUnknown(data['harga_asal']!, _hargaAsalMeta),
      );
    }
    if (data.containsKey('nominal')) {
      context.handle(
        _nominalMeta,
        nominal.isAcceptableOrUnknown(data['nominal']!, _nominalMeta),
      );
    }
    if (data.containsKey('diskon_persen')) {
      context.handle(
        _diskonPersenMeta,
        diskonPersen.isAcceptableOrUnknown(
          data['diskon_persen']!,
          _diskonPersenMeta,
        ),
      );
    }
    if (data.containsKey('diskon_rupiah')) {
      context.handle(
        _diskonRupiahMeta,
        diskonRupiah.isAcceptableOrUnknown(
          data['diskon_rupiah']!,
          _diskonRupiahMeta,
        ),
      );
    }
    if (data.containsKey('catatan')) {
      context.handle(
        _catatanMeta,
        catatan.isAcceptableOrUnknown(data['catatan']!, _catatanMeta),
      );
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perangkatId, urutan};
  @override
  KeranjangBaris map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeranjangBaris(
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      barangId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barang_id'],
      ),
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      satuan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}satuan'],
      ),
      isi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}isi'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      harga: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga'],
      )!,
      hargaAsal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}harga_asal'],
      ),
      nominal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal'],
      ),
      diskonPersen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_persen'],
      ),
      diskonRupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}diskon_rupiah'],
      ),
      catatan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catatan'],
      ),
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
    );
  }

  @override
  $TabelKeranjangBarisTable createAlias(String alias) {
    return $TabelKeranjangBarisTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class KeranjangBaris extends DataClass implements Insertable<KeranjangBaris> {
  final int urutan;

  /// Kosong untuk "Ketik harga saja".
  final String? barangId;
  final String nama;
  final String? satuan;
  final int isi;

  /// Per seribu, dalam [satuan].
  final int jumlah;

  /// Rupiah per [satuan].
  final int harga;

  /// Harga sebelum diganti kasir. Kosong berarti bukan harga sementara.
  final int? hargaAsal;

  /// Rupiah yang diketik di "Jual menurut nominal". Yang ditagih tepat sebesar
  /// ini, karena [jumlah] sudah dibulatkan.
  final int? nominal;
  final int? diskonPersen;
  final int? diskonRupiah;
  final String? catatan;
  final String perangkatId;
  const KeranjangBaris({
    required this.urutan,
    this.barangId,
    required this.nama,
    this.satuan,
    required this.isi,
    required this.jumlah,
    required this.harga,
    this.hargaAsal,
    this.nominal,
    this.diskonPersen,
    this.diskonRupiah,
    this.catatan,
    required this.perangkatId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['urutan'] = Variable<int>(urutan);
    if (!nullToAbsent || barangId != null) {
      map['barang_id'] = Variable<String>(barangId);
    }
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || satuan != null) {
      map['satuan'] = Variable<String>(satuan);
    }
    map['isi'] = Variable<int>(isi);
    map['jumlah'] = Variable<int>(jumlah);
    map['harga'] = Variable<int>(harga);
    if (!nullToAbsent || hargaAsal != null) {
      map['harga_asal'] = Variable<int>(hargaAsal);
    }
    if (!nullToAbsent || nominal != null) {
      map['nominal'] = Variable<int>(nominal);
    }
    if (!nullToAbsent || diskonPersen != null) {
      map['diskon_persen'] = Variable<int>(diskonPersen);
    }
    if (!nullToAbsent || diskonRupiah != null) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah);
    }
    if (!nullToAbsent || catatan != null) {
      map['catatan'] = Variable<String>(catatan);
    }
    map['perangkat_id'] = Variable<String>(perangkatId);
    return map;
  }

  TabelKeranjangBarisCompanion toCompanion(bool nullToAbsent) {
    return TabelKeranjangBarisCompanion(
      urutan: Value(urutan),
      barangId: barangId == null && nullToAbsent
          ? const Value.absent()
          : Value(barangId),
      nama: Value(nama),
      satuan: satuan == null && nullToAbsent
          ? const Value.absent()
          : Value(satuan),
      isi: Value(isi),
      jumlah: Value(jumlah),
      harga: Value(harga),
      hargaAsal: hargaAsal == null && nullToAbsent
          ? const Value.absent()
          : Value(hargaAsal),
      nominal: nominal == null && nullToAbsent
          ? const Value.absent()
          : Value(nominal),
      diskonPersen: diskonPersen == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonPersen),
      diskonRupiah: diskonRupiah == null && nullToAbsent
          ? const Value.absent()
          : Value(diskonRupiah),
      catatan: catatan == null && nullToAbsent
          ? const Value.absent()
          : Value(catatan),
      perangkatId: Value(perangkatId),
    );
  }

  factory KeranjangBaris.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeranjangBaris(
      urutan: serializer.fromJson<int>(json['urutan']),
      barangId: serializer.fromJson<String?>(json['barangId']),
      nama: serializer.fromJson<String>(json['nama']),
      satuan: serializer.fromJson<String?>(json['satuan']),
      isi: serializer.fromJson<int>(json['isi']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      harga: serializer.fromJson<int>(json['harga']),
      hargaAsal: serializer.fromJson<int?>(json['hargaAsal']),
      nominal: serializer.fromJson<int?>(json['nominal']),
      diskonPersen: serializer.fromJson<int?>(json['diskonPersen']),
      diskonRupiah: serializer.fromJson<int?>(json['diskonRupiah']),
      catatan: serializer.fromJson<String?>(json['catatan']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'urutan': serializer.toJson<int>(urutan),
      'barangId': serializer.toJson<String?>(barangId),
      'nama': serializer.toJson<String>(nama),
      'satuan': serializer.toJson<String?>(satuan),
      'isi': serializer.toJson<int>(isi),
      'jumlah': serializer.toJson<int>(jumlah),
      'harga': serializer.toJson<int>(harga),
      'hargaAsal': serializer.toJson<int?>(hargaAsal),
      'nominal': serializer.toJson<int?>(nominal),
      'diskonPersen': serializer.toJson<int?>(diskonPersen),
      'diskonRupiah': serializer.toJson<int?>(diskonRupiah),
      'catatan': serializer.toJson<String?>(catatan),
      'perangkatId': serializer.toJson<String>(perangkatId),
    };
  }

  KeranjangBaris copyWith({
    int? urutan,
    Value<String?> barangId = const Value.absent(),
    String? nama,
    Value<String?> satuan = const Value.absent(),
    int? isi,
    int? jumlah,
    int? harga,
    Value<int?> hargaAsal = const Value.absent(),
    Value<int?> nominal = const Value.absent(),
    Value<int?> diskonPersen = const Value.absent(),
    Value<int?> diskonRupiah = const Value.absent(),
    Value<String?> catatan = const Value.absent(),
    String? perangkatId,
  }) => KeranjangBaris(
    urutan: urutan ?? this.urutan,
    barangId: barangId.present ? barangId.value : this.barangId,
    nama: nama ?? this.nama,
    satuan: satuan.present ? satuan.value : this.satuan,
    isi: isi ?? this.isi,
    jumlah: jumlah ?? this.jumlah,
    harga: harga ?? this.harga,
    hargaAsal: hargaAsal.present ? hargaAsal.value : this.hargaAsal,
    nominal: nominal.present ? nominal.value : this.nominal,
    diskonPersen: diskonPersen.present ? diskonPersen.value : this.diskonPersen,
    diskonRupiah: diskonRupiah.present ? diskonRupiah.value : this.diskonRupiah,
    catatan: catatan.present ? catatan.value : this.catatan,
    perangkatId: perangkatId ?? this.perangkatId,
  );
  KeranjangBaris copyWithCompanion(TabelKeranjangBarisCompanion data) {
    return KeranjangBaris(
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      barangId: data.barangId.present ? data.barangId.value : this.barangId,
      nama: data.nama.present ? data.nama.value : this.nama,
      satuan: data.satuan.present ? data.satuan.value : this.satuan,
      isi: data.isi.present ? data.isi.value : this.isi,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      harga: data.harga.present ? data.harga.value : this.harga,
      hargaAsal: data.hargaAsal.present ? data.hargaAsal.value : this.hargaAsal,
      nominal: data.nominal.present ? data.nominal.value : this.nominal,
      diskonPersen: data.diskonPersen.present
          ? data.diskonPersen.value
          : this.diskonPersen,
      diskonRupiah: data.diskonRupiah.present
          ? data.diskonRupiah.value
          : this.diskonRupiah,
      catatan: data.catatan.present ? data.catatan.value : this.catatan,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeranjangBaris(')
          ..write('urutan: $urutan, ')
          ..write('barangId: $barangId, ')
          ..write('nama: $nama, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('jumlah: $jumlah, ')
          ..write('harga: $harga, ')
          ..write('hargaAsal: $hargaAsal, ')
          ..write('nominal: $nominal, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('catatan: $catatan, ')
          ..write('perangkatId: $perangkatId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    urutan,
    barangId,
    nama,
    satuan,
    isi,
    jumlah,
    harga,
    hargaAsal,
    nominal,
    diskonPersen,
    diskonRupiah,
    catatan,
    perangkatId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeranjangBaris &&
          other.urutan == this.urutan &&
          other.barangId == this.barangId &&
          other.nama == this.nama &&
          other.satuan == this.satuan &&
          other.isi == this.isi &&
          other.jumlah == this.jumlah &&
          other.harga == this.harga &&
          other.hargaAsal == this.hargaAsal &&
          other.nominal == this.nominal &&
          other.diskonPersen == this.diskonPersen &&
          other.diskonRupiah == this.diskonRupiah &&
          other.catatan == this.catatan &&
          other.perangkatId == this.perangkatId);
}

class TabelKeranjangBarisCompanion extends UpdateCompanion<KeranjangBaris> {
  final Value<int> urutan;
  final Value<String?> barangId;
  final Value<String> nama;
  final Value<String?> satuan;
  final Value<int> isi;
  final Value<int> jumlah;
  final Value<int> harga;
  final Value<int?> hargaAsal;
  final Value<int?> nominal;
  final Value<int?> diskonPersen;
  final Value<int?> diskonRupiah;
  final Value<String?> catatan;
  final Value<String> perangkatId;
  final Value<int> rowid;
  const TabelKeranjangBarisCompanion({
    this.urutan = const Value.absent(),
    this.barangId = const Value.absent(),
    this.nama = const Value.absent(),
    this.satuan = const Value.absent(),
    this.isi = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.harga = const Value.absent(),
    this.hargaAsal = const Value.absent(),
    this.nominal = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.catatan = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelKeranjangBarisCompanion.insert({
    required int urutan,
    this.barangId = const Value.absent(),
    required String nama,
    this.satuan = const Value.absent(),
    this.isi = const Value.absent(),
    required int jumlah,
    required int harga,
    this.hargaAsal = const Value.absent(),
    this.nominal = const Value.absent(),
    this.diskonPersen = const Value.absent(),
    this.diskonRupiah = const Value.absent(),
    this.catatan = const Value.absent(),
    required String perangkatId,
    this.rowid = const Value.absent(),
  }) : urutan = Value(urutan),
       nama = Value(nama),
       jumlah = Value(jumlah),
       harga = Value(harga),
       perangkatId = Value(perangkatId);
  static Insertable<KeranjangBaris> custom({
    Expression<int>? urutan,
    Expression<String>? barangId,
    Expression<String>? nama,
    Expression<String>? satuan,
    Expression<int>? isi,
    Expression<int>? jumlah,
    Expression<int>? harga,
    Expression<int>? hargaAsal,
    Expression<int>? nominal,
    Expression<int>? diskonPersen,
    Expression<int>? diskonRupiah,
    Expression<String>? catatan,
    Expression<String>? perangkatId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (urutan != null) 'urutan': urutan,
      if (barangId != null) 'barang_id': barangId,
      if (nama != null) 'nama': nama,
      if (satuan != null) 'satuan': satuan,
      if (isi != null) 'isi': isi,
      if (jumlah != null) 'jumlah': jumlah,
      if (harga != null) 'harga': harga,
      if (hargaAsal != null) 'harga_asal': hargaAsal,
      if (nominal != null) 'nominal': nominal,
      if (diskonPersen != null) 'diskon_persen': diskonPersen,
      if (diskonRupiah != null) 'diskon_rupiah': diskonRupiah,
      if (catatan != null) 'catatan': catatan,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelKeranjangBarisCompanion copyWith({
    Value<int>? urutan,
    Value<String?>? barangId,
    Value<String>? nama,
    Value<String?>? satuan,
    Value<int>? isi,
    Value<int>? jumlah,
    Value<int>? harga,
    Value<int?>? hargaAsal,
    Value<int?>? nominal,
    Value<int?>? diskonPersen,
    Value<int?>? diskonRupiah,
    Value<String?>? catatan,
    Value<String>? perangkatId,
    Value<int>? rowid,
  }) {
    return TabelKeranjangBarisCompanion(
      urutan: urutan ?? this.urutan,
      barangId: barangId ?? this.barangId,
      nama: nama ?? this.nama,
      satuan: satuan ?? this.satuan,
      isi: isi ?? this.isi,
      jumlah: jumlah ?? this.jumlah,
      harga: harga ?? this.harga,
      hargaAsal: hargaAsal ?? this.hargaAsal,
      nominal: nominal ?? this.nominal,
      diskonPersen: diskonPersen ?? this.diskonPersen,
      diskonRupiah: diskonRupiah ?? this.diskonRupiah,
      catatan: catatan ?? this.catatan,
      perangkatId: perangkatId ?? this.perangkatId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (barangId.present) {
      map['barang_id'] = Variable<String>(barangId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (satuan.present) {
      map['satuan'] = Variable<String>(satuan.value);
    }
    if (isi.present) {
      map['isi'] = Variable<int>(isi.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (harga.present) {
      map['harga'] = Variable<int>(harga.value);
    }
    if (hargaAsal.present) {
      map['harga_asal'] = Variable<int>(hargaAsal.value);
    }
    if (nominal.present) {
      map['nominal'] = Variable<int>(nominal.value);
    }
    if (diskonPersen.present) {
      map['diskon_persen'] = Variable<int>(diskonPersen.value);
    }
    if (diskonRupiah.present) {
      map['diskon_rupiah'] = Variable<int>(diskonRupiah.value);
    }
    if (catatan.present) {
      map['catatan'] = Variable<String>(catatan.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelKeranjangBarisCompanion(')
          ..write('urutan: $urutan, ')
          ..write('barangId: $barangId, ')
          ..write('nama: $nama, ')
          ..write('satuan: $satuan, ')
          ..write('isi: $isi, ')
          ..write('jumlah: $jumlah, ')
          ..write('harga: $harga, ')
          ..write('hargaAsal: $hargaAsal, ')
          ..write('nominal: $nominal, ')
          ..write('diskonPersen: $diskonPersen, ')
          ..write('diskonRupiah: $diskonRupiah, ')
          ..write('catatan: $catatan, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelKeranjangBiayaTable extends TabelKeranjangBiaya
    with TableInfo<$TabelKeranjangBiayaTable, KeranjangBiaya> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelKeranjangBiayaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _urutanMeta = const VerificationMeta('urutan');
  @override
  late final GeneratedColumn<int> urutan = GeneratedColumn<int>(
    'urutan',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jumlahMeta = const VerificationMeta('jumlah');
  @override
  late final GeneratedColumn<int> jumlah = GeneratedColumn<int>(
    'jumlah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perangkatIdMeta = const VerificationMeta(
    'perangkatId',
  );
  @override
  late final GeneratedColumn<String> perangkatId = GeneratedColumn<String>(
    'perangkat_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES keranjang (perangkat_id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [urutan, nama, jumlah, perangkatId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'keranjang_biaya';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeranjangBiaya> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('urutan')) {
      context.handle(
        _urutanMeta,
        urutan.isAcceptableOrUnknown(data['urutan']!, _urutanMeta),
      );
    } else if (isInserting) {
      context.missing(_urutanMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('jumlah')) {
      context.handle(
        _jumlahMeta,
        jumlah.isAcceptableOrUnknown(data['jumlah']!, _jumlahMeta),
      );
    } else if (isInserting) {
      context.missing(_jumlahMeta);
    }
    if (data.containsKey('perangkat_id')) {
      context.handle(
        _perangkatIdMeta,
        perangkatId.isAcceptableOrUnknown(
          data['perangkat_id']!,
          _perangkatIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_perangkatIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perangkatId, urutan};
  @override
  KeranjangBiaya map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeranjangBiaya(
      urutan: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urutan'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      jumlah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}jumlah'],
      )!,
      perangkatId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perangkat_id'],
      )!,
    );
  }

  @override
  $TabelKeranjangBiayaTable createAlias(String alias) {
    return $TabelKeranjangBiayaTable(attachedDatabase, alias);
  }

  @override
  bool get isStrict => true;
}

class KeranjangBiaya extends DataClass implements Insertable<KeranjangBiaya> {
  final int urutan;
  final String nama;
  final int jumlah;
  final String perangkatId;
  const KeranjangBiaya({
    required this.urutan,
    required this.nama,
    required this.jumlah,
    required this.perangkatId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['urutan'] = Variable<int>(urutan);
    map['nama'] = Variable<String>(nama);
    map['jumlah'] = Variable<int>(jumlah);
    map['perangkat_id'] = Variable<String>(perangkatId);
    return map;
  }

  TabelKeranjangBiayaCompanion toCompanion(bool nullToAbsent) {
    return TabelKeranjangBiayaCompanion(
      urutan: Value(urutan),
      nama: Value(nama),
      jumlah: Value(jumlah),
      perangkatId: Value(perangkatId),
    );
  }

  factory KeranjangBiaya.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeranjangBiaya(
      urutan: serializer.fromJson<int>(json['urutan']),
      nama: serializer.fromJson<String>(json['nama']),
      jumlah: serializer.fromJson<int>(json['jumlah']),
      perangkatId: serializer.fromJson<String>(json['perangkatId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'urutan': serializer.toJson<int>(urutan),
      'nama': serializer.toJson<String>(nama),
      'jumlah': serializer.toJson<int>(jumlah),
      'perangkatId': serializer.toJson<String>(perangkatId),
    };
  }

  KeranjangBiaya copyWith({
    int? urutan,
    String? nama,
    int? jumlah,
    String? perangkatId,
  }) => KeranjangBiaya(
    urutan: urutan ?? this.urutan,
    nama: nama ?? this.nama,
    jumlah: jumlah ?? this.jumlah,
    perangkatId: perangkatId ?? this.perangkatId,
  );
  KeranjangBiaya copyWithCompanion(TabelKeranjangBiayaCompanion data) {
    return KeranjangBiaya(
      urutan: data.urutan.present ? data.urutan.value : this.urutan,
      nama: data.nama.present ? data.nama.value : this.nama,
      jumlah: data.jumlah.present ? data.jumlah.value : this.jumlah,
      perangkatId: data.perangkatId.present
          ? data.perangkatId.value
          : this.perangkatId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeranjangBiaya(')
          ..write('urutan: $urutan, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah, ')
          ..write('perangkatId: $perangkatId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(urutan, nama, jumlah, perangkatId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeranjangBiaya &&
          other.urutan == this.urutan &&
          other.nama == this.nama &&
          other.jumlah == this.jumlah &&
          other.perangkatId == this.perangkatId);
}

class TabelKeranjangBiayaCompanion extends UpdateCompanion<KeranjangBiaya> {
  final Value<int> urutan;
  final Value<String> nama;
  final Value<int> jumlah;
  final Value<String> perangkatId;
  final Value<int> rowid;
  const TabelKeranjangBiayaCompanion({
    this.urutan = const Value.absent(),
    this.nama = const Value.absent(),
    this.jumlah = const Value.absent(),
    this.perangkatId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelKeranjangBiayaCompanion.insert({
    required int urutan,
    required String nama,
    required int jumlah,
    required String perangkatId,
    this.rowid = const Value.absent(),
  }) : urutan = Value(urutan),
       nama = Value(nama),
       jumlah = Value(jumlah),
       perangkatId = Value(perangkatId);
  static Insertable<KeranjangBiaya> custom({
    Expression<int>? urutan,
    Expression<String>? nama,
    Expression<int>? jumlah,
    Expression<String>? perangkatId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (urutan != null) 'urutan': urutan,
      if (nama != null) 'nama': nama,
      if (jumlah != null) 'jumlah': jumlah,
      if (perangkatId != null) 'perangkat_id': perangkatId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelKeranjangBiayaCompanion copyWith({
    Value<int>? urutan,
    Value<String>? nama,
    Value<int>? jumlah,
    Value<String>? perangkatId,
    Value<int>? rowid,
  }) {
    return TabelKeranjangBiayaCompanion(
      urutan: urutan ?? this.urutan,
      nama: nama ?? this.nama,
      jumlah: jumlah ?? this.jumlah,
      perangkatId: perangkatId ?? this.perangkatId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (urutan.present) {
      map['urutan'] = Variable<int>(urutan.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (jumlah.present) {
      map['jumlah'] = Variable<int>(jumlah.value);
    }
    if (perangkatId.present) {
      map['perangkat_id'] = Variable<String>(perangkatId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelKeranjangBiayaCompanion(')
          ..write('urutan: $urutan, ')
          ..write('nama: $nama, ')
          ..write('jumlah: $jumlah, ')
          ..write('perangkatId: $perangkatId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelDiskonTable extends TabelDiskon
    with TableInfo<$TabelDiskonTable, Diskon> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelDiskonTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelDiskonTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelDiskonTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelDiskonTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _persenMeta = const VerificationMeta('persen');
  @override
  late final GeneratedColumn<int> persen = GeneratedColumn<int>(
    'persen',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rupiahMeta = const VerificationMeta('rupiah');
  @override
  late final GeneratedColumn<int> rupiah = GeneratedColumn<int>(
    'rupiah',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
    persen,
    rupiah,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'diskon';
  @override
  VerificationContext validateIntegrity(
    Insertable<Diskon> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('persen')) {
      context.handle(
        _persenMeta,
        persen.isAcceptableOrUnknown(data['persen']!, _persenMeta),
      );
    }
    if (data.containsKey('rupiah')) {
      context.handle(
        _rupiahMeta,
        rupiah.isAcceptableOrUnknown(data['rupiah']!, _rupiahMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Diskon map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Diskon(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelDiskonTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelDiskonTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelDiskonTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      persen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}persen'],
      ),
      rupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rupiah'],
      ),
    );
  }

  @override
  $TabelDiskonTable createAlias(String alias) {
    return $TabelDiskonTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Diskon extends DataClass implements Insertable<Diskon> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final String nama;
  final int? persen;
  final int? rupiah;
  const Diskon({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.nama,
    this.persen,
    this.rupiah,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelDiskonTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelDiskonTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelDiskonTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nama'] = Variable<String>(nama);
    if (!nullToAbsent || persen != null) {
      map['persen'] = Variable<int>(persen);
    }
    if (!nullToAbsent || rupiah != null) {
      map['rupiah'] = Variable<int>(rupiah);
    }
    return map;
  }

  TabelDiskonCompanion toCompanion(bool nullToAbsent) {
    return TabelDiskonCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      nama: Value(nama),
      persen: persen == null && nullToAbsent
          ? const Value.absent()
          : Value(persen),
      rupiah: rupiah == null && nullToAbsent
          ? const Value.absent()
          : Value(rupiah),
    );
  }

  factory Diskon.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Diskon(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      nama: serializer.fromJson<String>(json['nama']),
      persen: serializer.fromJson<int?>(json['persen']),
      rupiah: serializer.fromJson<int?>(json['rupiah']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'nama': serializer.toJson<String>(nama),
      'persen': serializer.toJson<int?>(persen),
      'rupiah': serializer.toJson<int?>(rupiah),
    };
  }

  Diskon copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? nama,
    Value<int?> persen = const Value.absent(),
    Value<int?> rupiah = const Value.absent(),
  }) => Diskon(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    nama: nama ?? this.nama,
    persen: persen.present ? persen.value : this.persen,
    rupiah: rupiah.present ? rupiah.value : this.rupiah,
  );
  Diskon copyWithCompanion(TabelDiskonCompanion data) {
    return Diskon(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      nama: data.nama.present ? data.nama.value : this.nama,
      persen: data.persen.present ? data.persen.value : this.persen,
      rupiah: data.rupiah.present ? data.rupiah.value : this.rupiah,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Diskon(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama, ')
          ..write('persen: $persen, ')
          ..write('rupiah: $rupiah')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
    persen,
    rupiah,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Diskon &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.nama == this.nama &&
          other.persen == this.persen &&
          other.rupiah == this.rupiah);
}

class TabelDiskonCompanion extends UpdateCompanion<Diskon> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> nama;
  final Value<int?> persen;
  final Value<int?> rupiah;
  final Value<int> rowid;
  const TabelDiskonCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.nama = const Value.absent(),
    this.persen = const Value.absent(),
    this.rupiah = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelDiskonCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String nama,
    this.persen = const Value.absent(),
    this.rupiah = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       nama = Value(nama);
  static Insertable<Diskon> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? nama,
    Expression<int>? persen,
    Expression<int>? rupiah,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (nama != null) 'nama': nama,
      if (persen != null) 'persen': persen,
      if (rupiah != null) 'rupiah': rupiah,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelDiskonCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? nama,
    Value<int?>? persen,
    Value<int?>? rupiah,
    Value<int>? rowid,
  }) {
    return TabelDiskonCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      nama: nama ?? this.nama,
      persen: persen ?? this.persen,
      rupiah: rupiah ?? this.rupiah,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelDiskonTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelDiskonTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelDiskonTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (persen.present) {
      map['persen'] = Variable<int>(persen.value);
    }
    if (rupiah.present) {
      map['rupiah'] = Variable<int>(rupiah.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelDiskonCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama, ')
          ..write('persen: $persen, ')
          ..write('rupiah: $rupiah, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPajakTable extends TabelPajak
    with TableInfo<$TabelPajakTable, Pajak> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPajakTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPajakTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPajakTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelPajakTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _persenMeta = const VerificationMeta('persen');
  @override
  late final GeneratedColumn<int> persen = GeneratedColumn<int>(
    'persen',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bawaanMeta = const VerificationMeta('bawaan');
  @override
  late final GeneratedColumn<bool> bawaan = GeneratedColumn<bool>(
    'bawaan',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bawaan" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
    persen,
    bawaan,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pajak';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pajak> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('persen')) {
      context.handle(
        _persenMeta,
        persen.isAcceptableOrUnknown(data['persen']!, _persenMeta),
      );
    } else if (isInserting) {
      context.missing(_persenMeta);
    }
    if (data.containsKey('bawaan')) {
      context.handle(
        _bawaanMeta,
        bawaan.isAcceptableOrUnknown(data['bawaan']!, _bawaanMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Pajak map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pajak(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelPajakTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPajakTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPajakTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      persen: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}persen'],
      )!,
      bawaan: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bawaan'],
      )!,
    );
  }

  @override
  $TabelPajakTable createAlias(String alias) {
    return $TabelPajakTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Pajak extends DataClass implements Insertable<Pajak> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final String nama;
  final int persen;

  /// Langsung dipakai di nota baru. Paling banyak satu per toko.
  final bool bawaan;
  const Pajak({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.nama,
    required this.persen,
    required this.bawaan,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPajakTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPajakTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPajakTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nama'] = Variable<String>(nama);
    map['persen'] = Variable<int>(persen);
    map['bawaan'] = Variable<bool>(bawaan);
    return map;
  }

  TabelPajakCompanion toCompanion(bool nullToAbsent) {
    return TabelPajakCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      nama: Value(nama),
      persen: Value(persen),
      bawaan: Value(bawaan),
    );
  }

  factory Pajak.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pajak(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      nama: serializer.fromJson<String>(json['nama']),
      persen: serializer.fromJson<int>(json['persen']),
      bawaan: serializer.fromJson<bool>(json['bawaan']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'nama': serializer.toJson<String>(nama),
      'persen': serializer.toJson<int>(persen),
      'bawaan': serializer.toJson<bool>(bawaan),
    };
  }

  Pajak copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? nama,
    int? persen,
    bool? bawaan,
  }) => Pajak(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    nama: nama ?? this.nama,
    persen: persen ?? this.persen,
    bawaan: bawaan ?? this.bawaan,
  );
  Pajak copyWithCompanion(TabelPajakCompanion data) {
    return Pajak(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      nama: data.nama.present ? data.nama.value : this.nama,
      persen: data.persen.present ? data.persen.value : this.persen,
      bawaan: data.bawaan.present ? data.bawaan.value : this.bawaan,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pajak(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama, ')
          ..write('persen: $persen, ')
          ..write('bawaan: $bawaan')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
    persen,
    bawaan,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pajak &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.nama == this.nama &&
          other.persen == this.persen &&
          other.bawaan == this.bawaan);
}

class TabelPajakCompanion extends UpdateCompanion<Pajak> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> nama;
  final Value<int> persen;
  final Value<bool> bawaan;
  final Value<int> rowid;
  const TabelPajakCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.nama = const Value.absent(),
    this.persen = const Value.absent(),
    this.bawaan = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPajakCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String nama,
    required int persen,
    this.bawaan = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       nama = Value(nama),
       persen = Value(persen);
  static Insertable<Pajak> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? nama,
    Expression<int>? persen,
    Expression<bool>? bawaan,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (nama != null) 'nama': nama,
      if (persen != null) 'persen': persen,
      if (bawaan != null) 'bawaan': bawaan,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPajakCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? nama,
    Value<int>? persen,
    Value<bool>? bawaan,
    Value<int>? rowid,
  }) {
    return TabelPajakCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      nama: nama ?? this.nama,
      persen: persen ?? this.persen,
      bawaan: bawaan ?? this.bawaan,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPajakTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPajakTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPajakTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (persen.present) {
      map['persen'] = Variable<int>(persen.value);
    }
    if (bawaan.present) {
      map['bawaan'] = Variable<bool>(bawaan.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPajakCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama, ')
          ..write('persen: $persen, ')
          ..write('bawaan: $bawaan, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelBiayaTable extends TabelBiaya
    with TableInfo<$TabelBiayaTable, Biaya> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelBiayaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelBiayaTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelBiayaTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelBiayaTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  static const VerificationMeta _tokoIdMeta = const VerificationMeta('tokoId');
  @override
  late final GeneratedColumn<String> tokoId = GeneratedColumn<String>(
    'toko_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES toko (id)',
    ),
  );
  static const VerificationMeta _namaMeta = const VerificationMeta('nama');
  @override
  late final GeneratedColumn<String> nama = GeneratedColumn<String>(
    'nama',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rupiahMeta = const VerificationMeta('rupiah');
  @override
  late final GeneratedColumn<int> rupiah = GeneratedColumn<int>(
    'rupiah',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _otomatisMeta = const VerificationMeta(
    'otomatis',
  );
  @override
  late final GeneratedColumn<bool> otomatis = GeneratedColumn<bool>(
    'otomatis',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("otomatis" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
    rupiah,
    otomatis,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'biaya';
  @override
  VerificationContext validateIntegrity(
    Insertable<Biaya> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('toko_id')) {
      context.handle(
        _tokoIdMeta,
        tokoId.isAcceptableOrUnknown(data['toko_id']!, _tokoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tokoIdMeta);
    }
    if (data.containsKey('nama')) {
      context.handle(
        _namaMeta,
        nama.isAcceptableOrUnknown(data['nama']!, _namaMeta),
      );
    } else if (isInserting) {
      context.missing(_namaMeta);
    }
    if (data.containsKey('rupiah')) {
      context.handle(
        _rupiahMeta,
        rupiah.isAcceptableOrUnknown(data['rupiah']!, _rupiahMeta),
      );
    } else if (isInserting) {
      context.missing(_rupiahMeta);
    }
    if (data.containsKey('otomatis')) {
      context.handle(
        _otomatisMeta,
        otomatis.isAcceptableOrUnknown(data['otomatis']!, _otomatisMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Biaya map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Biaya(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelBiayaTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelBiayaTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelBiayaTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      tokoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}toko_id'],
      )!,
      nama: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nama'],
      )!,
      rupiah: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rupiah'],
      )!,
      otomatis: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}otomatis'],
      )!,
    );
  }

  @override
  $TabelBiayaTable createAlias(String alias) {
    return $TabelBiayaTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  @override
  bool get isStrict => true;
}

class Biaya extends DataClass implements Insertable<Biaya> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final String tokoId;
  final String nama;
  final int rupiah;

  /// Masuk sendiri ke setiap nota baru.
  final bool otomatis;
  const Biaya({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.tokoId,
    required this.nama,
    required this.rupiah,
    required this.otomatis,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelBiayaTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelBiayaTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelBiayaTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    map['toko_id'] = Variable<String>(tokoId);
    map['nama'] = Variable<String>(nama);
    map['rupiah'] = Variable<int>(rupiah);
    map['otomatis'] = Variable<bool>(otomatis);
    return map;
  }

  TabelBiayaCompanion toCompanion(bool nullToAbsent) {
    return TabelBiayaCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      tokoId: Value(tokoId),
      nama: Value(nama),
      rupiah: Value(rupiah),
      otomatis: Value(otomatis),
    );
  }

  factory Biaya.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Biaya(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      tokoId: serializer.fromJson<String>(json['tokoId']),
      nama: serializer.fromJson<String>(json['nama']),
      rupiah: serializer.fromJson<int>(json['rupiah']),
      otomatis: serializer.fromJson<bool>(json['otomatis']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'tokoId': serializer.toJson<String>(tokoId),
      'nama': serializer.toJson<String>(nama),
      'rupiah': serializer.toJson<int>(rupiah),
      'otomatis': serializer.toJson<bool>(otomatis),
    };
  }

  Biaya copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    String? tokoId,
    String? nama,
    int? rupiah,
    bool? otomatis,
  }) => Biaya(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    tokoId: tokoId ?? this.tokoId,
    nama: nama ?? this.nama,
    rupiah: rupiah ?? this.rupiah,
    otomatis: otomatis ?? this.otomatis,
  );
  Biaya copyWithCompanion(TabelBiayaCompanion data) {
    return Biaya(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      tokoId: data.tokoId.present ? data.tokoId.value : this.tokoId,
      nama: data.nama.present ? data.nama.value : this.nama,
      rupiah: data.rupiah.present ? data.rupiah.value : this.rupiah,
      otomatis: data.otomatis.present ? data.otomatis.value : this.otomatis,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Biaya(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama, ')
          ..write('rupiah: $rupiah, ')
          ..write('otomatis: $otomatis')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    tokoId,
    nama,
    rupiah,
    otomatis,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Biaya &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.tokoId == this.tokoId &&
          other.nama == this.nama &&
          other.rupiah == this.rupiah &&
          other.otomatis == this.otomatis);
}

class TabelBiayaCompanion extends UpdateCompanion<Biaya> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<String> tokoId;
  final Value<String> nama;
  final Value<int> rupiah;
  final Value<bool> otomatis;
  final Value<int> rowid;
  const TabelBiayaCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.tokoId = const Value.absent(),
    this.nama = const Value.absent(),
    this.rupiah = const Value.absent(),
    this.otomatis = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelBiayaCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required String tokoId,
    required String nama,
    required int rupiah,
    this.otomatis = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       tokoId = Value(tokoId),
       nama = Value(nama),
       rupiah = Value(rupiah);
  static Insertable<Biaya> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? tokoId,
    Expression<String>? nama,
    Expression<int>? rupiah,
    Expression<bool>? otomatis,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (tokoId != null) 'toko_id': tokoId,
      if (nama != null) 'nama': nama,
      if (rupiah != null) 'rupiah': rupiah,
      if (otomatis != null) 'otomatis': otomatis,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelBiayaCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<String>? tokoId,
    Value<String>? nama,
    Value<int>? rupiah,
    Value<bool>? otomatis,
    Value<int>? rowid,
  }) {
    return TabelBiayaCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      tokoId: tokoId ?? this.tokoId,
      nama: nama ?? this.nama,
      rupiah: rupiah ?? this.rupiah,
      otomatis: otomatis ?? this.otomatis,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelBiayaTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelBiayaTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelBiayaTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (tokoId.present) {
      map['toko_id'] = Variable<String>(tokoId.value);
    }
    if (nama.present) {
      map['nama'] = Variable<String>(nama.value);
    }
    if (rupiah.present) {
      map['rupiah'] = Variable<int>(rupiah.value);
    }
    if (otomatis.present) {
      map['otomatis'] = Variable<bool>(otomatis.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelBiayaCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('tokoId: $tokoId, ')
          ..write('nama: $nama, ')
          ..write('rupiah: $rupiah, ')
          ..write('otomatis: $otomatis, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TabelPengaturanTable extends TabelPengaturan
    with TableInfo<$TabelPengaturanTable, Pengaturan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TabelPengaturanTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> dibuatPada =
      GeneratedColumn<int>(
        'dibuat_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPengaturanTable.$converterdibuatPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> diubahPada =
      GeneratedColumn<int>(
        'diubah_pada',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($TabelPengaturanTable.$converterdiubahPada);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dihapusPada =
      GeneratedColumn<int>(
        'dihapus_pada',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($TabelPengaturanTable.$converterdihapusPadan);
  static const VerificationMeta _usahaIdMeta = const VerificationMeta(
    'usahaId',
  );
  @override
  late final GeneratedColumn<String> usahaId = GeneratedColumn<String>(
    'usaha_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usaha (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Lingkup, String> lingkup =
      GeneratedColumn<String>(
        'lingkup',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Lingkup>($TabelPengaturanTable.$converterlingkup);
  static const VerificationMeta _pemilikIdMeta = const VerificationMeta(
    'pemilikId',
  );
  @override
  late final GeneratedColumn<String> pemilikId = GeneratedColumn<String>(
    'pemilik_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kunciMeta = const VerificationMeta('kunci');
  @override
  late final GeneratedColumn<String> kunci = GeneratedColumn<String>(
    'kunci',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nilaiMeta = const VerificationMeta('nilai');
  @override
  late final GeneratedColumn<String> nilai = GeneratedColumn<String>(
    'nilai',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    lingkup,
    pemilikId,
    kunci,
    nilai,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pengaturan';
  @override
  VerificationContext validateIntegrity(
    Insertable<Pengaturan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('usaha_id')) {
      context.handle(
        _usahaIdMeta,
        usahaId.isAcceptableOrUnknown(data['usaha_id']!, _usahaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usahaIdMeta);
    }
    if (data.containsKey('pemilik_id')) {
      context.handle(
        _pemilikIdMeta,
        pemilikId.isAcceptableOrUnknown(data['pemilik_id']!, _pemilikIdMeta),
      );
    } else if (isInserting) {
      context.missing(_pemilikIdMeta);
    }
    if (data.containsKey('kunci')) {
      context.handle(
        _kunciMeta,
        kunci.isAcceptableOrUnknown(data['kunci']!, _kunciMeta),
      );
    } else if (isInserting) {
      context.missing(_kunciMeta);
    }
    if (data.containsKey('nilai')) {
      context.handle(
        _nilaiMeta,
        nilai.isAcceptableOrUnknown(data['nilai']!, _nilaiMeta),
      );
    } else if (isInserting) {
      context.missing(_nilaiMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {pemilikId, kunci},
  ];
  @override
  Pengaturan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Pengaturan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dibuatPada: $TabelPengaturanTable.$converterdibuatPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dibuat_pada'],
        )!,
      ),
      diubahPada: $TabelPengaturanTable.$converterdiubahPada.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}diubah_pada'],
        )!,
      ),
      dihapusPada: $TabelPengaturanTable.$converterdihapusPadan.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}dihapus_pada'],
        ),
      ),
      usahaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usaha_id'],
      )!,
      lingkup: $TabelPengaturanTable.$converterlingkup.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}lingkup'],
        )!,
      ),
      pemilikId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pemilik_id'],
      )!,
      kunci: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kunci'],
      )!,
      nilai: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nilai'],
      )!,
    );
  }

  @override
  $TabelPengaturanTable createAlias(String alias) {
    return $TabelPengaturanTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $converterdibuatPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdiubahPada =
      const PengubahWaktu();
  static TypeConverter<DateTime, int> $converterdihapusPada =
      const PengubahWaktu();
  static TypeConverter<DateTime?, int?> $converterdihapusPadan =
      NullAwareTypeConverter.wrap($converterdihapusPada);
  static TypeConverter<Lingkup, String> $converterlingkup = const PengubahKode(
    Lingkup.values,
    cadangan: Lingkup.usaha,
  );
  @override
  bool get isStrict => true;
}

class Pengaturan extends DataClass implements Insertable<Pengaturan> {
  final String id;
  final DateTime dibuatPada;
  final DateTime diubahPada;
  final DateTime? dihapusPada;
  final String usahaId;
  final Lingkup lingkup;

  /// ID usaha, toko, atau perangkat, sesuai [lingkup].
  final String pemilikId;
  final String kunci;
  final String nilai;
  const Pengaturan({
    required this.id,
    required this.dibuatPada,
    required this.diubahPada,
    this.dihapusPada,
    required this.usahaId,
    required this.lingkup,
    required this.pemilikId,
    required this.kunci,
    required this.nilai,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['dibuat_pada'] = Variable<int>(
        $TabelPengaturanTable.$converterdibuatPada.toSql(dibuatPada),
      );
    }
    {
      map['diubah_pada'] = Variable<int>(
        $TabelPengaturanTable.$converterdiubahPada.toSql(diubahPada),
      );
    }
    if (!nullToAbsent || dihapusPada != null) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPengaturanTable.$converterdihapusPadan.toSql(dihapusPada),
      );
    }
    map['usaha_id'] = Variable<String>(usahaId);
    {
      map['lingkup'] = Variable<String>(
        $TabelPengaturanTable.$converterlingkup.toSql(lingkup),
      );
    }
    map['pemilik_id'] = Variable<String>(pemilikId);
    map['kunci'] = Variable<String>(kunci);
    map['nilai'] = Variable<String>(nilai);
    return map;
  }

  TabelPengaturanCompanion toCompanion(bool nullToAbsent) {
    return TabelPengaturanCompanion(
      id: Value(id),
      dibuatPada: Value(dibuatPada),
      diubahPada: Value(diubahPada),
      dihapusPada: dihapusPada == null && nullToAbsent
          ? const Value.absent()
          : Value(dihapusPada),
      usahaId: Value(usahaId),
      lingkup: Value(lingkup),
      pemilikId: Value(pemilikId),
      kunci: Value(kunci),
      nilai: Value(nilai),
    );
  }

  factory Pengaturan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Pengaturan(
      id: serializer.fromJson<String>(json['id']),
      dibuatPada: serializer.fromJson<DateTime>(json['dibuatPada']),
      diubahPada: serializer.fromJson<DateTime>(json['diubahPada']),
      dihapusPada: serializer.fromJson<DateTime?>(json['dihapusPada']),
      usahaId: serializer.fromJson<String>(json['usahaId']),
      lingkup: serializer.fromJson<Lingkup>(json['lingkup']),
      pemilikId: serializer.fromJson<String>(json['pemilikId']),
      kunci: serializer.fromJson<String>(json['kunci']),
      nilai: serializer.fromJson<String>(json['nilai']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dibuatPada': serializer.toJson<DateTime>(dibuatPada),
      'diubahPada': serializer.toJson<DateTime>(diubahPada),
      'dihapusPada': serializer.toJson<DateTime?>(dihapusPada),
      'usahaId': serializer.toJson<String>(usahaId),
      'lingkup': serializer.toJson<Lingkup>(lingkup),
      'pemilikId': serializer.toJson<String>(pemilikId),
      'kunci': serializer.toJson<String>(kunci),
      'nilai': serializer.toJson<String>(nilai),
    };
  }

  Pengaturan copyWith({
    String? id,
    DateTime? dibuatPada,
    DateTime? diubahPada,
    Value<DateTime?> dihapusPada = const Value.absent(),
    String? usahaId,
    Lingkup? lingkup,
    String? pemilikId,
    String? kunci,
    String? nilai,
  }) => Pengaturan(
    id: id ?? this.id,
    dibuatPada: dibuatPada ?? this.dibuatPada,
    diubahPada: diubahPada ?? this.diubahPada,
    dihapusPada: dihapusPada.present ? dihapusPada.value : this.dihapusPada,
    usahaId: usahaId ?? this.usahaId,
    lingkup: lingkup ?? this.lingkup,
    pemilikId: pemilikId ?? this.pemilikId,
    kunci: kunci ?? this.kunci,
    nilai: nilai ?? this.nilai,
  );
  Pengaturan copyWithCompanion(TabelPengaturanCompanion data) {
    return Pengaturan(
      id: data.id.present ? data.id.value : this.id,
      dibuatPada: data.dibuatPada.present
          ? data.dibuatPada.value
          : this.dibuatPada,
      diubahPada: data.diubahPada.present
          ? data.diubahPada.value
          : this.diubahPada,
      dihapusPada: data.dihapusPada.present
          ? data.dihapusPada.value
          : this.dihapusPada,
      usahaId: data.usahaId.present ? data.usahaId.value : this.usahaId,
      lingkup: data.lingkup.present ? data.lingkup.value : this.lingkup,
      pemilikId: data.pemilikId.present ? data.pemilikId.value : this.pemilikId,
      kunci: data.kunci.present ? data.kunci.value : this.kunci,
      nilai: data.nilai.present ? data.nilai.value : this.nilai,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Pengaturan(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('lingkup: $lingkup, ')
          ..write('pemilikId: $pemilikId, ')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    dibuatPada,
    diubahPada,
    dihapusPada,
    usahaId,
    lingkup,
    pemilikId,
    kunci,
    nilai,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Pengaturan &&
          other.id == this.id &&
          other.dibuatPada == this.dibuatPada &&
          other.diubahPada == this.diubahPada &&
          other.dihapusPada == this.dihapusPada &&
          other.usahaId == this.usahaId &&
          other.lingkup == this.lingkup &&
          other.pemilikId == this.pemilikId &&
          other.kunci == this.kunci &&
          other.nilai == this.nilai);
}

class TabelPengaturanCompanion extends UpdateCompanion<Pengaturan> {
  final Value<String> id;
  final Value<DateTime> dibuatPada;
  final Value<DateTime> diubahPada;
  final Value<DateTime?> dihapusPada;
  final Value<String> usahaId;
  final Value<Lingkup> lingkup;
  final Value<String> pemilikId;
  final Value<String> kunci;
  final Value<String> nilai;
  final Value<int> rowid;
  const TabelPengaturanCompanion({
    this.id = const Value.absent(),
    this.dibuatPada = const Value.absent(),
    this.diubahPada = const Value.absent(),
    this.dihapusPada = const Value.absent(),
    this.usahaId = const Value.absent(),
    this.lingkup = const Value.absent(),
    this.pemilikId = const Value.absent(),
    this.kunci = const Value.absent(),
    this.nilai = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TabelPengaturanCompanion.insert({
    required String id,
    required DateTime dibuatPada,
    required DateTime diubahPada,
    this.dihapusPada = const Value.absent(),
    required String usahaId,
    required Lingkup lingkup,
    required String pemilikId,
    required String kunci,
    required String nilai,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       dibuatPada = Value(dibuatPada),
       diubahPada = Value(diubahPada),
       usahaId = Value(usahaId),
       lingkup = Value(lingkup),
       pemilikId = Value(pemilikId),
       kunci = Value(kunci),
       nilai = Value(nilai);
  static Insertable<Pengaturan> custom({
    Expression<String>? id,
    Expression<int>? dibuatPada,
    Expression<int>? diubahPada,
    Expression<int>? dihapusPada,
    Expression<String>? usahaId,
    Expression<String>? lingkup,
    Expression<String>? pemilikId,
    Expression<String>? kunci,
    Expression<String>? nilai,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dibuatPada != null) 'dibuat_pada': dibuatPada,
      if (diubahPada != null) 'diubah_pada': diubahPada,
      if (dihapusPada != null) 'dihapus_pada': dihapusPada,
      if (usahaId != null) 'usaha_id': usahaId,
      if (lingkup != null) 'lingkup': lingkup,
      if (pemilikId != null) 'pemilik_id': pemilikId,
      if (kunci != null) 'kunci': kunci,
      if (nilai != null) 'nilai': nilai,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TabelPengaturanCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? dibuatPada,
    Value<DateTime>? diubahPada,
    Value<DateTime?>? dihapusPada,
    Value<String>? usahaId,
    Value<Lingkup>? lingkup,
    Value<String>? pemilikId,
    Value<String>? kunci,
    Value<String>? nilai,
    Value<int>? rowid,
  }) {
    return TabelPengaturanCompanion(
      id: id ?? this.id,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      diubahPada: diubahPada ?? this.diubahPada,
      dihapusPada: dihapusPada ?? this.dihapusPada,
      usahaId: usahaId ?? this.usahaId,
      lingkup: lingkup ?? this.lingkup,
      pemilikId: pemilikId ?? this.pemilikId,
      kunci: kunci ?? this.kunci,
      nilai: nilai ?? this.nilai,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dibuatPada.present) {
      map['dibuat_pada'] = Variable<int>(
        $TabelPengaturanTable.$converterdibuatPada.toSql(dibuatPada.value),
      );
    }
    if (diubahPada.present) {
      map['diubah_pada'] = Variable<int>(
        $TabelPengaturanTable.$converterdiubahPada.toSql(diubahPada.value),
      );
    }
    if (dihapusPada.present) {
      map['dihapus_pada'] = Variable<int>(
        $TabelPengaturanTable.$converterdihapusPadan.toSql(dihapusPada.value),
      );
    }
    if (usahaId.present) {
      map['usaha_id'] = Variable<String>(usahaId.value);
    }
    if (lingkup.present) {
      map['lingkup'] = Variable<String>(
        $TabelPengaturanTable.$converterlingkup.toSql(lingkup.value),
      );
    }
    if (pemilikId.present) {
      map['pemilik_id'] = Variable<String>(pemilikId.value);
    }
    if (kunci.present) {
      map['kunci'] = Variable<String>(kunci.value);
    }
    if (nilai.present) {
      map['nilai'] = Variable<String>(nilai.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TabelPengaturanCompanion(')
          ..write('id: $id, ')
          ..write('dibuatPada: $dibuatPada, ')
          ..write('diubahPada: $diubahPada, ')
          ..write('dihapusPada: $dihapusPada, ')
          ..write('usahaId: $usahaId, ')
          ..write('lingkup: $lingkup, ')
          ..write('pemilikId: $pemilikId, ')
          ..write('kunci: $kunci, ')
          ..write('nilai: $nilai, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$DataKasirio extends GeneratedDatabase {
  _$DataKasirio(QueryExecutor e) : super(e);
  late final $TabelUsahaTable tabelUsaha = $TabelUsahaTable(this);
  late final $TabelTokoTable tabelToko = $TabelTokoTable(this);
  late final $TabelPerangkatTable tabelPerangkat = $TabelPerangkatTable(this);
  late final $TabelStafTable tabelStaf = $TabelStafTable(this);
  late final $TabelAktivitasTable tabelAktivitas = $TabelAktivitasTable(this);
  late final Trigger aktivitasTidakDiubah = Trigger(
    'CREATE TRIGGER aktivitas_tidak_diubah BEFORE UPDATE ON aktivitas BEGIN SELECT RAISE (ABORT, \'aktivitas tidak boleh diubah\'); END',
    'aktivitas_tidak_diubah',
  );
  late final Trigger aktivitasTidakDihapus = Trigger(
    'CREATE TRIGGER aktivitas_tidak_dihapus BEFORE DELETE ON aktivitas BEGIN SELECT RAISE (ABORT, \'aktivitas tidak boleh dihapus\'); END',
    'aktivitas_tidak_dihapus',
  );
  late final $TabelKategoriTable tabelKategori = $TabelKategoriTable(this);
  late final $TabelBarangTable tabelBarang = $TabelBarangTable(this);
  late final $TabelLaciTable tabelLaci = $TabelLaciTable(this);
  late final $TabelShiftTable tabelShift = $TabelShiftTable(this);
  late final $TabelPelangganTable tabelPelanggan = $TabelPelangganTable(this);
  late final $TabelPesananTertahanTable tabelPesananTertahan =
      $TabelPesananTertahanTable(this);
  late final $TabelNotaTable tabelNota = $TabelNotaTable(this);
  late final $TabelNotaBarisTable tabelNotaBaris = $TabelNotaBarisTable(this);
  late final $TabelStokRiwayatTable tabelStokRiwayat = $TabelStokRiwayatTable(
    this,
  );
  late final Trigger stokRiwayatTidakDiubah = Trigger(
    'CREATE TRIGGER stok_riwayat_tidak_diubah BEFORE UPDATE ON stok_riwayat BEGIN SELECT RAISE (ABORT, \'stok_riwayat tidak boleh diubah\'); END',
    'stok_riwayat_tidak_diubah',
  );
  late final Trigger stokRiwayatTidakDihapus = Trigger(
    'CREATE TRIGGER stok_riwayat_tidak_dihapus BEFORE DELETE ON stok_riwayat BEGIN SELECT RAISE (ABORT, \'stok_riwayat tidak boleh dihapus\'); END',
    'stok_riwayat_tidak_dihapus',
  );
  late final Trigger notaTidakDiubah = Trigger(
    'CREATE TRIGGER nota_tidak_diubah BEFORE UPDATE ON nota BEGIN SELECT RAISE (ABORT, \'nota tidak boleh diubah\'); END',
    'nota_tidak_diubah',
  );
  late final Trigger notaTidakDihapus = Trigger(
    'CREATE TRIGGER nota_tidak_dihapus BEFORE DELETE ON nota BEGIN SELECT RAISE (ABORT, \'nota tidak boleh dihapus\'); END',
    'nota_tidak_dihapus',
  );
  late final Trigger notaBarisTidakDiubah = Trigger(
    'CREATE TRIGGER nota_baris_tidak_diubah BEFORE UPDATE ON nota_baris BEGIN SELECT RAISE (ABORT, \'nota_baris tidak boleh diubah\'); END',
    'nota_baris_tidak_diubah',
  );
  late final Trigger notaBarisTidakDihapus = Trigger(
    'CREATE TRIGGER nota_baris_tidak_dihapus BEFORE DELETE ON nota_baris BEGIN SELECT RAISE (ABORT, \'nota_baris tidak boleh dihapus\'); END',
    'nota_baris_tidak_dihapus',
  );
  late final $TabelStokLapisanTable tabelStokLapisan = $TabelStokLapisanTable(
    this,
  );
  late final $TabelNotaModalTable tabelNotaModal = $TabelNotaModalTable(this);
  late final Trigger notaModalTidakDiubah = Trigger(
    'CREATE TRIGGER nota_modal_tidak_diubah BEFORE UPDATE ON nota_modal BEGIN SELECT RAISE (ABORT, \'nota_modal tidak boleh diubah\'); END',
    'nota_modal_tidak_diubah',
  );
  late final Trigger notaModalTidakDihapus = Trigger(
    'CREATE TRIGGER nota_modal_tidak_dihapus BEFORE DELETE ON nota_modal BEGIN SELECT RAISE (ABORT, \'nota_modal tidak boleh dihapus\'); END',
    'nota_modal_tidak_dihapus',
  );
  late final $TabelCaraBayarTable tabelCaraBayar = $TabelCaraBayarTable(this);
  late final $TabelNotaBayarTable tabelNotaBayar = $TabelNotaBayarTable(this);
  late final Trigger notaBayarTidakDiubah = Trigger(
    'CREATE TRIGGER nota_bayar_tidak_diubah BEFORE UPDATE ON nota_bayar BEGIN SELECT RAISE (ABORT, \'nota_bayar tidak boleh diubah\'); END',
    'nota_bayar_tidak_diubah',
  );
  late final Trigger notaBayarTidakDihapus = Trigger(
    'CREATE TRIGGER nota_bayar_tidak_dihapus BEFORE DELETE ON nota_bayar BEGIN SELECT RAISE (ABORT, \'nota_bayar tidak boleh dihapus\'); END',
    'nota_bayar_tidak_dihapus',
  );
  late final $TabelNotaBiayaTable tabelNotaBiaya = $TabelNotaBiayaTable(this);
  late final Trigger notaBiayaTidakDiubah = Trigger(
    'CREATE TRIGGER nota_biaya_tidak_diubah BEFORE UPDATE ON nota_biaya BEGIN SELECT RAISE (ABORT, \'nota_biaya tidak boleh diubah\'); END',
    'nota_biaya_tidak_diubah',
  );
  late final Trigger notaBiayaTidakDihapus = Trigger(
    'CREATE TRIGGER nota_biaya_tidak_dihapus BEFORE DELETE ON nota_biaya BEGIN SELECT RAISE (ABORT, \'nota_biaya tidak boleh dihapus\'); END',
    'nota_biaya_tidak_dihapus',
  );
  late final $TabelKasbonCatatanTable tabelKasbonCatatan =
      $TabelKasbonCatatanTable(this);
  late final Trigger kasbonCatatanTidakDiubah = Trigger(
    'CREATE TRIGGER kasbon_catatan_tidak_diubah BEFORE UPDATE ON kasbon_catatan BEGIN SELECT RAISE (ABORT, \'kasbon_catatan tidak boleh diubah\'); END',
    'kasbon_catatan_tidak_diubah',
  );
  late final Trigger kasbonCatatanTidakDihapus = Trigger(
    'CREATE TRIGGER kasbon_catatan_tidak_dihapus BEFORE DELETE ON kasbon_catatan BEGIN SELECT RAISE (ABORT, \'kasbon_catatan tidak boleh dihapus\'); END',
    'kasbon_catatan_tidak_dihapus',
  );
  late final $TabelShiftKasTable tabelShiftKas = $TabelShiftKasTable(this);
  late final Trigger shiftKasTidakDiubah = Trigger(
    'CREATE TRIGGER shift_kas_tidak_diubah BEFORE UPDATE ON shift_kas BEGIN SELECT RAISE (ABORT, \'shift_kas tidak boleh diubah\'); END',
    'shift_kas_tidak_diubah',
  );
  late final Trigger shiftKasTidakDihapus = Trigger(
    'CREATE TRIGGER shift_kas_tidak_dihapus BEFORE DELETE ON shift_kas BEGIN SELECT RAISE (ABORT, \'shift_kas tidak boleh dihapus\'); END',
    'shift_kas_tidak_dihapus',
  );
  late final $TabelPrinterTable tabelPrinter = $TabelPrinterTable(this);
  late final $TabelCetakStrukTable tabelCetakStruk = $TabelCetakStrukTable(
    this,
  );
  late final Trigger cetakStrukTidakDiubah = Trigger(
    'CREATE TRIGGER cetak_struk_tidak_diubah BEFORE UPDATE ON cetak_struk BEGIN SELECT RAISE (ABORT, \'cetak_struk tidak boleh diubah\'); END',
    'cetak_struk_tidak_diubah',
  );
  late final Trigger cetakStrukTidakDihapus = Trigger(
    'CREATE TRIGGER cetak_struk_tidak_dihapus BEFORE DELETE ON cetak_struk BEGIN SELECT RAISE (ABORT, \'cetak_struk tidak boleh dihapus\'); END',
    'cetak_struk_tidak_dihapus',
  );
  late final $TabelCadanganCatatanTable tabelCadanganCatatan =
      $TabelCadanganCatatanTable(this);
  late final Trigger cadanganCatatanTidakDiubah = Trigger(
    'CREATE TRIGGER cadangan_catatan_tidak_diubah BEFORE UPDATE ON cadangan_catatan BEGIN SELECT RAISE (ABORT, \'cadangan_catatan tidak boleh diubah\'); END',
    'cadangan_catatan_tidak_diubah',
  );
  late final Trigger cadanganCatatanTidakDihapus = Trigger(
    'CREATE TRIGGER cadangan_catatan_tidak_dihapus BEFORE DELETE ON cadangan_catatan BEGIN SELECT RAISE (ABORT, \'cadangan_catatan tidak boleh dihapus\'); END',
    'cadangan_catatan_tidak_dihapus',
  );
  late final $TabelStokTable tabelStok = $TabelStokTable(this);
  late final Trigger stokIkutRiwayat = Trigger(
    'CREATE TRIGGER stok_ikut_riwayat AFTER INSERT ON stok_riwayat BEGIN INSERT INTO stok (usaha_id, toko_id, barang_id, jumlah, diubah_pada) VALUES (NEW.usaha_id, NEW.toko_id, NEW.barang_id, NEW.jumlah, NEW.dibuat_pada) ON CONFLICT (barang_id, toko_id) DO UPDATE SET jumlah = stok.jumlah + excluded.jumlah, diubah_pada = max(stok.diubah_pada, excluded.diubah_pada); END',
    'stok_ikut_riwayat',
  );
  late final Trigger notaCocok = Trigger(
    'CREATE TRIGGER nota_cocok AFTER INSERT ON nota BEGIN SELECT RAISE (ABORT, \'subtotal nota tidak sama dengan jumlah barisnya\') WHERE NEW.subtotal <> (SELECT coalesce(sum(subtotal), 0) FROM nota_baris WHERE nota_id = NEW.id); SELECT RAISE (ABORT, \'biaya nota tidak sama dengan jumlah rinciannya\') WHERE NEW.biaya_lain <> (SELECT coalesce(sum(jumlah), 0) FROM nota_biaya WHERE nota_id = NEW.id); SELECT RAISE (ABORT, \'jumlah bayar tidak sama dengan total nota\') WHERE NEW.total <> (SELECT coalesce(sum(jumlah), 0) FROM nota_bayar WHERE nota_id = NEW.id); SELECT RAISE (ABORT, \'mdr nota tidak sama dengan jumlah rinciannya\') WHERE NEW.jenis NOT IN (\'batal\', \'retur\') AND NEW.mdr <> (SELECT coalesce(sum(mdr), 0) FROM nota_bayar WHERE nota_id = NEW.id); SELECT RAISE (ABORT, \'modal nota tidak sama dengan jumlah barangnya\') WHERE EXISTS (SELECT 1 FROM nota_baris AS b WHERE b.nota_id = NEW.id AND b.stok_dihitung = 1 AND b.jumlah * b.isi <> (SELECT coalesce(sum(m.jumlah), 0) FROM nota_modal AS m WHERE m.nota_baris_id = b.id)); END',
    'nota_cocok',
  );
  late final Trigger notaReturTidakLebih = Trigger(
    'CREATE TRIGGER nota_retur_tidak_lebih BEFORE INSERT ON nota WHEN NEW.jenis IN (\'batal\', \'retur\') BEGIN SELECT RAISE (ABORT, \'retur melebihi total nota\') WHERE NEW.total + (SELECT coalesce(sum(total), 0) FROM nota WHERE nota_asal_id = NEW.nota_asal_id AND jenis IN (\'batal\', \'retur\')) + (SELECT total FROM nota WHERE id = NEW.nota_asal_id) < 0; END',
    'nota_retur_tidak_lebih',
  );
  late final Trigger notaBarisSebelumNota = Trigger(
    'CREATE TRIGGER nota_baris_sebelum_nota BEFORE INSERT ON nota_baris WHEN EXISTS (SELECT 1 FROM nota WHERE id = NEW.nota_id) BEGIN SELECT RAISE (ABORT, \'nota sudah selesai\'); END',
    'nota_baris_sebelum_nota',
  );
  late final Trigger notaBayarSebelumNota = Trigger(
    'CREATE TRIGGER nota_bayar_sebelum_nota BEFORE INSERT ON nota_bayar WHEN EXISTS (SELECT 1 FROM nota WHERE id = NEW.nota_id) BEGIN SELECT RAISE (ABORT, \'nota sudah selesai\'); END',
    'nota_bayar_sebelum_nota',
  );
  late final Trigger notaBiayaSebelumNota = Trigger(
    'CREATE TRIGGER nota_biaya_sebelum_nota BEFORE INSERT ON nota_biaya WHEN EXISTS (SELECT 1 FROM nota WHERE id = NEW.nota_id) BEGIN SELECT RAISE (ABORT, \'nota sudah selesai\'); END',
    'nota_biaya_sebelum_nota',
  );
  late final Trigger notaModalSebelumNota = Trigger(
    'CREATE TRIGGER nota_modal_sebelum_nota BEFORE INSERT ON nota_modal WHEN EXISTS (SELECT 1 FROM nota_baris AS b INNER JOIN nota AS n ON n.id = b.nota_id WHERE b.id = NEW.nota_baris_id) BEGIN SELECT RAISE (ABORT, \'nota sudah selesai\'); END',
    'nota_modal_sebelum_nota',
  );
  late final Trigger shiftKasSaldo = Trigger(
    'CREATE TRIGGER shift_kas_saldo BEFORE INSERT ON shift_kas BEGIN SELECT RAISE (ABORT, \'saldo laci tidak sama dengan jumlah catatannya\') WHERE NEW.saldo <> NEW.jumlah + (SELECT coalesce(sum(jumlah), 0) FROM shift_kas WHERE shift_id = NEW.shift_id); END',
    'shift_kas_saldo',
  );
  late final Index stokRiwayatBarang = Index(
    'stok_riwayat_barang',
    'CREATE INDEX stok_riwayat_barang ON stok_riwayat (barang_id, toko_id, dibuat_pada)',
  );
  late final Index stokRiwayatNota = Index(
    'stok_riwayat_nota',
    'CREATE INDEX stok_riwayat_nota ON stok_riwayat (nota_baris_id) WHERE nota_baris_id IS NOT NULL',
  );
  late final Index stokLapisanSisa = Index(
    'stok_lapisan_sisa',
    'CREATE INDEX stok_lapisan_sisa ON stok_lapisan (barang_id, toko_id, masuk_pada) WHERE sisa > 0',
  );
  late final $TabelPerangkatIniTable tabelPerangkatIni =
      $TabelPerangkatIniTable(this);
  late final Index tokoUsaha = Index(
    'toko_usaha',
    'CREATE INDEX toko_usaha ON toko (usaha_id)',
  );
  late final $TabelPercobaanPinTable tabelPercobaanPin =
      $TabelPercobaanPinTable(this);
  late final Index stafUsaha = Index(
    'staf_usaha',
    'CREATE INDEX staf_usaha ON staf (usaha_id)',
  );
  late final Index aktivitasWaktu = Index(
    'aktivitas_waktu',
    'CREATE INDEX aktivitas_waktu ON aktivitas (usaha_id, dibuat_pada)',
  );
  late final Index laciNama = Index(
    'laci_nama',
    'CREATE UNIQUE INDEX laci_nama ON laci (toko_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
  );
  late final Index shiftLaciBerjalan = Index(
    'shift_laci_berjalan',
    'CREATE UNIQUE INDEX shift_laci_berjalan ON shift (laci_id) WHERE ditutup_pada IS NULL AND dihapus_pada IS NULL',
  );
  late final Index shiftStafBerjalan = Index(
    'shift_staf_berjalan',
    'CREATE UNIQUE INDEX shift_staf_berjalan ON shift (staf_id) WHERE ditutup_pada IS NULL AND dihapus_pada IS NULL',
  );
  late final Index shiftWaktu = Index(
    'shift_waktu',
    'CREATE INDEX shift_waktu ON shift (toko_id, dibuka_pada)',
  );
  late final Index shiftKasShift = Index(
    'shift_kas_shift',
    'CREATE INDEX shift_kas_shift ON shift_kas (shift_id)',
  );
  late final $TabelPrinterKategoriTable tabelPrinterKategori =
      $TabelPrinterKategoriTable(this);
  late final Index printerPerangkat = Index(
    'printer_perangkat',
    'CREATE INDEX printer_perangkat ON printer (perangkat_id)',
  );
  late final Index printerUtama = Index(
    'printer_utama',
    'CREATE UNIQUE INDEX printer_utama ON printer (perangkat_id) WHERE utama = 1 AND dihapus_pada IS NULL',
  );
  late final Index cetakStrukNota = Index(
    'cetak_struk_nota',
    'CREATE INDEX cetak_struk_nota ON cetak_struk (nota_id, dibuat_pada)',
  );
  late final Index pelangganNama = Index(
    'pelanggan_nama',
    'CREATE INDEX pelanggan_nama ON pelanggan (usaha_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
  );
  late final Index kasbonCatatanPelanggan = Index(
    'kasbon_catatan_pelanggan',
    'CREATE INDEX kasbon_catatan_pelanggan ON kasbon_catatan (pelanggan_id)',
  );
  late final Index kasbonCatatanNota = Index(
    'kasbon_catatan_nota',
    'CREATE INDEX kasbon_catatan_nota ON kasbon_catatan (nota_id) WHERE nota_id IS NOT NULL',
  );
  late final Index notaWaktu = Index(
    'nota_waktu',
    'CREATE INDEX nota_waktu ON nota (toko_id, waktu)',
  );
  late final Index notaAsal = Index(
    'nota_asal',
    'CREATE INDEX nota_asal ON nota (nota_asal_id) WHERE nota_asal_id IS NOT NULL',
  );
  late final Index notaPelanggan = Index(
    'nota_pelanggan',
    'CREATE INDEX nota_pelanggan ON nota (pelanggan_id, waktu) WHERE pelanggan_id IS NOT NULL',
  );
  late final Index notaShift = Index(
    'nota_shift',
    'CREATE INDEX nota_shift ON nota (shift_id) WHERE shift_id IS NOT NULL',
  );
  late final Index notaBarisNota = Index(
    'nota_baris_nota',
    'CREATE INDEX nota_baris_nota ON nota_baris (nota_id)',
  );
  late final Index notaBarisBarang = Index(
    'nota_baris_barang',
    'CREATE INDEX nota_baris_barang ON nota_baris (barang_id) WHERE barang_id IS NOT NULL',
  );
  late final Index notaBarisAsal = Index(
    'nota_baris_asal',
    'CREATE INDEX nota_baris_asal ON nota_baris (baris_asal_id) WHERE baris_asal_id IS NOT NULL',
  );
  late final $TabelPesananBarisTable tabelPesananBaris =
      $TabelPesananBarisTable(this);
  late final $TabelPesananBiayaTable tabelPesananBiaya =
      $TabelPesananBiayaTable(this);
  late final $TabelKeranjangTable tabelKeranjang = $TabelKeranjangTable(this);
  late final $TabelKeranjangBarisTable tabelKeranjangBaris =
      $TabelKeranjangBarisTable(this);
  late final $TabelKeranjangBiayaTable tabelKeranjangBiaya =
      $TabelKeranjangBiayaTable(this);
  late final Index pesananTertahanToko = Index(
    'pesanan_tertahan_toko',
    'CREATE INDEX pesanan_tertahan_toko ON pesanan_tertahan (toko_id, dibuat_pada) WHERE dihapus_pada IS NULL',
  );
  late final Index pesananBarisPesanan = Index(
    'pesanan_baris_pesanan',
    'CREATE INDEX pesanan_baris_pesanan ON pesanan_baris (pesanan_id)',
  );
  late final Index pesananBiayaPesanan = Index(
    'pesanan_biaya_pesanan',
    'CREATE INDEX pesanan_biaya_pesanan ON pesanan_biaya (pesanan_id)',
  );
  late final $TabelDiskonTable tabelDiskon = $TabelDiskonTable(this);
  late final $TabelPajakTable tabelPajak = $TabelPajakTable(this);
  late final $TabelBiayaTable tabelBiaya = $TabelBiayaTable(this);
  late final Index caraBayarNama = Index(
    'cara_bayar_nama',
    'CREATE UNIQUE INDEX cara_bayar_nama ON cara_bayar (toko_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
  );
  late final Index diskonToko = Index(
    'diskon_toko',
    'CREATE INDEX diskon_toko ON diskon (toko_id)',
  );
  late final Index pajakToko = Index(
    'pajak_toko',
    'CREATE INDEX pajak_toko ON pajak (toko_id)',
  );
  late final Index pajakBawaan = Index(
    'pajak_bawaan',
    'CREATE UNIQUE INDEX pajak_bawaan ON pajak (toko_id) WHERE bawaan = 1 AND dihapus_pada IS NULL',
  );
  late final Index biayaToko = Index(
    'biaya_toko',
    'CREATE INDEX biaya_toko ON biaya (toko_id)',
  );
  late final Index cadanganCatatanWaktu = Index(
    'cadangan_catatan_waktu',
    'CREATE INDEX cadangan_catatan_waktu ON cadangan_catatan (toko_id, dibuat_pada)',
  );
  late final Index kategoriNama = Index(
    'kategori_nama',
    'CREATE UNIQUE INDEX kategori_nama ON kategori (usaha_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
  );
  late final Index barangNama = Index(
    'barang_nama',
    'CREATE UNIQUE INDEX barang_nama ON barang (usaha_id, nama COLLATE NOCASE) WHERE dihapus_pada IS NULL',
  );
  late final Index barangKode = Index(
    'barang_kode',
    'CREATE UNIQUE INDEX barang_kode ON barang (usaha_id, kode COLLATE NOCASE) WHERE dihapus_pada IS NULL',
  );
  late final Index barangKategori = Index(
    'barang_kategori',
    'CREATE INDEX barang_kategori ON barang (kategori_id)',
  );
  late final $TabelPengaturanTable tabelPengaturan = $TabelPengaturanTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    tabelUsaha,
    tabelToko,
    tabelPerangkat,
    tabelStaf,
    tabelAktivitas,
    aktivitasTidakDiubah,
    aktivitasTidakDihapus,
    tabelKategori,
    tabelBarang,
    tabelLaci,
    tabelShift,
    tabelPelanggan,
    tabelPesananTertahan,
    tabelNota,
    tabelNotaBaris,
    tabelStokRiwayat,
    stokRiwayatTidakDiubah,
    stokRiwayatTidakDihapus,
    notaTidakDiubah,
    notaTidakDihapus,
    notaBarisTidakDiubah,
    notaBarisTidakDihapus,
    tabelStokLapisan,
    tabelNotaModal,
    notaModalTidakDiubah,
    notaModalTidakDihapus,
    tabelCaraBayar,
    tabelNotaBayar,
    notaBayarTidakDiubah,
    notaBayarTidakDihapus,
    tabelNotaBiaya,
    notaBiayaTidakDiubah,
    notaBiayaTidakDihapus,
    tabelKasbonCatatan,
    kasbonCatatanTidakDiubah,
    kasbonCatatanTidakDihapus,
    tabelShiftKas,
    shiftKasTidakDiubah,
    shiftKasTidakDihapus,
    tabelPrinter,
    tabelCetakStruk,
    cetakStrukTidakDiubah,
    cetakStrukTidakDihapus,
    tabelCadanganCatatan,
    cadanganCatatanTidakDiubah,
    cadanganCatatanTidakDihapus,
    tabelStok,
    stokIkutRiwayat,
    notaCocok,
    notaReturTidakLebih,
    notaBarisSebelumNota,
    notaBayarSebelumNota,
    notaBiayaSebelumNota,
    notaModalSebelumNota,
    shiftKasSaldo,
    stokRiwayatBarang,
    stokRiwayatNota,
    stokLapisanSisa,
    tabelPerangkatIni,
    tokoUsaha,
    tabelPercobaanPin,
    stafUsaha,
    aktivitasWaktu,
    laciNama,
    shiftLaciBerjalan,
    shiftStafBerjalan,
    shiftWaktu,
    shiftKasShift,
    tabelPrinterKategori,
    printerPerangkat,
    printerUtama,
    cetakStrukNota,
    pelangganNama,
    kasbonCatatanPelanggan,
    kasbonCatatanNota,
    notaWaktu,
    notaAsal,
    notaPelanggan,
    notaShift,
    notaBarisNota,
    notaBarisBarang,
    notaBarisAsal,
    tabelPesananBaris,
    tabelPesananBiaya,
    tabelKeranjang,
    tabelKeranjangBaris,
    tabelKeranjangBiaya,
    pesananTertahanToko,
    pesananBarisPesanan,
    pesananBiayaPesanan,
    tabelDiskon,
    tabelPajak,
    tabelBiaya,
    caraBayarNama,
    diskonToko,
    pajakToko,
    pajakBawaan,
    biayaToko,
    cadanganCatatanWaktu,
    kategoriNama,
    barangNama,
    barangKode,
    barangKategori,
    tabelPengaturan,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'aktivitas',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'aktivitas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'stok_riwayat',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'stok_riwayat',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_baris',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_baris',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_modal',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_modal',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_bayar',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_bayar',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_biaya',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_biaya',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kasbon_catatan',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'kasbon_catatan',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shift_kas',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shift_kas',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cetak_struk',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cetak_struk',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cadangan_catatan',
        limitUpdateKind: UpdateKind.update,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cadangan_catatan',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'stok_riwayat',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [TableUpdate('stok', kind: UpdateKind.insert)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_baris',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_bayar',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_biaya',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'nota_modal',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'shift_kas',
        limitUpdateKind: UpdateKind.insert,
      ),
      result: [],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'keranjang',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('keranjang_baris', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'keranjang',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('keranjang_biaya', kind: UpdateKind.delete)],
    ),
  ]);
}
