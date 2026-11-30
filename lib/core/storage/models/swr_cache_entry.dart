import 'package:isar/isar.dart';

part 'swr_cache_entry.g.dart';

@collection
class SwrCacheEntry {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String key;

  late String payloadJson;

  late DateTime cachedAt;

  int? ttlSeconds;

  SwrCacheEntry();

  SwrCacheEntry.create({
    required this.key,
    required this.payloadJson,
    required this.cachedAt,
    this.ttlSeconds,
  });

  bool get isExpired {
    if (ttlSeconds == null) return false;
    final expiresAt = cachedAt.add(Duration(seconds: ttlSeconds!));
    return DateTime.now().isAfter(expiresAt);
  }
}
