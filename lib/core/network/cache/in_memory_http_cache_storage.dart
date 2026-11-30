import 'http_cache_entry.dart';
import 'http_cache_storage.dart';

class InMemoryHttpCacheStorage implements IHttpCacheStorage {
  final Map<String, HttpCacheEntry> _cache = {};

  @override
  Future<HttpCacheEntry?> get(String url) async {
    return _cache[url];
  }

  @override
  Future<void> save(HttpCacheEntry entry) async {
    _cache[entry.url] = entry;
  }

  @override
  Future<void> delete(String url) async {
    _cache.remove(url);
  }

  @override
  Future<void> clear() async {
    _cache.clear();
  }
}
