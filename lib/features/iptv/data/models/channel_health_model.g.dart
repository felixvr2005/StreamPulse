// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_health_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetChannelHealthModelCollection on Isar {
  IsarCollection<ChannelHealthModel> get channelHealthModels =>
      this.collection();
}

const ChannelHealthModelSchema = CollectionSchema(
  name: r'ChannelHealthModel',
  id: 6886655016406512640,
  properties: {
    r'channelId': PropertySchema(
      id: 0,
      name: r'channelId',
      type: IsarType.string,
    ),
    r'errorMessage': PropertySchema(
      id: 1,
      name: r'errorMessage',
      type: IsarType.string,
    ),
    r'isExpired': PropertySchema(
      id: 2,
      name: r'isExpired',
      type: IsarType.bool,
    ),
    r'lastChecked': PropertySchema(
      id: 3,
      name: r'lastChecked',
      type: IsarType.dateTime,
    ),
    r'latencyMs': PropertySchema(
      id: 4,
      name: r'latencyMs',
      type: IsarType.long,
    ),
    r'status': PropertySchema(
      id: 5,
      name: r'status',
      type: IsarType.string,
      enumMap: _ChannelHealthModelstatusEnumValueMap,
    ),
    r'statusCode': PropertySchema(
      id: 6,
      name: r'statusCode',
      type: IsarType.long,
    ),
    r'streamUrl': PropertySchema(
      id: 7,
      name: r'streamUrl',
      type: IsarType.string,
    )
  },
  estimateSize: _channelHealthModelEstimateSize,
  serialize: _channelHealthModelSerialize,
  deserialize: _channelHealthModelDeserialize,
  deserializeProp: _channelHealthModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'streamUrl': IndexSchema(
      id: 7574243354797263872,
      name: r'streamUrl',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'streamUrl',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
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
    r'status': IndexSchema(
      id: -107785170620420288,
      name: r'status',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'status',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    ),
    r'lastChecked': IndexSchema(
      id: -192246835927752064,
      name: r'lastChecked',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'lastChecked',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _channelHealthModelGetId,
  getLinks: _channelHealthModelGetLinks,
  attach: _channelHealthModelAttach,
  version: '3.1.0+1',
);

int _channelHealthModelEstimateSize(
  ChannelHealthModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.channelId.length * 3;
  {
    final value = object.errorMessage;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.status.name.length * 3;
  bytesCount += 3 + object.streamUrl.length * 3;
  return bytesCount;
}

void _channelHealthModelSerialize(
  ChannelHealthModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.channelId);
  writer.writeString(offsets[1], object.errorMessage);
  writer.writeBool(offsets[2], object.isExpired);
  writer.writeDateTime(offsets[3], object.lastChecked);
  writer.writeLong(offsets[4], object.latencyMs);
  writer.writeString(offsets[5], object.status.name);
  writer.writeLong(offsets[6], object.statusCode);
  writer.writeString(offsets[7], object.streamUrl);
}

ChannelHealthModel _channelHealthModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = ChannelHealthModel();
  object.channelId = reader.readString(offsets[0]);
  object.errorMessage = reader.readStringOrNull(offsets[1]);
  object.id = id;
  object.lastChecked = reader.readDateTime(offsets[3]);
  object.latencyMs = reader.readLong(offsets[4]);
  object.status = _ChannelHealthModelstatusValueEnumMap[
          reader.readStringOrNull(offsets[5])] ??
      HealthStatus.healthy;
  object.statusCode = reader.readLongOrNull(offsets[6]);
  object.streamUrl = reader.readString(offsets[7]);
  return object;
}

P _channelHealthModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readString(offset)) as P;
    case 1:
      return (reader.readStringOrNull(offset)) as P;
    case 2:
      return (reader.readBool(offset)) as P;
    case 3:
      return (reader.readDateTime(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (_ChannelHealthModelstatusValueEnumMap[
              reader.readStringOrNull(offset)] ??
          HealthStatus.healthy) as P;
    case 6:
      return (reader.readLongOrNull(offset)) as P;
    case 7:
      return (reader.readString(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

const _ChannelHealthModelstatusEnumValueMap = {
  r'healthy': r'healthy',
  r'degraded': r'degraded',
  r'offline': r'offline',
};
const _ChannelHealthModelstatusValueEnumMap = {
  r'healthy': HealthStatus.healthy,
  r'degraded': HealthStatus.degraded,
  r'offline': HealthStatus.offline,
};

Id _channelHealthModelGetId(ChannelHealthModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _channelHealthModelGetLinks(
    ChannelHealthModel object) {
  return [];
}

void _channelHealthModelAttach(
    IsarCollection<dynamic> col, Id id, ChannelHealthModel object) {
  object.id = id;
}

extension ChannelHealthModelByIndex on IsarCollection<ChannelHealthModel> {
  Future<ChannelHealthModel?> getByStreamUrl(String streamUrl) {
    return getByIndex(r'streamUrl', [streamUrl]);
  }

  ChannelHealthModel? getByStreamUrlSync(String streamUrl) {
    return getByIndexSync(r'streamUrl', [streamUrl]);
  }

  Future<bool> deleteByStreamUrl(String streamUrl) {
    return deleteByIndex(r'streamUrl', [streamUrl]);
  }

  bool deleteByStreamUrlSync(String streamUrl) {
    return deleteByIndexSync(r'streamUrl', [streamUrl]);
  }

  Future<List<ChannelHealthModel?>> getAllByStreamUrl(
      List<String> streamUrlValues) {
    final values = streamUrlValues.map((e) => [e]).toList();
    return getAllByIndex(r'streamUrl', values);
  }

  List<ChannelHealthModel?> getAllByStreamUrlSync(
      List<String> streamUrlValues) {
    final values = streamUrlValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'streamUrl', values);
  }

  Future<int> deleteAllByStreamUrl(List<String> streamUrlValues) {
    final values = streamUrlValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'streamUrl', values);
  }

  int deleteAllByStreamUrlSync(List<String> streamUrlValues) {
    final values = streamUrlValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'streamUrl', values);
  }

  Future<Id> putByStreamUrl(ChannelHealthModel object) {
    return putByIndex(r'streamUrl', object);
  }

  Id putByStreamUrlSync(ChannelHealthModel object, {bool saveLinks = true}) {
    return putByIndexSync(r'streamUrl', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByStreamUrl(List<ChannelHealthModel> objects) {
    return putAllByIndex(r'streamUrl', objects);
  }

  List<Id> putAllByStreamUrlSync(List<ChannelHealthModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'streamUrl', objects, saveLinks: saveLinks);
  }
}

extension ChannelHealthModelQueryWhereSort
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QWhere> {
  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhere>
      anyLastChecked() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        const IndexWhereClause.any(indexName: r'lastChecked'),
      );
    });
  }
}

