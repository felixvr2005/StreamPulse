import 'package:isar/isar.dart';

import '../../features/favorites/data/models/favorite_channel.dart';
import '../../features/favorites/data/models/watch_progress.dart';
import '../../features/iptv/data/models/cached_channel_model.dart';
import '../../features/iptv/data/models/cached_epg_programme_model.dart';
import '../../features/iptv/data/models/channel_health_model.dart';
import '../../features/player/data/models/media_track_preference_model.dart';
import '../../features/profiles/data/models/user_profile.dart';
import '../../features/vod/data/models/cached_tmdb_metadata_model.dart';
import '../../features/vod/data/models/vod_remote_config_model.dart';
import 'models/swr_cache_entry.dart';

/// Implementación en memoria de Isar para entornos Web (`kIsWeb`).
/// Soporta filtrado real (`FilterOperation` / `WhereClause`), ordenación, paginación y
/// deduplicación de claves únicas para que `SwrCacheManager` y repositorios operen sin mezclas.
class WebIsar implements Isar {
  static WebIsar? _singleton;
  final Map<Type, dynamic> _collections = {};

  factory WebIsar() {
    return _singleton ??= WebIsar._internal();
  }

  WebIsar._internal();

  @override
  String get name => 'iptv_stream_web_db';

  @override
  String? get directory => null;

  @override
  String? get path => null;

  @override
  bool get isOpen => true;

  @override
  Future<T> writeTxn<T>(Future<T> Function() callback, {bool silent = false}) async {
    return await callback();
  }

  @override
  T writeTxnSync<T>(T Function() callback, {bool silent = false}) {
    return callback();
  }

  @override
  Future<T> txn<T>(Future<T> Function() callback) async {
    return await callback();
  }

  @override
  T txnSync<T>(T Function() callback) {
    return callback();
  }

  @override
  IsarCollection<T> collection<T>() {
    return _collections.putIfAbsent(
      T,
      () => WebIsarCollection<T>(this),
    ) as IsarCollection<T>;
  }

  @override
  IsarCollection<dynamic>? getCollectionByNameInternal(String name) => null;

