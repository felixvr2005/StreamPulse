// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_epg_programme_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedEpgProgrammeModelCollection on Isar {
  IsarCollection<CachedEpgProgrammeModel> get cachedEpgProgrammeModels =>
      this.collection();
}

const CachedEpgProgrammeModelSchema = CollectionSchema(
  name: r'CachedEpgProgrammeModel',
  id: -776916266622517632,
  properties: {
    r'cachedAtEpochMs': PropertySchema(
      id: 0,
      name: r'cachedAtEpochMs',
      type: IsarType.long,
    ),
    r'category': PropertySchema(
      id: 1,
      name: r'category',
      type: IsarType.string,
    ),
    r'channelId': PropertySchema(
      id: 2,
      name: r'channelId',
      type: IsarType.string,
    ),
    r'description': PropertySchema(
      id: 3,
      name: r'description',
      type: IsarType.string,
    ),
    r'iconUrl': PropertySchema(
      id: 4,
      name: r'iconUrl',
      type: IsarType.string,
    ),
    r'sourceUrl': PropertySchema(
      id: 5,
      name: r'sourceUrl',
      type: IsarType.string,
    ),
    r'start': PropertySchema(
      id: 6,
      name: r'start',
      type: IsarType.dateTime,
    ),
    r'stop': PropertySchema(
      id: 7,
      name: r'stop',
      type: IsarType.dateTime,
    ),
    r'title': PropertySchema(
      id: 8,
      name: r'title',
      type: IsarType.string,
    )
  },
  estimateSize: _cachedEpgProgrammeModelEstimateSize,
  serialize: _cachedEpgProgrammeModelSerialize,
  deserialize: _cachedEpgProgrammeModelDeserialize,
  deserializeProp: _cachedEpgProgrammeModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'channelId': IndexSchema(
      id: -8352446570702114816,
      name: r'channelId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'channelId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'start': IndexSchema(
      id: -5775659401471709184,
      name: r'start',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'start',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    ),
    r'stop': IndexSchema(
      id: 7123434482543040,
      name: r'stop',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'stop',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _cachedEpgProgrammeModelGetId,
  getLinks: _cachedEpgProgrammeModelGetLinks,
  attach: _cachedEpgProgrammeModelAttach,
  version: '3.1.0+1',
);

int _cachedEpgProgrammeModelEstimateSize(
  CachedEpgProgrammeModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.category;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.channelId.length * 3;
  {
    final value = object.description;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.iconUrl;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.sourceUrl.length * 3;
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _cachedEpgProgrammeModelSerialize(
  CachedEpgProgrammeModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.cachedAtEpochMs);
  writer.writeString(offsets[1], object.category);
  writer.writeString(offsets[2], object.channelId);
  writer.writeString(offsets[3], object.description);
  writer.writeString(offsets[4], object.iconUrl);
  writer.writeString(offsets[5], object.sourceUrl);
  writer.writeDateTime(offsets[6], object.start);
  writer.writeDateTime(offsets[7], object.stop);
  writer.writeString(offsets[8], object.title);
}

CachedEpgProgrammeModel _cachedEpgProgrammeModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedEpgProgrammeModel();
  object.cachedAtEpochMs = reader.readLong(offsets[0]);
  object.category = reader.readStringOrNull(offsets[1]);
  object.channelId = reader.readString(offsets[2]);
  object.description = reader.readStringOrNull(offsets[3]);
  object.iconUrl = reader.readStringOrNull(offsets[4]);
  object.id = id;
  object.sourceUrl = reader.readString(offsets[5]);
  object.start = reader.readDateTime(offsets[6]);
  object.stop = reader.readDateTime(offsets[7]);
  object.title = reader.readString(offsets[8]);
  return object;
}

P _cachedEpgProgrammeModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    case 7:
      return (reader.readDateTime(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedEpgProgrammeModelGetId(CachedEpgProgrammeModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cachedEpgProgrammeModelGetLinks(
    CachedEpgProgrammeModel object) {
  return [];
}

void _cachedEpgProgrammeModelAttach(
    IsarCollection<dynamic> col, Id id, CachedEpgProgrammeModel object) {
  object.id = id;
}

extension CachedEpgProgrammeModelQueryWhereSort
    on QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QWhere> {
  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterWhere>
      anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterWhere>
      anyStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'start'),
      );
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterWhere>
      anyStop() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'stop'),
      );
    });
  }
}

