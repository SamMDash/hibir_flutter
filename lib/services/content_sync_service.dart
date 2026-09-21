import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Summary returned by [ContentSyncService.checkForUpdates].
class ContentUpdateSummary {
  final String installedVersion;
  final String latestVersion;
  final bool updateAvailable;
  final List<String> newItems;
  final List<String> changedItems;
  final List<String> deferredItems;

  const ContentUpdateSummary({
    required this.installedVersion,
    required this.latestVersion,
    required this.updateAvailable,
    this.newItems = const [],
    this.changedItems = const [],
    this.deferredItems = const [],
  });
}

/// A locally stored content discrepancy report.
class DiscrepancyReport {
  final String itemId;
  final String concern;
  final String contentVersion;
  final String appVersion;
  final DateTime reportedAt;

  const DiscrepancyReport({
    required this.itemId,
    required this.concern,
    required this.contentVersion,
    required this.appVersion,
    required this.reportedAt,
  });

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'concern': concern,
        'contentVersion': contentVersion,
        'appVersion': appVersion,
        'reportedAt': reportedAt.toIso8601String(),
      };

  factory DiscrepancyReport.fromJson(Map<String, dynamic> json) =>
      DiscrepancyReport(
        itemId: json['itemId'] as String,
        concern: json['concern'] as String,
        contentVersion: json['contentVersion'] as String,
        appVersion: json['appVersion'] as String,
        reportedAt: DateTime.parse(json['reportedAt'] as String),
      );
}

class ContentSyncService {
  static const String _contentVersionKey = 'content_version';
  static const String _lastSyncDateKey = 'last_sync_date';
  static const String _deferredItemsKey = 'deferred_update_items';
  static const String _discrepancyKey = 'discrepancy_reports';

  /// Installed bundle version (matches ContentCatalog.bundleVersion).
  static const String installedVersion = '2026.09.0';

  /// Placeholder manifest URL — replace with a real signed manifest when a
  /// content delivery pipeline exists. Do NOT download executable code here.
  static const String contentManifestUrl =
      'https://example.com/content/manifest.json';

  // ---------------------------------------------------------------------------
  // Sync / update checking
  // ---------------------------------------------------------------------------

  /// Checks the remote manifest and compares it to the locally installed
  /// version. Returns a [ContentUpdateSummary] describing what would change.
  /// Does NOT apply any changes — call [syncContent] after user confirmation.
  Future<ContentUpdateSummary> checkForUpdates() async {
    final prefs = await SharedPreferences.getInstance();
    final deferredItems =
        prefs.getStringList(_deferredItemsKey) ?? <String>[];

    try {
      final response =
          await http.get(Uri.parse(contentManifestUrl)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode != 200) {
        return ContentUpdateSummary(
          installedVersion: installedVersion,
          latestVersion: installedVersion,
          updateAvailable: false,
        );
      }

      final manifest =
          json.decode(response.body) as Map<String, dynamic>;
      final latestVersion =
          manifest['bundleVersion'] as String? ?? installedVersion;
      final files =
          (manifest['files'] as Map<String, dynamic>?) ?? {};

      final newItems = <String>[];
      final changedItems = <String>[];

      for (final entry in files.entries) {
        final fileName = entry.key;
        final remoteVersion = (entry.value['version'] as num?)?.toInt() ?? 0;
        final localVersion =
            prefs.getInt('${_contentVersionKey}_$fileName') ?? 0;

        if (localVersion == 0) {
          newItems.add(fileName);
        } else if (remoteVersion > localVersion) {
          changedItems.add(fileName);
        }
      }

      return ContentUpdateSummary(
        installedVersion: installedVersion,
        latestVersion: latestVersion,
        updateAvailable:
            latestVersion != installedVersion ||
            newItems.isNotEmpty ||
            changedItems.isNotEmpty,
        newItems: newItems,
        changedItems: changedItems,
        deferredItems: deferredItems,
      );
    } catch (_) {
      // Network not available or manifest unreachable — return no-update state.
      return ContentUpdateSummary(
        installedVersion: installedVersion,
        latestVersion: installedVersion,
        updateAvailable: false,
        deferredItems: deferredItems,
      );
    }
  }

