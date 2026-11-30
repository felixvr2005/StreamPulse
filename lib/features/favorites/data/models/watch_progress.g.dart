// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'watch_progress.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetWatchProgressCollection on Isar {
  IsarCollection<WatchProgress> get watchProgress => this.collection();
}

const WatchProgressSchema = CollectionSchema(
  name: r'WatchProgress',
  id: -7341403213961838592,
  properties: {
    r'activeServer': PropertySchema(
      id: 0,
      name: r'activeServer',
      type: IsarType.string,
    ),
    r'audioTrackIndex': PropertySchema(
      id: 1,
      name: r'audioTrackIndex',
      type: IsarType.long,
    ),
    r'durationInSeconds': PropertySchema(
      id: 2,
      name: r'durationInSeconds',
      type: IsarType.long,
    ),
    r'mediaId': PropertySchema(
      id: 3,
      name: r'mediaId',
      type: IsarType.string,
    ),
    r'positionInSeconds': PropertySchema(
      id: 4,
      name: r'positionInSeconds',
      type: IsarType.long,
    ),
    r'profileId': PropertySchema(
      id: 5,
      name: r'profileId',
      type: IsarType.string,
    ),
    r'streamUrl': PropertySchema(
      id: 6,
      name: r'streamUrl',
      type: IsarType.string,
    ),
    r'subtitleTrackIndex': PropertySchema(
      id: 7,
      name: r'subtitleTrackIndex',
      type: IsarType.long,
    ),
    r'title': PropertySchema(
      id: 8,
      name: r'title',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 9,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _watchProgressEstimateSize,
  serialize: _watchProgressSerialize,
  deserialize: _watchProgressDeserialize,
  deserializeProp: _watchProgressDeserializeProp,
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
    r'profileId_updatedAt': IndexSchema(
      id: 6417370301921846272,
      name: r'profileId_updatedAt',
      unique: false,
      replace: false,
      properties: [
        IndexPropertySchema(
          name: r'profileId',
          type: IndexType.hash,
          caseSensitive: true,
        ),
        IndexPropertySchema(
          name: r'updatedAt',
          type: IndexType.value,
          caseSensitive: false,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _watchProgressGetId,
  getLinks: _watchProgressGetLinks,
  attach: _watchProgressAttach,
  version: '3.1.0+1',
);

int _watchProgressEstimateSize(
  WatchProgress object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  {
    final value = object.activeServer;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.mediaId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.profileId;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  bytesCount += 3 + object.streamUrl.length * 3;
  bytesCount += 3 + object.title.length * 3;
  return bytesCount;
}

void _watchProgressSerialize(
  WatchProgress object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeString(offsets[0], object.activeServer);
  writer.writeLong(offsets[1], object.audioTrackIndex);
  writer.writeLong(offsets[2], object.durationInSeconds);
  writer.writeString(offsets[3], object.mediaId);
  writer.writeLong(offsets[4], object.positionInSeconds);
  writer.writeString(offsets[5], object.profileId);
  writer.writeString(offsets[6], object.streamUrl);
  writer.writeLong(offsets[7], object.subtitleTrackIndex);
  writer.writeString(offsets[8], object.title);
  writer.writeDateTime(offsets[9], object.updatedAt);
}

WatchProgress _watchProgressDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = WatchProgress();
  object.activeServer = reader.readStringOrNull(offsets[0]);
  object.audioTrackIndex = reader.readLongOrNull(offsets[1]);
  object.durationInSeconds = reader.readLong(offsets[2]);
  object.id = id;
  object.mediaId = reader.readStringOrNull(offsets[3]);
  object.positionInSeconds = reader.readLong(offsets[4]);
  object.profileId = reader.readStringOrNull(offsets[5]);
  object.streamUrl = reader.readString(offsets[6]);
  object.subtitleTrackIndex = reader.readLongOrNull(offsets[7]);
  object.title = reader.readString(offsets[8]);
  object.updatedAt = reader.readDateTime(offsets[9]);
  return object;
}

P _watchProgressDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readStringOrNull(offset)) as P;
    case 1:
      return (reader.readLongOrNull(offset)) as P;
    case 2:
      return (reader.readLong(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readLong(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readString(offset)) as P;
    case 7:
      return (reader.readLongOrNull(offset)) as P;
    case 8:
      return (reader.readString(offset)) as P;
    case 9:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _watchProgressGetId(WatchProgress object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _watchProgressGetLinks(WatchProgress object) {
  return [];
}

void _watchProgressAttach(
    IsarCollection<dynamic> col, Id id, WatchProgress object) {
  object.id = id;
}

extension WatchProgressByIndex on IsarCollection<WatchProgress> {
  Future<WatchProgress?> getByStreamUrl(String streamUrl) {
    return getByIndex(r'streamUrl', [streamUrl]);
  }

  WatchProgress? getByStreamUrlSync(String streamUrl) {
    return getByIndexSync(r'streamUrl', [streamUrl]);
  }

  Future<bool> deleteByStreamUrl(String streamUrl) {
    return deleteByIndex(r'streamUrl', [streamUrl]);
  }

  bool deleteByStreamUrlSync(String streamUrl) {
    return deleteByIndexSync(r'streamUrl', [streamUrl]);
  }

  Future<List<WatchProgress?>> getAllByStreamUrl(List<String> streamUrlValues) {
    final values = streamUrlValues.map((e) => [e]).toList();
    return getAllByIndex(r'streamUrl', values);
  }

  List<WatchProgress?> getAllByStreamUrlSync(List<String> streamUrlValues) {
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

  Future<Id> putByStreamUrl(WatchProgress object) {
    return putByIndex(r'streamUrl', object);
  }

  Id putByStreamUrlSync(WatchProgress object, {bool saveLinks = true}) {
    return putByIndexSync(r'streamUrl', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByStreamUrl(List<WatchProgress> objects) {
    return putAllByIndex(r'streamUrl', objects);
  }

  List<Id> putAllByStreamUrlSync(List<WatchProgress> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'streamUrl', objects, saveLinks: saveLinks);
  }
}

extension WatchProgressQueryWhereSort
    on QueryBuilder<WatchProgress, WatchProgress, QWhere> {
  QueryBuilder<WatchProgress, WatchProgress, QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension WatchProgressQueryWhere
    on QueryBuilder<WatchProgress, WatchProgress, QWhereClause> {
  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause> idEqualTo(
      Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause> idNotEqualTo(
      Id id) {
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause> idGreaterThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause> idLessThan(
      Id id,
      {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause> idBetween(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      streamUrlEqualTo(String streamUrl) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'streamUrl',
        value: [streamUrl],
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdIsNullAnyUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'profileId_updatedAt',
        value: [null],
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdIsNotNullAnyUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'profileId_updatedAt',
        lower: [null],
        includeLower: false,
        upper: [],
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdEqualToAnyUpdatedAt(String? profileId) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'profileId_updatedAt',
        value: [profileId],
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdNotEqualToAnyUpdatedAt(String? profileId) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [],
              upper: [profileId],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [profileId],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [profileId],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [],
              upper: [profileId],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdUpdatedAtEqualTo(String? profileId, DateTime updatedAt) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'profileId_updatedAt',
        value: [profileId, updatedAt],
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdEqualToUpdatedAtNotEqualTo(
          String? profileId, DateTime updatedAt) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [profileId],
              upper: [profileId, updatedAt],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [profileId, updatedAt],
              includeLower: false,
              upper: [profileId],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [profileId, updatedAt],
              includeLower: false,
              upper: [profileId],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'profileId_updatedAt',
              lower: [profileId],
              upper: [profileId, updatedAt],
              includeUpper: false,
            ));
      }
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdEqualToUpdatedAtGreaterThan(
    String? profileId,
    DateTime updatedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'profileId_updatedAt',
        lower: [profileId, updatedAt],
        includeLower: include,
        upper: [profileId],
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdEqualToUpdatedAtLessThan(
    String? profileId,
    DateTime updatedAt, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'profileId_updatedAt',
        lower: [profileId],
        upper: [profileId, updatedAt],
        includeUpper: include,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterWhereClause>
      profileIdEqualToUpdatedAtBetween(
    String? profileId,
    DateTime lowerUpdatedAt,
    DateTime upperUpdatedAt, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.between(
        indexName: r'profileId_updatedAt',
        lower: [profileId, lowerUpdatedAt],
        includeLower: includeLower,
        upper: [profileId, upperUpdatedAt],
        includeUpper: includeUpper,
      ));
    });
  }
}

extension WatchProgressQueryFilter
    on QueryBuilder<WatchProgress, WatchProgress, QFilterCondition> {
  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'activeServer',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'activeServer',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'activeServer',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'activeServer',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'activeServer',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'activeServer',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'activeServer',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'activeServer',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'activeServer',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'activeServer',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'activeServer',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      activeServerIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'activeServer',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      audioTrackIndexIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'audioTrackIndex',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      audioTrackIndexIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'audioTrackIndex',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      audioTrackIndexEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'audioTrackIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      audioTrackIndexGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'audioTrackIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      audioTrackIndexLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'audioTrackIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      audioTrackIndexBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'audioTrackIndex',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      durationInSecondsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'durationInSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      durationInSecondsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'durationInSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      durationInSecondsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'durationInSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      durationInSecondsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'durationInSeconds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition> idEqualTo(
      Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition> idLessThan(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition> idBetween(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'mediaId',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'mediaId',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mediaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mediaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mediaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mediaId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'mediaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'mediaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'mediaId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'mediaId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mediaId',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      mediaIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'mediaId',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      positionInSecondsEqualTo(int value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'positionInSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      positionInSecondsGreaterThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'positionInSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      positionInSecondsLessThan(
    int value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'positionInSeconds',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      positionInSecondsBetween(
    int lower,
    int upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'positionInSeconds',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'profileId',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'profileId',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'profileId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'profileId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'profileId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'profileId',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'profileId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'profileId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'profileId',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'profileId',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'profileId',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      profileIdIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'profileId',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      streamUrlContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'streamUrl',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      streamUrlMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'streamUrl',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      streamUrlIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'streamUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      streamUrlIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'streamUrl',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      subtitleTrackIndexIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'subtitleTrackIndex',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      subtitleTrackIndexIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'subtitleTrackIndex',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      subtitleTrackIndexEqualTo(int? value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'subtitleTrackIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      subtitleTrackIndexGreaterThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'subtitleTrackIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      subtitleTrackIndexLessThan(
    int? value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'subtitleTrackIndex',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      subtitleTrackIndexBetween(
    int? lower,
    int? upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'subtitleTrackIndex',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleEqualTo(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleGreaterThan(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleLessThan(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleBetween(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleStartsWith(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleEndsWith(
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

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'title',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'title',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      titleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'title',
        value: '',
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      updatedAtGreaterThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      updatedAtLessThan(
    DateTime value, {
    bool include = false,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterFilterCondition>
      updatedAtBetween(
    DateTime lower,
    DateTime upper, {
    bool includeLower = true,
    bool includeUpper = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'updatedAt',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
      ));
    });
  }
}

extension WatchProgressQueryObject
    on QueryBuilder<WatchProgress, WatchProgress, QFilterCondition> {}

extension WatchProgressQueryLinks
    on QueryBuilder<WatchProgress, WatchProgress, QFilterCondition> {}

extension WatchProgressQuerySortBy
    on QueryBuilder<WatchProgress, WatchProgress, QSortBy> {
  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByActiveServer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeServer', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByActiveServerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeServer', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByAudioTrackIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioTrackIndex', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByAudioTrackIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioTrackIndex', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByDurationInSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationInSeconds', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByDurationInSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationInSeconds', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> sortByMediaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaId', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> sortByMediaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaId', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByPositionInSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'positionInSeconds', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByPositionInSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'positionInSeconds', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> sortByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByProfileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> sortByStreamUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByStreamUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortBySubtitleTrackIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitleTrackIndex', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortBySubtitleTrackIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitleTrackIndex', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> sortByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> sortByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension WatchProgressQuerySortThenBy
    on QueryBuilder<WatchProgress, WatchProgress, QSortThenBy> {
  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByActiveServer() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeServer', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByActiveServerDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'activeServer', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByAudioTrackIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioTrackIndex', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByAudioTrackIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'audioTrackIndex', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByDurationInSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationInSeconds', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByDurationInSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'durationInSeconds', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByMediaId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaId', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByMediaIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaId', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByPositionInSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'positionInSeconds', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByPositionInSecondsDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'positionInSeconds', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByProfileId() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByProfileIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'profileId', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByStreamUrl() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByStreamUrlDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'streamUrl', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenBySubtitleTrackIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitleTrackIndex', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenBySubtitleTrackIndexDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'subtitleTrackIndex', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'title', Sort.desc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QAfterSortBy>
      thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension WatchProgressQueryWhereDistinct
    on QueryBuilder<WatchProgress, WatchProgress, QDistinct> {
  QueryBuilder<WatchProgress, WatchProgress, QDistinct> distinctByActiveServer(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'activeServer', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct>
      distinctByAudioTrackIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'audioTrackIndex');
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct>
      distinctByDurationInSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'durationInSeconds');
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct> distinctByMediaId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mediaId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct>
      distinctByPositionInSeconds() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'positionInSeconds');
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct> distinctByProfileId(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'profileId', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct> distinctByStreamUrl(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'streamUrl', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct>
      distinctBySubtitleTrackIndex() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'subtitleTrackIndex');
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct> distinctByTitle(
      {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'title', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<WatchProgress, WatchProgress, QDistinct> distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension WatchProgressQueryProperty
    on QueryBuilder<WatchProgress, WatchProgress, QQueryProperty> {
  QueryBuilder<WatchProgress, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<WatchProgress, String?, QQueryOperations>
      activeServerProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'activeServer');
    });
  }

  QueryBuilder<WatchProgress, int?, QQueryOperations>
      audioTrackIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'audioTrackIndex');
    });
  }

  QueryBuilder<WatchProgress, int, QQueryOperations>
      durationInSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'durationInSeconds');
    });
  }

  QueryBuilder<WatchProgress, String?, QQueryOperations> mediaIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mediaId');
    });
  }

  QueryBuilder<WatchProgress, int, QQueryOperations>
      positionInSecondsProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'positionInSeconds');
    });
  }

  QueryBuilder<WatchProgress, String?, QQueryOperations> profileIdProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'profileId');
    });
  }

  QueryBuilder<WatchProgress, String, QQueryOperations> streamUrlProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'streamUrl');
    });
  }

  QueryBuilder<WatchProgress, int?, QQueryOperations>
      subtitleTrackIndexProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'subtitleTrackIndex');
    });
  }

  QueryBuilder<WatchProgress, String, QQueryOperations> titleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'title');
    });
  }

  QueryBuilder<WatchProgress, DateTime, QQueryOperations> updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