extension CachedEpgProgrammeModelQueryWhere on QueryBuilder<
    CachedEpgProgrammeModel, CachedEpgProgrammeModel, QWhereClause> {
  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> idNotEqualTo(Id id) {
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

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> idBetween(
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

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> channelIdEqualTo(String channelId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'channelId',
        value: [channelId],
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> channelIdNotEqualTo(String channelId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'channelId',
              lower: [],
              upper: [channelId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'channelId',
              lower: [channelId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'channelId',
              lower: [channelId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'channelId',
              lower: [],
              upper: [channelId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> startEqualTo(DateTime start) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'start',
        value: [start],
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> startNotEqualTo(DateTime start) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'start',
              lower: [],
              upper: [start],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'start',
              lower: [start],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'start',
              lower: [start],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'start',
              lower: [],
              upper: [start],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> startGreaterThan(
    DateTime start, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'start',
        lower: [start],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> startLessThan(
    DateTime start, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'start',
        lower: [],
        upper: [start],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> startBetween(
    DateTime lowerStart,
    DateTime upperStart, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'start',
        lower: [lowerStart],
        includeLower: includeLower,
        upper: [upperStart],
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> stopEqualTo(DateTime stop) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'stop',
        value: [stop],
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> stopNotEqualTo(DateTime stop) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stop',
              lower: [],
              upper: [stop],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stop',
              lower: [stop],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stop',
              lower: [stop],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'stop',
              lower: [],
              upper: [stop],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> stopGreaterThan(
    DateTime stop, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'stop',
        lower: [stop],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> stopLessThan(
    DateTime stop, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'stop',
        lower: [],
        upper: [stop],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterWhereClause> stopBetween(
    DateTime lowerStop,
    DateTime upperStop, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'stop',
        lower: [lowerStop],
        includeLower: includeLower,
        upper: [upperStop],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension CachedEpgProgrammeModelQueryFilter on QueryBuilder<
    CachedEpgProgrammeModel, CachedEpgProgrammeModel, QFilterCondition> {
  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> cachedAtEpochMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cachedAtEpochMs',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> cachedAtEpochMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'cachedAtEpochMs',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> cachedAtEpochMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'cachedAtEpochMs',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> cachedAtEpochMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'cachedAtEpochMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'category',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'category',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'category',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      categoryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      categoryMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'category',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'category',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> categoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'category',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'channelId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      channelIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      channelIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'channelId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channelId',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> channelIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'channelId',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'description',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'description',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'description',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      descriptionContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'description',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      descriptionMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'description',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'description',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> descriptionIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'description',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'iconUrl',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'iconUrl',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'iconUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'iconUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'iconUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'iconUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'iconUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'iconUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      iconUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'iconUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      iconUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'iconUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'iconUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> iconUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'iconUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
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

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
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

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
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

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'sourceUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'sourceUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'sourceUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'sourceUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'sourceUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      sourceUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      sourceUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> sourceUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> startEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'start',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> startGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'start',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> startLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'start',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> startBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'start',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> stopEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'stop',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> stopGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'stop',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> stopLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'stop',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> stopBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'stop',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'title',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
          QAfterFilterCondition>
      titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel,
      QAfterFilterCondition> titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }
}

extension CachedEpgProgrammeModelQueryObject on QueryBuilder<
    CachedEpgProgrammeModel, CachedEpgProgrammeModel, QFilterCondition> {}

extension CachedEpgProgrammeModelQueryLinks on QueryBuilder<
    CachedEpgProgrammeModel, CachedEpgProgrammeModel, QFilterCondition> {}

extension CachedEpgProgrammeModelQuerySortBy
    on QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QSortBy> {
  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByCachedAtEpochMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByCachedAtEpochMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByChannelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByChannelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByIconUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByIconUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortBySourceUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortBySourceUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'start', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'start', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByStop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stop', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByStopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stop', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension CachedEpgProgrammeModelQuerySortThenBy on QueryBuilder<
    CachedEpgProgrammeModel, CachedEpgProgrammeModel, QSortThenBy> {
  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByCachedAtEpochMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByCachedAtEpochMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByChannelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByChannelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByDescription() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByDescriptionDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'description', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByIconUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByIconUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'iconUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenBySourceUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenBySourceUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'start', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByStartDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'start', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByStop() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stop', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByStopDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'stop', Sort.desc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QAfterSortBy>
      thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }
}

extension CachedEpgProgrammeModelQueryWhereDistinct on QueryBuilder<
    CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct> {
  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByCachedAtEpochMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cachedAtEpochMs');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByCategory({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'category', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByChannelId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'channelId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByDescription({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'description', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByIconUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'iconUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctBySourceUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByStart() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'start');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByStop() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'stop');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, CachedEpgProgrammeModel, QDistinct>
      distinctByTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }
}

extension CachedEpgProgrammeModelQueryProperty on QueryBuilder<
    CachedEpgProgrammeModel, CachedEpgProgrammeModel, QQueryProperty> {
  QueryBuilder<CachedEpgProgrammeModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, int, QQueryOperations>
      cachedAtEpochMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cachedAtEpochMs');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, String?, QQueryOperations>
      categoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'category');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, String, QQueryOperations>
      channelIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'channelId');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, String?, QQueryOperations>
      descriptionProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'description');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, String?, QQueryOperations>
      iconUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'iconUrl');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, String, QQueryOperations>
      sourceUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceUrl');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, DateTime, QQueryOperations>
      startProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'start');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, DateTime, QQueryOperations>
      stopProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'stop');
    });
  }

  QueryBuilder<CachedEpgProgrammeModel, String, QQueryOperations>
      titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }
}
