// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vod_remote_config_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetVodRemoteConfigModelCollection on Isar {
  IsarCollection<VodRemoteConfigModel> get vodRemoteConfigModels =>
      this.collection();
}

const VodRemoteConfigModelSchema = CollectionSchema(
  name: r'VodRemoteConfigModel',
  id: -6386195984747247616,
  properties: {
    r'cachedAt': PropertySchema(
      id: 0,
      name: r'cachedAt',
      type: IsarType.dateTime,
    ),
    r'jsonRaw': PropertySchema(
      id: 1,
      name: r'jsonRaw',
      type: IsarType.string,
    )
  },
  estimateSize: _vodRemoteConfigModelEstimateSize,
  serialize: _vodRemoteConfigModelSerialize,
  deserialize: _vodRemoteConfigModelDeserialize,
  deserializeProp: _vodRemoteConfigModelDeserializeProp,
  idName: r'id',
  indexes: {},
  links: {},
  embeddedSchemas: {},
  getId: _vodRemoteConfigModelGetId,
  getLinks: _vodRemoteConfigModelGetLinks,
  attach: _vodRemoteConfigModelAttach,
  version: '3.1.0+1',
);

int _vodRemoteConfigModelEstimateSize(
  VodRemoteConfigModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.jsonRaw.length * 3;
  return bytesCount;
}

void _vodRemoteConfigModelSerialize(
  VodRemoteConfigModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeDateTime(offsets[0], object.cachedAt);
  writer.writeString(offsets[1], object.jsonRaw);
}

VodRemoteConfigModel _vodRemoteConfigModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = VodRemoteConfigModel();
  object.cachedAt = reader.readDateTime(offsets[0]);
  object.id = id;
  object.jsonRaw = reader.readString(offsets[1]);
  return object;
}

P _vodRemoteConfigModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readDateTime(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _vodRemoteConfigModelGetId(VodRemoteConfigModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _vodRemoteConfigModelGetLinks(
    VodRemoteConfigModel object) {
  return [];
}

void _vodRemoteConfigModelAttach(
    IsarCollection<dynamic> col, Id id, VodRemoteConfigModel object) {
  object.id = id;
}

extension VodRemoteConfigModelQueryWhereSort
    on QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QWhere> {
  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension VodRemoteConfigModelQueryWhere
    on QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QWhereClause> {
  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterWhereClause>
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

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterWhereClause>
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

extension VodRemoteConfigModelQueryFilter on QueryBuilder<VodRemoteConfigModel,
    VodRemoteConfigModel, QFilterCondition> {
  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> cachedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cachedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> cachedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cachedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> cachedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cachedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> cachedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cachedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> idGreaterThan(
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

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> idLessThan(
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

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> idBetween(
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

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'jsonRaw',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'jsonRaw',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'jsonRaw',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'jsonRaw',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'jsonRaw',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'jsonRaw',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
          QAfterFilterCondition>
      jsonRawContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'jsonRaw',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
          QAfterFilterCondition>
      jsonRawMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'jsonRaw',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'jsonRaw',
        value: '',
      ));
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel,
      QAfterFilterCondition> jsonRawIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'jsonRaw',
        value: '',
      ));
    });
  }
}

extension VodRemoteConfigModelQueryObject on QueryBuilder<VodRemoteConfigModel,
    VodRemoteConfigModel, QFilterCondition> {}

extension VodRemoteConfigModelQueryLinks on QueryBuilder<VodRemoteConfigModel,
    VodRemoteConfigModel, QFilterCondition> {}

extension VodRemoteConfigModelQuerySortBy
    on QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QSortBy> {
  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      sortByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.asc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      sortByCachedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.desc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      sortByJsonRaw() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonRaw', Sort.asc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      sortByJsonRawDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonRaw', Sort.desc);
    });
  }
}

extension VodRemoteConfigModelQuerySortThenBy
    on QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QSortThenBy> {
  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      thenByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.asc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      thenByCachedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAt', Sort.desc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      thenByJsonRaw() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonRaw', Sort.asc);
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QAfterSortBy>
      thenByJsonRawDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'jsonRaw', Sort.desc);
    });
  }
}

extension VodRemoteConfigModelQueryWhereDistinct
    on QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QDistinct> {
  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QDistinct>
      distinctByCachedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cachedAt');
    });
  }

  QueryBuilder<VodRemoteConfigModel, VodRemoteConfigModel, QDistinct>
      distinctByJsonRaw({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'jsonRaw', caseSensitive: caseSensitive);
    });
  }
}

extension VodRemoteConfigModelQueryProperty on QueryBuilder<
    VodRemoteConfigModel, VodRemoteConfigModel, QQueryProperty> {
  QueryBuilder<VodRemoteConfigModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<VodRemoteConfigModel, DateTime, QQueryOperations>
      cachedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cachedAt');
    });
  }

  QueryBuilder<VodRemoteConfigModel, String, QQueryOperations>
      jsonRawProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'jsonRaw');
    });
  }
}
