// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'license_collection.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetLicenseCollectionCollection on Isar {
  IsarCollection<LicenseCollection> get licenseCollections => this.collection();
}

const LicenseCollectionSchema = CollectionSchema(
  name: r'LicenseCollection',
  id: -1183856887212653118,
  properties: {
    r'deviceFingerprint': PropertySchema(
      id: 0,
      name: r'deviceFingerprint',
      type: IsarType.string,
    ),
    r'expiresAt': PropertySchema(
      id: 1,
      name: r'expiresAt',
      type: IsarType.dateTime,
    ),
    r'issuedAt': PropertySchema(
      id: 2,
      name: r'issuedAt',
      type: IsarType.dateTime,
    ),
    r'lastValidatedAt': PropertySchema(
      id: 3,
      name: r'lastValidatedAt',
      type: IsarType.dateTime,
    ),
    r'licenseId': PropertySchema(
      id: 4,
      name: r'licenseId',
      type: IsarType.string,
    ),
    r'licenseKey': PropertySchema(
      id: 5,
      name: r'licenseKey',
      type: IsarType.string,
    ),
    r'planName': PropertySchema(
      id: 6,
      name: r'planName',
      type: IsarType.string,
    ),
    r'status': PropertySchema(
      id: 7,
      name: r'status',
      type: IsarType.string,
    )
  },
  estimateSize: _licenseCollectionEstimateSize,
  serialize: _licenseCollectionSerialize,
  deserialize: _licenseCollectionDeserialize,
  deserializeProp: _licenseCollectionDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _licenseCollectionGetId,
  getLinks: _licenseCollectionGetLinks,
  attach: _licenseCollectionAttach,
  version: '3.1.0+1',
);

int _licenseCollectionEstimateSize(
  LicenseCollection object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.deviceFingerprint.length * 3;
  bytesCount += 3 + object.licenseId.length * 3;
  bytesCount += 3 + object.licenseKey.length * 3;
  bytesCount += 3 + object.planName.length * 3;
  bytesCount += 3 + object.status.length * 3;
  return bytesCount;
}

void _licenseCollectionSerialize(
  LicenseCollection object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.deviceFingerprint);
  writer.writeDateTime(offsets[1], object.expiresAt);
  writer.writeDateTime(offsets[2], object.issuedAt);
  writer.writeDateTime(offsets[3], object.lastValidatedAt);
  writer.writeString(offsets[4], object.licenseId);
  writer.writeString(offsets[5], object.licenseKey);
  writer.writeString(offsets[6], object.planName);
  writer.writeString(offsets[7], object.status);
}

LicenseCollection _licenseCollectionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = LicenseCollection();
  object.deviceFingerprint = reader.readString(offsets[0]);
  object.expiresAt = reader.readDateTime(offsets[1]);
  object.id = id;
  object.issuedAt = reader.readDateTime(offsets[2]);
  object.lastValidatedAt = reader.readDateTimeOrNull(offsets[3]);
  object.licenseId = reader.readString(offsets[4]);
  object.licenseKey = reader.readString(offsets[5]);
  object.planName = reader.readString(offsets[6]);
  object.status = reader.readString(offsets[7]);
  return object;
}

