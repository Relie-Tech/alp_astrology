// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'horoscope_collection.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetHoroscopeCollectionCollection on Isar {
  IsarCollection<HoroscopeCollection> get horoscopeCollections =>
      this.collection();
}

const HoroscopeCollectionSchema = CollectionSchema(
  name: r'HoroscopeCollection',
  id: 2618843125194316401,
  properties: {
    r'calculationType': PropertySchema(
      id: 0,
      name: r'calculationType',
      type: IsarType.string,
    ),
    r'clientId': PropertySchema(
      id: 1,
      name: r'clientId',
      type: IsarType.string,
    ),
    r'createdAt': PropertySchema(
      id: 2,
      name: r'createdAt',
      type: IsarType.dateTime,
    ),
    r'engineVersion': PropertySchema(
      id: 3,
      name: r'engineVersion',
      type: IsarType.string,
    ),
    r'errorMessage': PropertySchema(
      id: 4,
      name: r'errorMessage',
      type: IsarType.string,
    ),
    r'horoscopeId': PropertySchema(
      id: 5,
      name: r'horoscopeId',
      type: IsarType.string,
    ),
    r'inputSnapshotJson': PropertySchema(
      id: 6,
      name: r'inputSnapshotJson',
      type: IsarType.string,
    ),
    r'resultSnapshotJson': PropertySchema(
      id: 7,
      name: r'resultSnapshotJson',
      type: IsarType.string,
    ),
    r'status': PropertySchema(
      id: 8,
      name: r'status',
      type: IsarType.string,
    )
  },
  estimateSize: _horoscopeCollectionEstimateSize,
  serialize: _horoscopeCollectionSerialize,
  deserialize: _horoscopeCollectionDeserialize,
  deserializeProp: _horoscopeCollectionDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _horoscopeCollectionGetId,
  getLinks: _horoscopeCollectionGetLinks,
  attach: _horoscopeCollectionAttach,
  version: '3.1.0+1',
);

int _horoscopeCollectionEstimateSize(
  HoroscopeCollection object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.calculationType.length * 3;
  bytesCount += 3 + object.clientId.length * 3;
  bytesCount += 3 + object.engineVersion.length * 3;
  {
    final value = object.errorMessage;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.horoscopeId.length * 3;
  bytesCount += 3 + object.inputSnapshotJson.length * 3;
  bytesCount += 3 + object.resultSnapshotJson.length * 3;
  bytesCount += 3 + object.status.length * 3;
  return bytesCount;
}

void _horoscopeCollectionSerialize(
  HoroscopeCollection object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.calculationType);
  writer.writeString(offsets[1], object.clientId);
  writer.writeDateTime(offsets[2], object.createdAt);
  writer.writeString(offsets[3], object.engineVersion);
  writer.writeString(offsets[4], object.errorMessage);
  writer.writeString(offsets[5], object.horoscopeId);
  writer.writeString(offsets[6], object.inputSnapshotJson);
  writer.writeString(offsets[7], object.resultSnapshotJson);
  writer.writeString(offsets[8], object.status);
}

HoroscopeCollection _horoscopeCollectionDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = HoroscopeCollection();
  object.calculationType = reader.readString(offsets[0]);
  object.clientId = reader.readString(offsets[1]);
  object.createdAt = reader.readDateTime(offsets[2]);
  object.engineVersion = reader.readString(offsets[3]);
  object.errorMessage = reader.readStringOrNull(offsets[4]);
  object.horoscopeId = reader.readString(offsets[5]);
  object.id = id;
  object.inputSnapshotJson = reader.readString(offsets[6]);
  object.resultSnapshotJson = reader.readString(offsets[7]);
  object.status = reader.readString(offsets[8]);
  return object;
}

