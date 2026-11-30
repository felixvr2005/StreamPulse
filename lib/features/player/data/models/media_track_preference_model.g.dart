// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_track_preference_model.dart';

// **************************************************************************
// IsarCollectionGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: duplicate_ignore, non_constant_identifier_names, constant_identifier_names, invalid_use_of_protected_member, unnecessary_cast, prefer_const_constructors, lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation, unnecessary_parenthesis, unnecessary_raw_strings, unnecessary_null_checks, join_return_with_assignment, prefer_final_locals, avoid_js_rounded_ints, avoid_positional_boolean_parameters, always_specify_types

extension GetMediaTrackPreferenceModelCollection on Isar {
  IsarCollection<MediaTrackPreferenceModel> get mediaTrackPreferenceModels =>
      this.collection();
}

const MediaTrackPreferenceModelSchema = CollectionSchema(
  name: r'MediaTrackPreferenceModel',
  id: 5426246481169638400,
  properties: {
    r'isSubtitleEnabled': PropertySchema(
      id: 0,
      name: r'isSubtitleEnabled',
      type: IsarType.bool,
    ),
    r'mediaKey': PropertySchema(
      id: 1,
      name: r'mediaKey',
      type: IsarType.string,
    ),
    r'selectedAudioLanguage': PropertySchema(
      id: 2,
      name: r'selectedAudioLanguage',
      type: IsarType.string,
    ),
    r'selectedAudioTitle': PropertySchema(
      id: 3,
      name: r'selectedAudioTitle',
      type: IsarType.string,
    ),
    r'selectedSubtitleLanguage': PropertySchema(
      id: 4,
      name: r'selectedSubtitleLanguage',
      type: IsarType.string,
    ),
    r'selectedSubtitleTitle': PropertySchema(
      id: 5,
      name: r'selectedSubtitleTitle',
      type: IsarType.string,
    ),
    r'updatedAt': PropertySchema(
      id: 6,
      name: r'updatedAt',
      type: IsarType.dateTime,
    )
  },
  estimateSize: _mediaTrackPreferenceModelEstimateSize,
  serialize: _mediaTrackPreferenceModelSerialize,
  deserialize: _mediaTrackPreferenceModelDeserialize,
  deserializeProp: _mediaTrackPreferenceModelDeserializeProp,
  idName: r'id',
  indexes: {
    r'mediaKey': IndexSchema(
      id: 1283343194331584000,
      name: r'mediaKey',
      unique: true,
      replace: true,
      properties: [
        IndexPropertySchema(
          name: r'mediaKey',
          type: IndexType.hash,
          caseSensitive: true,
        )
      ],
    )
  },
  links: {},
  embeddedSchemas: {},
  getId: _mediaTrackPreferenceModelGetId,
  getLinks: _mediaTrackPreferenceModelGetLinks,
  attach: _mediaTrackPreferenceModelAttach,
  version: '3.1.0+1',
);