P _licenseCollectionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readDateTime(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readDateTimeOrNull(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _licenseCollectionGetId(LicenseCollection object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _licenseCollectionGetLinks(
    LicenseCollection object) {
  return [];
}

void _licenseCollectionAttach(
    IsarCollection<dynamic> col, Id id, LicenseCollection object) {
  object.id = id;
}

extension LicenseCollectionQueryWhereSort
    on QueryBuilder<LicenseCollection, LicenseCollection, QWhere> {
  QueryBuilder<LicenseCollection, LicenseCollection, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension LicenseCollectionQueryWhere
    on QueryBuilder<LicenseCollection, LicenseCollection, QWhereClause> {
  QueryBuilder<LicenseCollection, LicenseCollection, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterWhereClause>
      idNotEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            )
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            );
      } else {
        return query
            .addWhereClause(
              IdWhereClause.greaterThan(lower: id, includeLower: false),
            )
            .addWhereClause(
              IdWhereClause.lessThan(upper: id, includeUpper: false),
            );
      }
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterWhereClause>
      idBetween(
    Id lowerId,
    Id upperId, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: lowerId,
        includeLower: includeLower,
        upper: upperId,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension LicenseCollectionQueryFilter
    on QueryBuilder<LicenseCollection, LicenseCollection, QFilterCondition> {
  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceFingerprint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'deviceFingerprint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'deviceFingerprint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'deviceFingerprint',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'deviceFingerprint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'deviceFingerprint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'deviceFingerprint',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'deviceFingerprint',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'deviceFingerprint',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      deviceFingerprintIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'deviceFingerprint',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      expiresAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'expiresAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      expiresAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'expiresAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      expiresAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'expiresAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      expiresAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'expiresAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      idGreaterThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      idLessThan(
    Id value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      idBetween(
    Id lower,
    Id upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'id',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      issuedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'issuedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      issuedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'issuedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      issuedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'issuedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      issuedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'issuedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      lastValidatedAtIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'lastValidatedAt',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      lastValidatedAtIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'lastValidatedAt',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      lastValidatedAtEqualTo(DateTime? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastValidatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      lastValidatedAtGreaterThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastValidatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      lastValidatedAtLessThan(
    DateTime? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastValidatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      lastValidatedAtBetween(
    DateTime? lower,
    DateTime? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastValidatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'licenseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'licenseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'licenseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'licenseId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'licenseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'licenseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'licenseId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'licenseId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'licenseId',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'licenseId',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'licenseKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'licenseKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'licenseKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'licenseKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'licenseKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'licenseKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'licenseKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'licenseKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'licenseKey',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      licenseKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'licenseKey',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'planName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'planName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'planName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'planName',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'planName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'planName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'planName',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'planName',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'planName',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      planNameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'planName',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'status',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }
}

extension LicenseCollectionQueryObject
    on QueryBuilder<LicenseCollection, LicenseCollection, QFilterCondition> {}

extension LicenseCollectionQueryLinks
    on QueryBuilder<LicenseCollection, LicenseCollection, QFilterCondition> {}

extension LicenseCollectionQuerySortBy
    on QueryBuilder<LicenseCollection, LicenseCollection, QSortBy> {
  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByDeviceFingerprint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceFingerprint', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByDeviceFingerprintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceFingerprint', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByExpiresAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByIssuedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuedAt', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByIssuedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuedAt', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByLastValidatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastValidatedAt', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByLastValidatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastValidatedAt', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByLicenseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseId', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByLicenseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseId', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByLicenseKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseKey', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByLicenseKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseKey', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByPlanName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planName', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByPlanNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planName', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension LicenseCollectionQuerySortThenBy
    on QueryBuilder<LicenseCollection, LicenseCollection, QSortThenBy> {
  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByDeviceFingerprint() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceFingerprint', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByDeviceFingerprintDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'deviceFingerprint', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByExpiresAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'expiresAt', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByIssuedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuedAt', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByIssuedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'issuedAt', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByLastValidatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastValidatedAt', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByLastValidatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastValidatedAt', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByLicenseId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseId', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByLicenseIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseId', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByLicenseKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseKey', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByLicenseKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'licenseKey', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByPlanName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planName', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByPlanNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'planName', Sort.desc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QAfterSortBy>
      thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension LicenseCollectionQueryWhereDistinct
    on QueryBuilder<LicenseCollection, LicenseCollection, QDistinct> {
  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByDeviceFingerprint({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'deviceFingerprint',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByExpiresAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'expiresAt');
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByIssuedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'issuedAt');
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByLastValidatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastValidatedAt');
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByLicenseId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'licenseId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByLicenseKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'licenseKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByPlanName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'planName', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<LicenseCollection, LicenseCollection, QDistinct>
      distinctByStatus({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }
}

extension LicenseCollectionQueryProperty
    on QueryBuilder<LicenseCollection, LicenseCollection, QQueryProperty> {
  QueryBuilder<LicenseCollection, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<LicenseCollection, String, QQueryOperations>
      deviceFingerprintProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'deviceFingerprint');
    });
  }

  QueryBuilder<LicenseCollection, DateTime, QQueryOperations>
      expiresAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'expiresAt');
    });
  }

  QueryBuilder<LicenseCollection, DateTime, QQueryOperations>
      issuedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'issuedAt');
    });
  }

  QueryBuilder<LicenseCollection, DateTime?, QQueryOperations>
      lastValidatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastValidatedAt');
    });
  }

  QueryBuilder<LicenseCollection, String, QQueryOperations>
      licenseIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'licenseId');
    });
  }

  QueryBuilder<LicenseCollection, String, QQueryOperations>
      licenseKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'licenseKey');
    });
  }

  QueryBuilder<LicenseCollection, String, QQueryOperations> planNameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'planName');
    });
  }

  QueryBuilder<LicenseCollection, String, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }
}