P _horoscopeCollectionDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readDateTime(offset)) as P;
    case 3:
      return (reader.readString(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _horoscopeCollectionGetId(HoroscopeCollection object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _horoscopeCollectionGetLinks(
    HoroscopeCollection object) {
  return [];
}

void _horoscopeCollectionAttach(
    IsarCollection<dynamic> col, Id id, HoroscopeCollection object) {
  object.id = id;
}

extension HoroscopeCollectionQueryWhereSort
    on QueryBuilder<HoroscopeCollection, HoroscopeCollection, QWhere> {
  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension HoroscopeCollectionQueryWhere
    on QueryBuilder<HoroscopeCollection, HoroscopeCollection, QWhereClause> {
  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterWhereClause>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterWhereClause>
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

extension HoroscopeCollectionQueryFilter on QueryBuilder<HoroscopeCollection,
    HoroscopeCollection, QFilterCondition> {
  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'calculationType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'calculationType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'calculationType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'calculationType',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'calculationType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'calculationType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'calculationType',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'calculationType',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'calculationType',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      calculationTypeIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'calculationType',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clientId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'clientId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'clientId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'clientId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'clientId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'clientId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'clientId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'clientId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'clientId',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      clientIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'clientId',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      createdAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      createdAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      createdAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'createdAt',
        value: value,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      createdAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'createdAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'engineVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'engineVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'engineVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'engineVersion',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'engineVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'engineVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'engineVersion',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'engineVersion',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'engineVersion',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      engineVersionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'engineVersion',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'errorMessage',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'errorMessage',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'errorMessage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'errorMessage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'errorMessage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'errorMessage',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'errorMessage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'errorMessage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'errorMessage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'errorMessage',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'errorMessage',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      errorMessageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'errorMessage',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'horoscopeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'horoscopeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'horoscopeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'horoscopeId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'horoscopeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'horoscopeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'horoscopeId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'horoscopeId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'horoscopeId',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      horoscopeIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'horoscopeId',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'inputSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'inputSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'inputSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'inputSnapshotJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'inputSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'inputSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'inputSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'inputSnapshotJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'inputSnapshotJson',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      inputSnapshotJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'inputSnapshotJson',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'resultSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'resultSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'resultSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'resultSnapshotJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'resultSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'resultSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'resultSnapshotJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'resultSnapshotJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'resultSnapshotJson',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      resultSnapshotJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'resultSnapshotJson',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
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

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }
}

extension HoroscopeCollectionQueryObject on QueryBuilder<HoroscopeCollection,
    HoroscopeCollection, QFilterCondition> {}

extension HoroscopeCollectionQueryLinks on QueryBuilder<HoroscopeCollection,
    HoroscopeCollection, QFilterCondition> {}

extension HoroscopeCollectionQuerySortBy
    on QueryBuilder<HoroscopeCollection, HoroscopeCollection, QSortBy> {
  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByCalculationType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calculationType', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByCalculationTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calculationType', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByClientIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByEngineVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'engineVersion', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByEngineVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'engineVersion', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByErrorMessage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByErrorMessageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByHoroscopeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'horoscopeId', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByHoroscopeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'horoscopeId', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByInputSnapshotJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inputSnapshotJson', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByInputSnapshotJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inputSnapshotJson', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByResultSnapshotJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultSnapshotJson', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByResultSnapshotJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultSnapshotJson', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension HoroscopeCollectionQuerySortThenBy
    on QueryBuilder<HoroscopeCollection, HoroscopeCollection, QSortThenBy> {
  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByCalculationType() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calculationType', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByCalculationTypeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'calculationType', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByClientId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByClientIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'clientId', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByCreatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'createdAt', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByEngineVersion() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'engineVersion', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByEngineVersionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'engineVersion', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByErrorMessage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByErrorMessageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByHoroscopeId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'horoscopeId', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByHoroscopeIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'horoscopeId', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByInputSnapshotJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inputSnapshotJson', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByInputSnapshotJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'inputSnapshotJson', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByResultSnapshotJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultSnapshotJson', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByResultSnapshotJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'resultSnapshotJson', Sort.desc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QAfterSortBy>
      thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }
}

extension HoroscopeCollectionQueryWhereDistinct
    on QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct> {
  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByCalculationType({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'calculationType',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByClientId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'clientId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByCreatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'createdAt');
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByEngineVersion({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'engineVersion',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByErrorMessage({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'errorMessage', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByHoroscopeId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'horoscopeId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByInputSnapshotJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'inputSnapshotJson',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByResultSnapshotJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'resultSnapshotJson',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<HoroscopeCollection, HoroscopeCollection, QDistinct>
      distinctByStatus({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }
}

extension HoroscopeCollectionQueryProperty
    on QueryBuilder<HoroscopeCollection, HoroscopeCollection, QQueryProperty> {
  QueryBuilder<HoroscopeCollection, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<HoroscopeCollection, String, QQueryOperations>
      calculationTypeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'calculationType');
    });
  }

  QueryBuilder<HoroscopeCollection, String, QQueryOperations>
      clientIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'clientId');
    });
  }

  QueryBuilder<HoroscopeCollection, DateTime, QQueryOperations>
      createdAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'createdAt');
    });
  }

  QueryBuilder<HoroscopeCollection, String, QQueryOperations>
      engineVersionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'engineVersion');
    });
  }

  QueryBuilder<HoroscopeCollection, String?, QQueryOperations>
      errorMessageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'errorMessage');
    });
  }

  QueryBuilder<HoroscopeCollection, String, QQueryOperations>
      horoscopeIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'horoscopeId');
    });
  }

  QueryBuilder<HoroscopeCollection, String, QQueryOperations>
      inputSnapshotJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'inputSnapshotJson');
    });
  }

  QueryBuilder<HoroscopeCollection, String, QQueryOperations>
      resultSnapshotJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'resultSnapshotJson');
    });
  }

  QueryBuilder<HoroscopeCollection, String, QQueryOperations> statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }
}
