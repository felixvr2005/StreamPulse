import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/download_item.dart';
import '../../domain/entities/offline_watch_progress.dart';

/// Fuente de datos local para la persistencia de descargas y progreso offline.
class DownloadsLocalDataSource {
  static const String _kDownloadsFileName = 'streampulse_downloads_v1.json';
  static const String _kOfflineProgressFileName = 'streampulse_offline_progress_v1.json';

  final StreamController<List<DownloadItem>> _downloadsStreamController =
      StreamController<List<DownloadItem>>.broadcast();

  List<DownloadItem>? _cachedDownloads;
  List<OfflineWatchProgress>? _cachedProgress;

  Stream<List<DownloadItem>> watchDownloads() {
    return _downloadsStreamController.stream;
  }

  Future<String> getDownloadsDirectoryPath() async {
    final dir = await getApplicationDocumentsDirectory();
    final downloadDir = Directory('${dir.path}/downloads');
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }
    return downloadDir.path;
  }

  Future<File> _getDownloadsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_kDownloadsFileName');
  }

  Future<File> _getOfflineProgressFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_kOfflineProgressFileName');
  }

  Future<List<DownloadItem>> getDownloads() async {
    if (_cachedDownloads != null) {
      return List<DownloadItem>.unmodifiable(_cachedDownloads!);
    }

    try {
      final file = await _getDownloadsFile();
      if (!await file.exists()) {
        _cachedDownloads = [];
        return [];
      }

      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        _cachedDownloads = [];
        return [];
      }

      final dynamic decoded = jsonDecode(content);
      if (decoded is List) {
        _cachedDownloads = decoded
            .map((item) => DownloadItem.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        _cachedDownloads = [];
      }
    } catch (_) {
      _cachedDownloads = [];
    }

    return List<DownloadItem>.unmodifiable(_cachedDownloads!);
  }

  Future<DownloadItem?> getDownload(String id) async {
    final list = await getDownloads();
    for (final item in list) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> saveDownload(DownloadItem item) async {
    final currentList = (await getDownloads()).toList();
    final index = currentList.indexWhere((it) => it.id == item.id);

    if (index >= 0) {
      currentList[index] = item;
    } else {
      currentList.add(item);
    }

    _cachedDownloads = currentList;
    _downloadsStreamController.add(List<DownloadItem>.unmodifiable(currentList));
    await _persistDownloads(currentList);
  }

  Future<void> deleteDownload(String id) async {
    final currentList = (await getDownloads()).toList();
    currentList.removeWhere((it) => it.id == id);

    _cachedDownloads = currentList;
    _downloadsStreamController.add(List<DownloadItem>.unmodifiable(currentList));
    await _persistDownloads(currentList);
  }

  Future<void> _persistDownloads(List<DownloadItem> items) async {
    try {
      final file = await _getDownloadsFile();
      final jsonList = items.map((item) => item.toJson()).toList();
      final tempFile = File('${file.path}.tmp');
      await tempFile.writeAsString(jsonEncode(jsonList));
      if (await file.exists()) {
        await file.delete();
      }
      await tempFile.rename(file.path);
    } catch (_) {}
  }

  Future<List<OfflineWatchProgress>> getOfflineProgressList() async {
    if (_cachedProgress != null) {
      return List<OfflineWatchProgress>.unmodifiable(_cachedProgress!);
    }

    try {
      final file = await _getOfflineProgressFile();
      if (!await file.exists()) {
        _cachedProgress = [];
        return [];
      }

      final content = await file.readAsString();
      if (content.trim().isEmpty) {
        _cachedProgress = [];
        return [];
      }

      final dynamic decoded = jsonDecode(content);
      if (decoded is List) {
        _cachedProgress = decoded
            .map((item) => OfflineWatchProgress.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        _cachedProgress = [];
      }
    } catch (_) {
      _cachedProgress = [];
    }

    return List<OfflineWatchProgress>.unmodifiable(_cachedProgress!);
  }

  Future<void> saveOfflineProgress(OfflineWatchProgress progress) async {
    final current = (await getOfflineProgressList()).toList();
    final index = current.indexWhere((p) => p.mediaId == progress.mediaId);

    if (index >= 0) {
      current[index] = progress;
    } else {
      current.add(progress);
    }

    _cachedProgress = current;
    await _persistOfflineProgress(current);
  }

  Future<List<OfflineWatchProgress>> getPendingOfflineProgress() async {
    final list = await getOfflineProgressList();
    return list.where((p) => !p.isSyncedToCloud).toList();
  }

  Future<void> markProgressAsSynced(List<String> mediaIds) async {
    final set = mediaIds.toSet();
    final current = (await getOfflineProgressList()).toList();
    bool modified = false;

    for (int i = 0; i < current.length; i++) {
      if (set.contains(current[i].mediaId) && !current[i].isSyncedToCloud) {
        current[i] = current[i].copyWith(isSyncedToCloud: true);
        modified = true;
      }
    }

    if (modified) {
      _cachedProgress = current;
      await _persistOfflineProgress(current);
    }
  }

  Future<void> _persistOfflineProgress(List<OfflineWatchProgress> progressList) async {
    try {
      final file = await _getOfflineProgressFile();
      final jsonList = progressList.map((p) => p.toJson()).toList();
      final tempFile = File('${file.path}.tmp');
      await tempFile.writeAsString(jsonEncode(jsonList));
      if (await file.exists()) {
        await file.delete();
      }
      await tempFile.rename(file.path);
    } catch (_) {}
  }

  void dispose() {
    _downloadsStreamController.close();
  }
}
