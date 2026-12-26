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
  late final $TabelPerangkatIniTable tabelPerangkatIni =
      $TabelPerangkatIniTable(this);
  late final Index tokoUsaha = Index(
    'toko_usaha',
    'CREATE INDEX toko_usaha ON toko (usaha_id)',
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
    tabelPercobaanPin,
    stafUsaha,
    aktivitasWaktu,
    tabelPerangkatIni,
    tokoUsaha,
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
  ]);
}