int _mediaTrackPreferenceModelEstimateSize(
  MediaTrackPreferenceModel object,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  var bytesCount = offsets.last;
  bytesCount += 3 + object.mediaKey.length * 3;
  {
    final value = object.selectedAudioLanguage;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.selectedAudioTitle;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.selectedSubtitleLanguage;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  {
    final value = object.selectedSubtitleTitle;
    if (value != null) {
      bytesCount += 3 + value.length * 3;
    }
  }
  return bytesCount;
}

void _mediaTrackPreferenceModelSerialize(
  MediaTrackPreferenceModel object,
  IsarWriter writer,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  writer.writeBool(offsets[0], object.isSubtitleEnabled);
  writer.writeString(offsets[1], object.mediaKey);
  writer.writeString(offsets[2], object.selectedAudioLanguage);
  writer.writeString(offsets[3], object.selectedAudioTitle);
  writer.writeString(offsets[4], object.selectedSubtitleLanguage);
  writer.writeString(offsets[5], object.selectedSubtitleTitle);
  writer.writeDateTime(offsets[6], object.updatedAt);
}

MediaTrackPreferenceModel _mediaTrackPreferenceModelDeserialize(
  Id id,
  IsarReader reader,
  List<int> offsets,
  Map<Type, List<int>> allOffsets,
) {
  final object = MediaTrackPreferenceModel();
  object.id = id;
  object.isSubtitleEnabled = reader.readBool(offsets[0]);
  object.mediaKey = reader.readString(offsets[1]);
  object.selectedAudioLanguage = reader.readStringOrNull(offsets[2]);
  object.selectedAudioTitle = reader.readStringOrNull(offsets[3]);
  object.selectedSubtitleLanguage = reader.readStringOrNull(offsets[4]);
  object.selectedSubtitleTitle = reader.readStringOrNull(offsets[5]);
  object.updatedAt = reader.readDateTime(offsets[6]);
  return object;
}

P _mediaTrackPreferenceModelDeserializeProp<P>(
  IsarReader reader,
  int propertyId,
  int offset,
  Map<Type, List<int>> allOffsets,
) {
  switch (propertyId) {
    case 0:
      return (reader.readBool(offset)) as P;
    case 1:
      return (reader.readString(offset)) as P;
    case 2:
      return (reader.readStringOrNull(offset)) as P;
    case 3:
      return (reader.readStringOrNull(offset)) as P;
    case 4:
      return (reader.readStringOrNull(offset)) as P;
    case 5:
      return (reader.readStringOrNull(offset)) as P;
    case 6:
      return (reader.readDateTime(offset)) as P;
    default:
      throw IsarError('Unknown property with id $propertyId');
  }
}

Id _mediaTrackPreferenceModelGetId(MediaTrackPreferenceModel object) {
  return object.id;
}

List<IsarLinkBase<dynamic>> _mediaTrackPreferenceModelGetLinks(
    MediaTrackPreferenceModel object) {
  return [];
}

void _mediaTrackPreferenceModelAttach(
    IsarCollection<dynamic> col, Id id, MediaTrackPreferenceModel object) {
  object.id = id;
}

extension MediaTrackPreferenceModelByIndex
    on IsarCollection<MediaTrackPreferenceModel> {
  Future<MediaTrackPreferenceModel?> getByMediaKey(String mediaKey) {
    return getByIndex(r'mediaKey', [mediaKey]);
  }

  MediaTrackPreferenceModel? getByMediaKeySync(String mediaKey) {
    return getByIndexSync(r'mediaKey', [mediaKey]);
  }

  Future<bool> deleteByMediaKey(String mediaKey) {
    return deleteByIndex(r'mediaKey', [mediaKey]);
  }

  bool deleteByMediaKeySync(String mediaKey) {
    return deleteByIndexSync(r'mediaKey', [mediaKey]);
  }

  Future<List<MediaTrackPreferenceModel?>> getAllByMediaKey(
      List<String> mediaKeyValues) {
    final values = mediaKeyValues.map((e) => [e]).toList();
    return getAllByIndex(r'mediaKey', values);
  }

  List<MediaTrackPreferenceModel?> getAllByMediaKeySync(
      List<String> mediaKeyValues) {
    final values = mediaKeyValues.map((e) => [e]).toList();
    return getAllByIndexSync(r'mediaKey', values);
  }

  Future<int> deleteAllByMediaKey(List<String> mediaKeyValues) {
    final values = mediaKeyValues.map((e) => [e]).toList();
    return deleteAllByIndex(r'mediaKey', values);
  }

  int deleteAllByMediaKeySync(List<String> mediaKeyValues) {
    final values = mediaKeyValues.map((e) => [e]).toList();
    return deleteAllByIndexSync(r'mediaKey', values);
  }

  Future<Id> putByMediaKey(MediaTrackPreferenceModel object) {
    return putByIndex(r'mediaKey', object);
  }

  Id putByMediaKeySync(MediaTrackPreferenceModel object,
      {bool saveLinks = true}) {
    return putByIndexSync(r'mediaKey', object, saveLinks: saveLinks);
  }

  Future<List<Id>> putAllByMediaKey(List<MediaTrackPreferenceModel> objects) {
    return putAllByIndex(r'mediaKey', objects);
  }

  List<Id> putAllByMediaKeySync(List<MediaTrackPreferenceModel> objects,
      {bool saveLinks = true}) {
    return putAllByIndexSync(r'mediaKey', objects, saveLinks: saveLinks);
  }
}

extension MediaTrackPreferenceModelQueryWhereSort on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QWhere> {
  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterWhere> anyId() {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(const IdWhereClause.any());
    });
  }
}