extension ChannelHealthModelQueryWhere
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QWhereClause> {
  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      streamUrlEqualTo(String streamUrl) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'streamUrl',
        value: [streamUrl],
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      streamUrlNotEqualTo(String streamUrl) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'streamUrl',
              lower: [],
              upper: [streamUrl],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'streamUrl',
              lower: [streamUrl],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'streamUrl',
              lower: [streamUrl],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'streamUrl',
              lower: [],
              upper: [streamUrl],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      channelIdEqualTo(String channelId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'channelId',
        value: [channelId],
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      statusEqualTo(HealthStatus status) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'status',
        value: [status],
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      statusNotEqualTo(HealthStatus status) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [],
              upper: [status],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [status],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [status],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'status',
              lower: [],
              upper: [status],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      lastCheckedEqualTo(DateTime lastChecked) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'lastChecked',
        value: [lastChecked],
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      lastCheckedNotEqualTo(DateTime lastChecked) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastChecked',
              lower: [],
              upper: [lastChecked],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastChecked',
              lower: [lastChecked],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastChecked',
              lower: [lastChecked],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'lastChecked',
              lower: [],
              upper: [lastChecked],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      lastCheckedGreaterThan(
    DateTime lastChecked, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'lastChecked',
        lower: [lastChecked],
        includeLower: include,
        upper: [],
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      lastCheckedLessThan(
    DateTime lastChecked, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'lastChecked',
        lower: [],
        upper: [lastChecked],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterWhereClause>
      lastCheckedBetween(
    DateTime lowerLastChecked,
    DateTime upperLastChecked, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'lastChecked',
        lower: [lowerLastChecked],
        includeLower: includeLower,
        upper: [upperLastChecked],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension ChannelHealthModelQueryFilter
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QFilterCondition> {
  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      channelIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'channelId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      channelIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'channelId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      channelIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'channelId',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      channelIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'channelId',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      errorMessageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'errorMessage',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      errorMessageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'errorMessage',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      errorMessageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'errorMessage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      errorMessageMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'errorMessage',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      errorMessageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'errorMessage',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      errorMessageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'errorMessage',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      isExpiredEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isExpired',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      lastCheckedEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'lastChecked',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      lastCheckedGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'lastChecked',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      lastCheckedLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'lastChecked',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      lastCheckedBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'lastChecked',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      latencyMsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'latencyMs',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      latencyMsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'latencyMs',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      latencyMsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'latencyMs',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      latencyMsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'latencyMs',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusEqualTo(
    HealthStatus value, {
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusGreaterThan(
    HealthStatus value, {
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusLessThan(
    HealthStatus value, {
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusBetween(
    HealthStatus lower,
    HealthStatus upper, {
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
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

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'status',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'status',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'status',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusCodeIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'statusCode',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusCodeIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'statusCode',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusCodeEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'statusCode',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusCodeGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'statusCode',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusCodeLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'statusCode',
        value: value,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      statusCodeBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'statusCode',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'streamUrl',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'streamUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'streamUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterFilterCondition>
      streamUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'streamUrl',
        value: '',
      ));
    });
  }
}

extension ChannelHealthModelQueryObject
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QFilterCondition> {}

extension ChannelHealthModelQueryLinks
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QFilterCondition> {}

extension ChannelHealthModelQuerySortBy
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QSortBy> {
  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByChannelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByChannelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByErrorMessage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByErrorMessageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByIsExpiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByLastChecked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastChecked', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByLastCheckedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastChecked', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByLatencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByLatencyMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByStatusCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusCode', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByStatusCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusCode', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByStreamUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      sortByStreamUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.desc);
    });
  }
}

extension ChannelHealthModelQuerySortThenBy
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QSortThenBy> {
  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByChannelId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByChannelIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'channelId', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByErrorMessage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByErrorMessageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'errorMessage', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByIsExpiredDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isExpired', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByLastChecked() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastChecked', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByLastCheckedDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'lastChecked', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByLatencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByLatencyMsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'latencyMs', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByStatus() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByStatusDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'status', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByStatusCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusCode', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByStatusCodeDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'statusCode', Sort.desc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByStreamUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.asc);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QAfterSortBy>
      thenByStreamUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.desc);
    });
  }
}