  @override
  Future<bool> close({bool deleteFromDisk = false}) async {
    _collections.clear();
    _singleton = null;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Implementación en memoria de `IsarCollection<T>` para Web con soporte completo de upsert y queries.
class WebIsarCollection<T> implements IsarCollection<T> {
  final WebIsar _isar;
  final List<T> _items = [];
  final Map<int, int> _idToIndex = {};
  final Map<String, int> _uniqueToIndex = {};
  int _nextId = 1;

  WebIsarCollection(this._isar);

  @override
  Isar get isar => _isar;

  Future<List<T>> findAll() async => List<T>.from(_items);

  List<T> findAllSync() => List<T>.from(_items);

  Future<T?> findFirst() async => _items.isEmpty ? null : _items.first;

  T? findFirstSync() => _items.isEmpty ? null : _items.first;

  @override
  Future<int> count() async => _items.length;

  @override
  int countSync() => _items.length;

  @override
  Future<Id> put(T object) async => putSync(object);

  @override
  Id putSync(T object, {bool saveLinks = true}) {
    final uKey = _uniqueKey(object);
    int? existingIdx = uKey != null ? _uniqueToIndex[uKey] : null;
    final currentId = _extractId(object);
    if (existingIdx == null && currentId != null && currentId != Isar.autoIncrement) {
      existingIdx = _idToIndex[currentId];
    }

    final int resolvedId;
    if (existingIdx != null && existingIdx < _items.length) {
      final oldId = _extractId(_items[existingIdx]);
      resolvedId = (currentId != null && currentId != Isar.autoIncrement)
          ? currentId
          : (oldId ?? _nextId++);
      _setId(object, resolvedId);
      _items[existingIdx] = object;
      _idToIndex[resolvedId] = existingIdx;
      if (uKey != null) _uniqueToIndex[uKey] = existingIdx;
    } else {
      resolvedId = (currentId != null && currentId != Isar.autoIncrement)
          ? currentId
          : _nextId++;
      _setId(object, resolvedId);
      final newIdx = _items.length;
      _items.add(object);
      _idToIndex[resolvedId] = newIdx;
      if (uKey != null) _uniqueToIndex[uKey] = newIdx;
    }
    return resolvedId;
  }

  void _setId(dynamic obj, int resolvedId) {
    if (obj is SwrCacheEntry) obj.id = resolvedId;
    if (obj is CachedTmdbMetadataModel) obj.id = resolvedId;
    if (obj is FavoriteChannel) obj.id = resolvedId;
    if (obj is WatchProgress) obj.id = resolvedId;
    if (obj is UserProfile) obj.id = resolvedId;
    if (obj is CachedChannelModel) obj.id = resolvedId;
    if (obj is CachedEpgProgrammeModel) obj.id = resolvedId;
    if (obj is ChannelHealthModel) obj.id = resolvedId;
    if (obj is VodRemoteConfigModel) obj.id = resolvedId;
    if (obj is MediaTrackPreferenceModel) obj.id = resolvedId;
  }

  String? _uniqueKey(dynamic obj) {
    return switch (obj) {
      SwrCacheEntry e => 'swr:${e.key}',
      CachedTmdbMetadataModel e => 'tmdb:${e.compositeKey}',
      FavoriteChannel e => 'fav:${e.channelId}',
      WatchProgress e => 'wp:${e.streamUrl}',
      UserProfile e => 'prof:${e.profileId}',
      ChannelHealthModel e => 'hlth:${e.streamUrl}',
      MediaTrackPreferenceModel e => 'mtp:${e.mediaKey}',
      VodRemoteConfigModel _ => 'vrc:singleton',
      _ => null,
    };
  }

  void _rebuildIndices() {
    _idToIndex.clear();
    _uniqueToIndex.clear();
    for (int i = 0; i < _items.length; i++) {
      final item = _items[i];
      final id = _extractId(item);
      if (id != null && id != Isar.autoIncrement) _idToIndex[id] = i;
      final uKey = _uniqueKey(item);
      if (uKey != null) _uniqueToIndex[uKey] = i;
    }
  }

  Id? _extractId(dynamic obj) {
    return switch (obj) {
      SwrCacheEntry e => e.id,
      CachedTmdbMetadataModel e => e.id,
      FavoriteChannel e => e.id,
      WatchProgress e => e.id,
      UserProfile e => e.id,
      CachedChannelModel e => e.id,
      CachedEpgProgrammeModel e => e.id,
      ChannelHealthModel e => e.id,
      VodRemoteConfigModel e => e.id,
      MediaTrackPreferenceModel e => e.id,
      _ => null,
    };
  }

  @override
  Future<List<Id>> putAll(List<T> objects) async => putAllSync(objects);

  @override
  List<Id> putAllSync(List<T> objects, {bool saveLinks = true}) =>
      objects.map((o) => putSync(o, saveLinks: saveLinks)).toList();

  @override
  Future<bool> delete(Id id) async => deleteSync(id);

  @override
  bool deleteSync(Id id) {
    final before = _items.length;
    _items.removeWhere((item) => _extractId(item) == id);
    if (_items.length < before) {
      _rebuildIndices();
      return true;
    }
    return false;
  }

  @override
  Future<int> deleteAll(List<Id> ids) async => deleteAllSync(ids);

  @override
  int deleteAllSync(List<Id> ids) {
    final idSet = ids.toSet();
    final before = _items.length;
    _items.removeWhere((item) => idSet.contains(_extractId(item)));
    if (_items.length < before) _rebuildIndices();
    return before - _items.length;
  }

  @override
  Future<void> clear() async => clearSync();

  @override
  void clearSync() {
    _items.clear();
    _idToIndex.clear();
    _uniqueToIndex.clear();
  }

  @override
  QueryBuilder<T, T, QWhere> where({bool? distinct, Sort? sort}) {
    return QueryBuilder<T, T, QWhere>(
      QueryBuilderInternal<T>(collection: this),
    );
  }

  @override
  QueryBuilder<T, T, QFilterCondition> filter() {
    return QueryBuilder<T, T, QFilterCondition>(
      QueryBuilderInternal<T>(collection: this),
    );
  }

  @override
  Query<R> buildQuery<R>({
    List<WhereClause> whereClauses = const [],
    bool whereDistinct = false,
    Sort whereSort = Sort.asc,
    FilterOperation? filter,
    List<SortProperty> sortBy = const [],
    List<DistinctProperty> distinctBy = const [],
    int? offset,
    int? limit,
    String? property,
  }) {
    return WebQuery<R>(
      this as dynamic,
      whereClauses: whereClauses,
      filter: filter,
      sortBy: sortBy,
      offset: offset,
      limit: limit,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Consulta filtrada en memoria para Web que evalúa [FilterOperation] y [WhereClause] con fidelidad.
class WebQuery<T> implements Query<T> {
  final WebIsarCollection<dynamic> _col;
  final List<WhereClause> whereClauses;
  final FilterOperation? filter;
  final List<SortProperty> sortBy;
  final int? offset;
  final int? limit;

  WebQuery(
    this._col, {
    this.whereClauses = const [],
    this.filter,
    this.sortBy = const [],
    this.offset,
    this.limit,
  });

  @override
  Isar get isar => _col.isar;

  List<T> _evaluate() {
    Iterable<dynamic> seq = _col._items;

    for (final wc in whereClauses) {
      if (wc is IdWhereClause) {
        seq = seq.where((item) {
          final id = _col._extractId(item);
          if (id == null) return false;
          if (wc.lower != null) {
            if (wc.includeLower ? id < wc.lower! : id <= wc.lower!) return false;
          }
          if (wc.upper != null) {
            if (wc.includeUpper ? id > wc.upper! : id >= wc.upper!) return false;
          }
          return true;
        });
      }
    }

    if (filter != null) {
      seq = seq.where((item) => _matchesOperation(item, filter!));
    }

    final list = seq.toList();
    if (sortBy.isNotEmpty) {
      list.sort((a, b) {
        for (final sp in sortBy) {
          final va = _readProperty(a, sp.property);
          final vb = _readProperty(b, sp.property);
          final cmp = _compareDynamic(va, vb);
          if (cmp != 0) return sp.sort == Sort.asc ? cmp : -cmp;
        }
        return 0;
      });
    }

    Iterable<dynamic> sliced = list;
    if (offset != null && offset! > 0) sliced = sliced.skip(offset!);
    if (limit != null && limit! >= 0) sliced = sliced.take(limit!);
    return sliced.cast<T>().toList();
  }

  bool _matchesOperation(dynamic item, FilterOperation op) {
    if (op is FilterGroup) {
      switch (op.type) {
        case FilterGroupType.and:
          return op.filters.every((f) => _matchesOperation(item, f));
        case FilterGroupType.or:
          return op.filters.any((f) => _matchesOperation(item, f));
        case FilterGroupType.xor:
          return op.filters.where((f) => _matchesOperation(item, f)).length == 1;
        case FilterGroupType.not:
          return op.filters.isEmpty || !_matchesOperation(item, op.filters.first);
      }
    }
    if (op is FilterCondition) {
      return _matchesCondition(item, op);
    }
    return true;
  }

  bool _matchesCondition(dynamic item, FilterCondition cond) {
    final val = _readProperty(item, cond.property);
    final v1 = cond.value1;
    final v2 = cond.value2;

    switch (cond.type) {
      case FilterConditionType.isNull:
        return val == null;
      case FilterConditionType.isNotNull:
        return val != null;
      case FilterConditionType.equalTo:
        if (val is String && v1 is String && !cond.caseSensitive) {
          return val.toLowerCase() == v1.toLowerCase();
        }
        return val == v1;
      case FilterConditionType.contains:
        if (val is String && v1 is String) {
          return cond.caseSensitive
              ? val.contains(v1)
              : val.toLowerCase().contains(v1.toLowerCase());
        }
        return false;
      case FilterConditionType.startsWith:
        if (val is String && v1 is String) {
          return cond.caseSensitive
              ? val.startsWith(v1)
              : val.toLowerCase().startsWith(v1.toLowerCase());
        }
        return false;
      case FilterConditionType.endsWith:
        if (val is String && v1 is String) {
          return cond.caseSensitive
              ? val.endsWith(v1)
              : val.toLowerCase().endsWith(v1.toLowerCase());
        }
        return false;
      case FilterConditionType.greaterThan:
        final cmp = _compareDynamic(val, v1);
        return cond.include1 ? cmp >= 0 : cmp > 0;
      case FilterConditionType.lessThan:
        final cmp = _compareDynamic(val, v1);
        return cond.include1 ? cmp <= 0 : cmp < 0;
      case FilterConditionType.between:
        if (val == null) return false;
        final okLow = v1 == null ||
            (cond.include1 ? _compareDynamic(val, v1) >= 0 : _compareDynamic(val, v1) > 0);
        final okHigh = v2 == null ||
            (cond.include2 ? _compareDynamic(val, v2) <= 0 : _compareDynamic(val, v2) < 0);
        return okLow && okHigh;
      default:
        return true;
    }
  }

  int _compareDynamic(dynamic a, dynamic b) {
    if (a == null && b == null) return 0;
    if (a == null) return -1;
    if (b == null) return 1;
    if (a is Comparable && b is Comparable) {
      try {
        return a.compareTo(b);
      } catch (_) {}
    }
    return a.toString().compareTo(b.toString());
  }

  dynamic _readProperty(dynamic obj, String prop) {
    if (prop == 'id') return _col._extractId(obj);
    return switch (obj) {
      SwrCacheEntry e => switch (prop) {
          'key' => e.key,
          'payloadJson' => e.payloadJson,
          'cachedAt' => e.cachedAt,
          'ttlSeconds' => e.ttlSeconds,
          _ => null,
        },
      CachedTmdbMetadataModel e => switch (prop) {
          'compositeKey' => e.compositeKey,
          'tmdbId' => e.tmdbId,
          'query' => e.query,
          'languageCode' => e.languageCode,
          'title' => e.title,
          'cachedAt' => e.cachedAt,
          _ => null,
        },
      FavoriteChannel e => switch (prop) {
          'channelId' => e.channelId,
          'profileId' => e.profileId,
          'name' => e.name,
          'category' => e.category,
          'streamUrl' => e.streamUrl,
          'addedAt' => e.addedAt,
          _ => null,
        },
      WatchProgress e => switch (prop) {
          'streamUrl' => e.streamUrl,
          'profileId' => e.profileId,
          'mediaId' => e.mediaId,
          'title' => e.title,
          'updatedAt' => e.updatedAt,
          _ => null,
        },
      UserProfile e => switch (prop) {
          'profileId' => e.profileId,
          'name' => e.name,
          'isKidsMode' => e.isKidsMode,
          'createdAt' => e.createdAt,
          _ => null,
        },
      CachedChannelModel e => switch (prop) {
          'channelId' => e.channelId,
          'name' => e.name,
          'category' => e.category,
          'epgId' => e.epgId,
          'sourceUrl' => e.sourceUrl,
          _ => null,
        },
      CachedEpgProgrammeModel e => switch (prop) {
          'channelId' => e.channelId,
          'start' => e.start,
          'stop' => e.stop,
          'sourceUrl' => e.sourceUrl,
          _ => null,
        },
      ChannelHealthModel e => switch (prop) {
          'streamUrl' => e.streamUrl,
          'channelId' => e.channelId,
          'status' => e.status,
          'lastChecked' => e.lastChecked,
          _ => null,
        },
      VodRemoteConfigModel e => switch (prop) {
          'cachedAt' => e.cachedAt,
          _ => null,
        },
      MediaTrackPreferenceModel e => switch (prop) {
          'mediaKey' => e.mediaKey,
          'updatedAt' => e.updatedAt,
          _ => null,
        },
      _ => null,
    };
  }

  @override
  Future<T?> findFirst() async => findFirstSync();

  @override
  T? findFirstSync() {
    final res = _evaluate();
    return res.isEmpty ? null : res.first;
  }

  @override
  Future<List<T>> findAll() async => findAllSync();

  @override
  List<T> findAllSync() => _evaluate();

  @override
  Future<int> count() async => countSync();

  @override
  int countSync() => _evaluate().length;

  @override
  Future<bool> isEmpty() async => _evaluate().isEmpty;

  @override
  bool isEmptySync() => _evaluate().isEmpty;

  @override
  Future<bool> isNotEmpty() async => _evaluate().isNotEmpty;

  @override
  bool isNotEmptySync() => _evaluate().isNotEmpty;

  @override
  Future<bool> deleteFirst() async => deleteFirstSync();

  @override
  bool deleteFirstSync() {
    final first = findFirstSync();
    if (first == null) return false;
    final removed = _col._items.remove(first);
    if (removed) _col._rebuildIndices();
    return removed;
  }

  @override
  Future<int> deleteAll() async => deleteAllSync();

  @override
  int deleteAllSync() {
    final matches = _evaluate();
    if (matches.isEmpty) return 0;
    final matchSet = matches.toSet();
    _col._items.removeWhere(matchSet.contains);
    _col._rebuildIndices();
    return matchSet.length;
  }

  @override
  Stream<List<T>> watch({bool fireImmediately = false}) =>
      Stream.value(_evaluate());

  @override
  Stream<void> watchLazy({bool fireImmediately = false}) =>
      const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