extension MediaTrackPreferenceModelQueryWhere on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QWhereClause> {
  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterWhereClause> idEqualTo(Id id) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IdWhereClause.between(
        lower: id,
        upper: id,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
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

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterWhereClause> idGreaterThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.greaterThan(lower: id, includeLower: include),
      );
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterWhereClause> idLessThan(Id id, {bool include = false}) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(
        IdWhereClause.lessThan(upper: id, includeUpper: include),
      );
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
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

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterWhereClause> mediaKeyEqualTo(String mediaKey) {
    return QueryBuilder.apply(this, (query) {
      return query.addWhereClause(IndexWhereClause.equalTo(
        indexName: r'mediaKey',
        value: [mediaKey],
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterWhereClause> mediaKeyNotEqualTo(String mediaKey) {
    return QueryBuilder.apply(this, (query) {
      if (query.whereSort == Sort.asc) {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'mediaKey',
              lower: [],
              upper: [mediaKey],
              includeUpper: false,
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'mediaKey',
              lower: [mediaKey],
              includeLower: false,
              upper: [],
            ));
      } else {
        return query
            .addWhereClause(IndexWhereClause.between(
              indexName: r'mediaKey',
              lower: [mediaKey],
              includeLower: false,
              upper: [],
            ))
            .addWhereClause(IndexWhereClause.between(
              indexName: r'mediaKey',
              lower: [],
              upper: [mediaKey],
              includeUpper: false,
            ));
      }
    });
  }
}

extension MediaTrackPreferenceModelQueryFilter on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QFilterCondition> {
  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> idEqualTo(Id value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'id',
        value: value,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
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

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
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

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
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

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> isSubtitleEnabledEqualTo(bool value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'isSubtitleEnabled',
        value: value,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyEqualTo(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mediaKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyGreaterThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'mediaKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyLessThan(
    String value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'mediaKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyBetween(
    String lower,
    String upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'mediaKey',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'mediaKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'mediaKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      mediaKeyContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'mediaKey',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      mediaKeyMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'mediaKey',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'mediaKey',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> mediaKeyIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'mediaKey',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'selectedAudioLanguage',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'selectedAudioLanguage',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedAudioLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'selectedAudioLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'selectedAudioLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'selectedAudioLanguage',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'selectedAudioLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'selectedAudioLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedAudioLanguageContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'selectedAudioLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedAudioLanguageMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'selectedAudioLanguage',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedAudioLanguage',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioLanguageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'selectedAudioLanguage',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'selectedAudioTitle',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'selectedAudioTitle',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedAudioTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'selectedAudioTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'selectedAudioTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'selectedAudioTitle',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'selectedAudioTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'selectedAudioTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedAudioTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'selectedAudioTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedAudioTitleMatches(String pattern, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'selectedAudioTitle',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedAudioTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedAudioTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'selectedAudioTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'selectedSubtitleLanguage',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'selectedSubtitleLanguage',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedSubtitleLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'selectedSubtitleLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'selectedSubtitleLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'selectedSubtitleLanguage',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'selectedSubtitleLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'selectedSubtitleLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedSubtitleLanguageContains(String value,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'selectedSubtitleLanguage',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedSubtitleLanguageMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'selectedSubtitleLanguage',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedSubtitleLanguage',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleLanguageIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'selectedSubtitleLanguage',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleIsNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNull(
        property: r'selectedSubtitleTitle',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleIsNotNull() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(const FilterCondition.isNotNull(
        property: r'selectedSubtitleTitle',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleEqualTo(
    String? value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedSubtitleTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleGreaterThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        include: include,
        property: r'selectedSubtitleTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleLessThan(
    String? value, {
    bool include = false,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.lessThan(
        include: include,
        property: r'selectedSubtitleTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleBetween(
    String? lower,
    String? upper, {
    bool includeLower = true,
    bool includeUpper = true,
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.between(
        property: r'selectedSubtitleTitle',
        lower: lower,
        includeLower: includeLower,
        upper: upper,
        includeUpper: includeUpper,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleStartsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.startsWith(
        property: r'selectedSubtitleTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleEndsWith(
    String value, {
    bool caseSensitive = true,
  }) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.endsWith(
        property: r'selectedSubtitleTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedSubtitleTitleContains(String value, {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.contains(
        property: r'selectedSubtitleTitle',
        value: value,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
          QAfterFilterCondition>
      selectedSubtitleTitleMatches(String pattern,
          {bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.matches(
        property: r'selectedSubtitleTitle',
        wildcard: pattern,
        caseSensitive: caseSensitive,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleIsEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'selectedSubtitleTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> selectedSubtitleTitleIsNotEmpty() {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.greaterThan(
        property: r'selectedSubtitleTitle',
        value: '',
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> updatedAtEqualTo(DateTime value) {
    return QueryBuilder.apply(this, (query) {
      return query.addFilterCondition(FilterCondition.equalTo(
        property: r'updatedAt',
        value: value,
      ));
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> updatedAtGreaterThan(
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

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> updatedAtLessThan(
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

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterFilterCondition> updatedAtBetween(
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

extension MediaTrackPreferenceModelQueryObject on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QFilterCondition> {}

extension MediaTrackPreferenceModelQueryLinks on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QFilterCondition> {}

extension MediaTrackPreferenceModelQuerySortBy on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QSortBy> {
  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortByIsSubtitleEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSubtitleEnabled', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortByIsSubtitleEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSubtitleEnabled', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortByMediaKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaKey', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortByMediaKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaKey', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedAudioLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioLanguage', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedAudioLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioLanguage', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedAudioTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioTitle', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedAudioTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioTitle', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedSubtitleLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleLanguage', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedSubtitleLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleLanguage', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedSubtitleTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleTitle', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortBySelectedSubtitleTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleTitle', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> sortByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension MediaTrackPreferenceModelQuerySortThenBy on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QSortThenBy> {
  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenById() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenByIdDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'id', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenByIsSubtitleEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSubtitleEnabled', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenByIsSubtitleEnabledDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'isSubtitleEnabled', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenByMediaKey() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaKey', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenByMediaKeyDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'mediaKey', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedAudioLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioLanguage', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedAudioLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioLanguage', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedAudioTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioTitle', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedAudioTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedAudioTitle', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedSubtitleLanguage() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleLanguage', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedSubtitleLanguageDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleLanguage', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedSubtitleTitle() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleTitle', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenBySelectedSubtitleTitleDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'selectedSubtitleTitle', Sort.desc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.asc);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel,
      QAfterSortBy> thenByUpdatedAtDesc() {
    return QueryBuilder.apply(this, (query) {
      return query.addSortBy(r'updatedAt', Sort.desc);
    });
  }
}

extension MediaTrackPreferenceModelQueryWhereDistinct on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct> {
  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct>
      distinctByIsSubtitleEnabled() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'isSubtitleEnabled');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct>
      distinctByMediaKey({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'mediaKey', caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct>
      distinctBySelectedAudioLanguage({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'selectedAudioLanguage',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct>
      distinctBySelectedAudioTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'selectedAudioTitle',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct>
      distinctBySelectedSubtitleLanguage({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'selectedSubtitleLanguage',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct>
      distinctBySelectedSubtitleTitle({bool caseSensitive = true}) {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'selectedSubtitleTitle',
          caseSensitive: caseSensitive);
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, MediaTrackPreferenceModel, QDistinct>
      distinctByUpdatedAt() {
    return QueryBuilder.apply(this, (query) {
      return query.addDistinctBy(r'updatedAt');
    });
  }
}

extension MediaTrackPreferenceModelQueryProperty on QueryBuilder<
    MediaTrackPreferenceModel, MediaTrackPreferenceModel, QQueryProperty> {
  QueryBuilder<MediaTrackPreferenceModel, int, QQueryOperations> idProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'id');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, bool, QQueryOperations>
      isSubtitleEnabledProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'isSubtitleEnabled');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, String, QQueryOperations>
      mediaKeyProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'mediaKey');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, String?, QQueryOperations>
      selectedAudioLanguageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'selectedAudioLanguage');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, String?, QQueryOperations>
      selectedAudioTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'selectedAudioTitle');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, String?, QQueryOperations>
      selectedSubtitleLanguageProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'selectedSubtitleLanguage');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, String?, QQueryOperations>
      selectedSubtitleTitleProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'selectedSubtitleTitle');
    });
  }

  QueryBuilder<MediaTrackPreferenceModel, DateTime, QQueryOperations>
      updatedAtProperty() {
    return QueryBuilder.apply(this, (query) {
      return query.addPropertyName(r'updatedAt');
    });
  }
}