extension ChannelHealthModelQueryWhereDistinct
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct> {
  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByChannelId({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'channelId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByErrorMessage({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'errorMessage', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByIsExpired() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isExpired');
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByLastChecked() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'lastChecked');
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByLatencyMs() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'latencyMs');
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByStatus({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'status', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByStatusCode() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'statusCode');
    });
  }

  QueryBuilder<ChannelHealthModel, ChannelHealthModel, QDistinct>
      distinctByStreamUrl({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'streamUrl', caseSensitive: caseSensitive);
    });
  }
}

extension ChannelHealthModelQueryProperty
    on QueryBuilder<ChannelHealthModel, ChannelHealthModel, QQueryProperty> {
  QueryBuilder<ChannelHealthModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<ChannelHealthModel, String, QQueryOperations>
      channelIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'channelId');
    });
  }

  QueryBuilder<ChannelHealthModel, String?, QQueryOperations>
      errorMessageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'errorMessage');
    });
  }

  QueryBuilder<ChannelHealthModel, bool, QQueryOperations> isExpiredProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isExpired');
    });
  }

  QueryBuilder<ChannelHealthModel, DateTime, QQueryOperations>
      lastCheckedProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'lastChecked');
    });
  }

  QueryBuilder<ChannelHealthModel, int, QQueryOperations> latencyMsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'latencyMs');
    });
  }

  QueryBuilder<ChannelHealthModel, HealthStatus, QQueryOperations>
      statusProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'status');
    });
  }

  QueryBuilder<ChannelHealthModel, int?, QQueryOperations>
      statusCodeProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'statusCode');
    });
  }

  QueryBuilder<ChannelHealthModel, String, QQueryOperations>
      streamUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'streamUrl');
    });
  }
}