  /// Downloads and installs changed/new content files from the remote manifest.
  Future<void> syncContent() async {
    try {
      final response =
          await http.get(Uri.parse(contentManifestUrl)).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final manifest =
            json.decode(response.body) as Map<String, dynamic>;
        final contentFiles =
            (manifest['files'] as Map<String, dynamic>?) ?? {};
        final baseUrl = manifest['baseUrl'] as String? ?? '';

        final prefs = await SharedPreferences.getInstance();
        final deferredItems =
            prefs.getStringList(_deferredItemsKey) ?? <String>[];

        for (final entry in contentFiles.entries) {
          final fileName = entry.key;
          if (deferredItems.contains(fileName)) continue;

          final remoteVersion =
              (entry.value['version'] as num?)?.toInt() ?? 0;
          final localVersion =
              prefs.getInt('${_contentVersionKey}_$fileName') ?? 0;

          if (remoteVersion > localVersion) {
            await _downloadAndSaveContent(fileName, baseUrl);
            await prefs.setInt(
                '${_contentVersionKey}_$fileName', remoteVersion);
          }
        }

        await prefs.setString(
            _lastSyncDateKey, DateTime.now().toIso8601String());
      }
    } catch (_) {
      // Silently fail — app works fully offline with bundled data.
    }
  }

  // ---------------------------------------------------------------------------
  // Deferral and rollback
  // ---------------------------------------------------------------------------

  /// Marks a content file as deferred so future [syncContent] calls skip it.
  Future<void> deferUpdate(String itemId) async {
    final prefs = await SharedPreferences.getInstance();
    final deferred = prefs.getStringList(_deferredItemsKey) ?? <String>[];
    if (!deferred.contains(itemId)) {
      deferred.add(itemId);
      await prefs.setStringList(_deferredItemsKey, deferred);
    }
  }

  /// Clears a deferred item so it will be downloaded on the next sync.
  Future<void> undeferUpdate(String itemId) async {
    final prefs = await SharedPreferences.getInstance();
    final deferred = prefs.getStringList(_deferredItemsKey) ?? <String>[];
    deferred.remove(itemId);
    await prefs.setStringList(_deferredItemsKey, deferred);
  }

  /// Rolls back all downloaded content and reverts to the bundled Dart data.
  /// Clears version keys, deferred list, and deletes downloaded files.
  Future<void> rollback() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();

    // Remove all per-file version keys.
    for (final key in keys) {
      if (key.startsWith(_contentVersionKey)) {
        await prefs.remove(key);
      }
    }
    await prefs.remove(_lastSyncDateKey);
    await prefs.remove(_deferredItemsKey);

    // Delete downloaded content files.
    try {
      final directory = await getApplicationDocumentsDirectory();
      final contentDir = Directory('${directory.path}/content');
      if (await contentDir.exists()) {
        await contentDir.delete(recursive: true);
      }
    } catch (_) {
      // Best effort — ignore file-system errors.
    }
  }

  // ---------------------------------------------------------------------------
  // Discrepancy reports (fully offline, stored locally)
  // ---------------------------------------------------------------------------

  /// Saves a discrepancy report to local storage.
  Future<void> saveDiscrepancyReport({
    required String itemId,
    required String concern,
    required String contentVersion,
    String appVersion = '1.0.0',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList(_discrepancyKey) ?? <String>[];
    final report = DiscrepancyReport(
      itemId: itemId,
      concern: concern,
      contentVersion: contentVersion,
      appVersion: appVersion,
      reportedAt: DateTime.now(),
    );
    existing.add(json.encode(report.toJson()));
    await prefs.setStringList(_discrepancyKey, existing);
  }

  /// Returns all locally stored discrepancy reports, newest first.
  Future<List<DiscrepancyReport>> getDiscrepancyReports() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_discrepancyKey) ?? <String>[];
    return stored
        .map((s) =>
            DiscrepancyReport.fromJson(json.decode(s) as Map<String, dynamic>))
        .toList()
        .reversed
        .toList();
  }

  /// Deletes all locally stored discrepancy reports.
  Future<void> clearDiscrepancyReports() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_discrepancyKey);
  }

  // ---------------------------------------------------------------------------
  // Private helpers
  // ---------------------------------------------------------------------------

  Future<void> _downloadAndSaveContent(
      String fileName, String baseUrl) async {
    try {
      final response =
          await http.get(Uri.parse('$baseUrl$fileName'));
      if (response.statusCode == 200) {
        final file = await _localFile(fileName);
        await file.create(recursive: true);
        await file.writeAsString(response.body);
      }
    } catch (_) {
      // Best effort download.
    }
  }

  Future<File> _localFile(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/content/$fileName');
  }
}