import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ContentSyncService {
  static const String contentVersionKey = 'content_version';
  static const String lastSyncDateKey = 'last_sync_date';
  // In a real app, this would point to a production URL
  static const String contentManifestUrl = 'https://example.com/content/manifest.json';

  Future<void> syncContent() async {
    try {
      final response = await http.get(Uri.parse(contentManifestUrl));

      if (response.statusCode == 200) {
        final manifest = json.decode(response.body) as Map<String, dynamic>;
        final contentFiles = manifest['files'] as Map<String, dynamic>;

        final prefs = await SharedPreferences.getInstance();

        for (final entry in contentFiles.entries) {
          final fileName = entry.key;
          final remoteVersion = entry.value['version'] as int;

          final localVersion = prefs.getInt('${contentVersionKey}_$fileName') ?? 0;

          if (remoteVersion > localVersion) {
            await _downloadAndSaveContent(fileName, manifest['baseUrl'] as String);
            await prefs.setInt('${contentVersionKey}_$fileName', remoteVersion);
          }
        }

        await prefs.setString(lastSyncDateKey, DateTime.now().toIso8601String());
      } else {
        // Handle server errors (e.g., 500, 404)
        print('Failed to load content manifest: ${response.statusCode}');
      }
    } catch (e) {
      // Handle network errors or other exceptions
      print('Error syncing content: $e');
    }
  }

  Future<void> _downloadAndSaveContent(String fileName, String baseUrl) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl$fileName'));
      if (response.statusCode == 200) {
        final file = await _localFile(fileName);
        await file.create(recursive: true); // Ensure the directory exists
        await file.writeAsString(response.body);
        print('Downloaded and saved: $fileName');
      } else {
        print('Failed to download content file: $fileName, status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error downloading content file: $fileName, error: $e');
    }
  }

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> _localFile(String fileName) async {
    final path = await _localPath;
    return File('$path/content/$fileName');
  }
}