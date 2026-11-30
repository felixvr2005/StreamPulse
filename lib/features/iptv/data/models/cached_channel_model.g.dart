// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_channel_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetCachedChannelModelCollection on Isar {
  IsarCollection<CachedChannelModel> get cachedChannelModels =>
      this.collection();
}

const CachedChannelModelSchema = CollectionSchema(
  name: r'CachedChannelModel',
  id: 4068801344163185152,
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
    r'epgId': PropertySchema(
      id: 3,
      name: r'epgId',
      type: IsarType.string,
    ),
    r'httpHeadersJson': PropertySchema(
      id: 4,
      name: r'httpHeadersJson',
      type: IsarType.string,
    ),
    r'name': PropertySchema(
      id: 5,
      name: r'name',
      type: IsarType.string,
    ),
    r'sourceUrl': PropertySchema(
      id: 6,
      name: r'sourceUrl',
      type: IsarType.string,
    ),
    r'urlLogo': PropertySchema(
      id: 7,
      name: r'urlLogo',
      type: IsarType.string,
    ),
    r'urlStream': PropertySchema(
      id: 8,
      name: r'urlStream',
      type: IsarType.string,
    )
  },
  estimateSize: _cachedChannelModelEstimateSize,
  serialize: _cachedChannelModelSerialize,
  deserialize: _cachedChannelModelDeserialize,
  deserializeProp: _cachedChannelModelDeserializeProp,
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
    r'category': IndexSchema(
      id: -7560358558326324224,
      name: r'category',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'category',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'epgId': IndexSchema(
      id: 7630417913149996032,
      name: r'epgId',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'epgId',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'sourceUrl_category': IndexSchema(
      id: -6665758581999431680,
      name: r'sourceUrl_category',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'sourceUrl',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'category',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _cachedChannelModelGetId,
  getLinks: _cachedChannelModelGetLinks,
  attach: _cachedChannelModelAttach,
  version: '3.1.0+1',
);

int _cachedChannelModelEstimateSize(
  CachedChannelModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.category.length * 3;
  bytesCount += 3 + object.channelId.length * 3;
  {
    final value = object.epgId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.httpHeadersJson.length * 3;
  bytesCount += 3 + object.name.length * 3;
  bytesCount += 3 + object.sourceUrl.length * 3;
  {
    final value = object.urlLogo;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.urlStream.length * 3;
  return bytesCount;
}

void _cachedChannelModelSerialize(
  CachedChannelModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeLong(offsets[0], object.cachedAtEpochMs);
  writer.writeString(offsets[1], object.category);
  writer.writeString(offsets[2], object.channelId);
  writer.writeString(offsets[3], object.epgId);
  writer.writeString(offsets[4], object.httpHeadersJson);
  writer.writeString(offsets[5], object.name);
  writer.writeString(offsets[6], object.sourceUrl);
  writer.writeString(offsets[7], object.urlLogo);
  writer.writeString(offsets[8], object.urlStream);
}

CachedChannelModel _cachedChannelModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = CachedChannelModel();
  object.cachedAtEpochMs = reader.readLong(offsets[0]);
  object.category = reader.readString(offsets[1]);
  object.channelId = reader.readString(offsets[2]);
  object.epgId = reader.readStringOrNull(offsets[3]);
  object.httpHeadersJson = reader.readString(offsets[4]);
  object.id = id;
  object.name = reader.readString(offsets[5]);
  object.sourceUrl = reader.readString(offsets[6]);
  object.urlLogo = reader.readStringOrNull(offsets[7]);
  object.urlStream = reader.readString(offsets[8]);
  return object;
}

P _cachedChannelModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readLong(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readString(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readString(offset)) as P;
    case 5:
      return (reader.readString(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readStringOrNull(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _cachedChannelModelGetId(CachedChannelModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _cachedChannelModelGetLinks(
    CachedChannelModel object) {
  return [];
}

void _cachedChannelModelAttach(
    IsarCollection<dynamic> col, Id id, CachedChannelModel object) {
  object.id = id;
}

extension CachedChannelModelQueryWhereSort
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QWhere> {
  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension CachedChannelModelQueryWhere
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QWhereClause> {
  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      channelIdEqualTo(String channelId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'channelId',
        value: [channelId],
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      channelIdNotEqualTo(String channelId) {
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      categoryEqualTo(String category) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'category',
        value: [category],
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      categoryNotEqualTo(String category) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'category',
              lower: [],
              upper: [category],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'category',
              lower: [category],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'category',
              lower: [category],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'category',
              lower: [],
              upper: [category],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      epgIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'epgId',
        value: [null],
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      epgIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'epgId',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      epgIdEqualTo(String? epgId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'epgId',
        value: [epgId],
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      epgIdNotEqualTo(String? epgId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'epgId',
              lower: [],
              upper: [epgId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'epgId',
              lower: [epgId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'epgId',
              lower: [epgId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'epgId',
              lower: [],
              upper: [epgId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      sourceUrlEqualToAnyCategory(String sourceUrl) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sourceUrl_category',
        value: [sourceUrl],
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      sourceUrlNotEqualToAnyCategory(String sourceUrl) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [],
              upper: [sourceUrl],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [sourceUrl],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [sourceUrl],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [],
              upper: [sourceUrl],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      sourceUrlCategoryEqualTo(String sourceUrl, String category) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'sourceUrl_category',
        value: [sourceUrl, category],
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterWhereClause>
      sourceUrlEqualToCategoryNotEqualTo(String sourceUrl, String category) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [sourceUrl],
              upper: [sourceUrl, category],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [sourceUrl, category],
              includeLower: false,
              upper: [sourceUrl],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [sourceUrl, category],
              includeLower: false,
              upper: [sourceUrl],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'sourceUrl_category',
              lower: [sourceUrl],
              upper: [sourceUrl, category],
              includeUpper: false,
            ));
      }
    });
  }
}

extension CachedChannelModelQueryFilter
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QFilterCondition> {
  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      cachedAtEpochMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'cachedAtEpochMs',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      cachedAtEpochMsGreaterThan(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      cachedAtEpochMsLessThan(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      cachedAtEpochMsBetween(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryEqualTo(
    String value, {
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryGreaterThan(
    String value, {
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryLessThan(
    String value, {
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryBetween(
    String lower,
    String upper, {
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryStartsWith(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryEndsWith(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'category',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'category',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'category',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      categoryIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'category',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdEqualTo(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdGreaterThan(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdLessThan(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdBetween(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdStartsWith(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdEndsWith(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'channelId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channelId',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      channelIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'channelId',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'epgId',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'epgId',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'epgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'epgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'epgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'epgId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'epgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'epgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'epgId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'epgId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'epgId',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      epgIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'epgId',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'httpHeadersJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'httpHeadersJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'httpHeadersJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'httpHeadersJson',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'httpHeadersJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'httpHeadersJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'httpHeadersJson',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'httpHeadersJson',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'httpHeadersJson',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      httpHeadersJsonIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'httpHeadersJson',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'name',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'name',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'name',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      nameIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'name',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlEqualTo(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlGreaterThan(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlLessThan(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlBetween(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlStartsWith(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlEndsWith(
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

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'sourceUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'sourceUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'sourceUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      sourceUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'sourceUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'urlLogo',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'urlLogo',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'urlLogo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'urlLogo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'urlLogo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'urlLogo',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'urlLogo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'urlLogo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'urlLogo',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'urlLogo',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'urlLogo',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlLogoIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'urlLogo',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'urlStream',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'urlStream',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'urlStream',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'urlStream',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'urlStream',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'urlStream',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'urlStream',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'urlStream',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'urlStream',
        value: '',
      ));
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterFilterCondition>
      urlStreamIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'urlStream',
        value: '',
      ));
    });
  }
}

extension CachedChannelModelQueryObject
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QFilterCondition> {}

extension CachedChannelModelQueryLinks
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QFilterCondition> {}

extension CachedChannelModelQuerySortBy
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QSortBy> {
  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByCachedAtEpochMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByCachedAtEpochMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByChannelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByChannelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByEpgId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'epgId', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByEpgIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'epgId', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByHttpHeadersJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'httpHeadersJson', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByHttpHeadersJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'httpHeadersJson', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortBySourceUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortBySourceUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByUrlLogo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlLogo', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByUrlLogoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlLogo', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByUrlStream() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlStream', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      sortByUrlStreamDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlStream', Sort.desc);
    });
  }
}

extension CachedChannelModelQuerySortThenBy
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QSortThenBy> {
  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByCachedAtEpochMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByCachedAtEpochMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'cachedAtEpochMs', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByCategory() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByCategoryDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'category', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByChannelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByChannelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByEpgId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'epgId', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByEpgIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'epgId', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByHttpHeadersJson() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'httpHeadersJson', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByHttpHeadersJsonDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'httpHeadersJson', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByName() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByNameDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'name', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenBySourceUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenBySourceUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'sourceUrl', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByUrlLogo() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlLogo', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByUrlLogoDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlLogo', Sort.desc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByUrlStream() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlStream', Sort.asc);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QAfterSortBy>
      thenByUrlStreamDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'urlStream', Sort.desc);
    });
  }
}

extension CachedChannelModelQueryWhereDistinct
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct> {
  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByCachedAtEpochMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'cachedAtEpochMs');
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByCategory({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'category', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByChannelId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'channelId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByEpgId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'epgId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByHttpHeadersJson({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'httpHeadersJson',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByName({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'name', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctBySourceUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'sourceUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByUrlLogo({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'urlLogo', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<CachedChannelModel, CachedChannelModel, QDistinct>
      distinctByUrlStream({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'urlStream', caseSensitive: caseSensitive);
    });
  }
}

extension CachedChannelModelQueryProperty
    on QueryBuilder<CachedChannelModel, CachedChannelModel, QQueryProperty> {
  QueryBuilder<CachedChannelModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<CachedChannelModel, int, QQueryOperations>
      cachedAtEpochMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'cachedAtEpochMs');
    });
  }

  QueryBuilder<CachedChannelModel, String, QQueryOperations>
      categoryProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'category');
    });
  }

  QueryBuilder<CachedChannelModel, String, QQueryOperations>
      channelIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'channelId');
    });
  }

  QueryBuilder<CachedChannelModel, String?, QQueryOperations> epgIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'epgId');
    });
  }

  QueryBuilder<CachedChannelModel, String, QQueryOperations>
      httpHeadersJsonProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'httpHeadersJson');
    });
  }

  QueryBuilder<CachedChannelModel, String, QQueryOperations> nameProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'name');
    });
  }

  QueryBuilder<CachedChannelModel, String, QQueryOperations>
      sourceUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'sourceUrl');
    });
  }

  QueryBuilder<CachedChannelModel, String?, QQueryOperations>
      urlLogoProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'urlLogo');
    });
  }

  QueryBuilder<CachedChannelModel, String, QQueryOperations>
      urlStreamProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'urlStream');
    });
  }
}
