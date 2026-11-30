import 'http_cache_entry.dart';

abstract class IHttpCacheStorage {
  Future<HttpCacheEntry?> get(String url);
  Future<void> save(HttpCacheEntry entry);
  Future<void> delete(String url);
  Future<void> clear();
}
