import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../data/protocol_data.dart';
import '../models/drug_model.dart';
import '../models/protocol_model.dart';
import 'content_sync_service.dart';

class ContentRepository {
  final ContentSyncService _syncService = ContentSyncService();

  Future<void> syncContent() async {
    await _syncService.syncContent();
  }

  Future<String?> get _localPath async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    } catch (_) {
      return null;
    }
  }

  Future<File?> _getLocalFile(String fileName) async {
    final path = await _localPath;
    if (path == null) return null;
    return File('$path/content/$fileName');
  }

  Future<List<ClinicalProtocol>> getProtocols() async {
    final List<ClinicalProtocol> protocols = [];
    try {
      final manifestContent = await rootBundle.loadString('AssetManifest.json');
      final Map<String, dynamic> manifestMap = json.decode(manifestContent);

      final protocolAssetPaths = manifestMap.keys
          .where((String key) => key.startsWith('assets/data/protocols/'))
          .toList();

      for (final assetPath in protocolAssetPaths) {
        final fileName = assetPath.split('/').last;
        try {
          final localFile = await _getLocalFile(fileName);
          String jsonString;
          if (localFile != null && await localFile.exists()) {
            jsonString = await localFile.readAsString();
          } else {
            jsonString = await rootBundle.loadString(assetPath);
          }
          final jsonMap = json.decode(jsonString);
          protocols.add(ClinicalProtocol.fromJson(jsonMap));
        } catch (e) {
          try {
            final jsonString = await rootBundle.loadString(assetPath);
            final jsonMap = json.decode(jsonString);
            protocols.add(ClinicalProtocol.fromJson(jsonMap));
          } catch (_) {}
        }
      }
    } catch (_) {
      // In test environments or when AssetManifest is not generated, fallback gracefully
    }

    final existingIds = protocols.map((p) => p.id).toSet();
    for (final p in ProtocolData.all) {
      if (!existingIds.contains(p.id)) {
        protocols.add(p);
      }
    }

    return protocols;
  }

  Future<List<Drug>> loadAllDrugs() async {
    final List<Drug> drugs = [];
    try {
      final manifestContent = await rootBundle.loadString('AssetManifest.json');
      final Map<String, dynamic> manifestMap = json.decode(manifestContent);

      final drugAssetPaths = manifestMap.keys
          .where((String key) => key.startsWith('assets/data/drugs/'))
          .toList();

      for (final assetPath in drugAssetPaths) {
        final fileName = assetPath.split('/').last;
        try {
          final localFile = await _getLocalFile(fileName);
          String jsonString;
          if (localFile != null && await localFile.exists()) {
            jsonString = await localFile.readAsString();
          } else {
            jsonString = await rootBundle.loadString(assetPath);
          }
          final jsonMap = json.decode(jsonString);
          drugs.add(Drug.fromJson(jsonMap));
        } catch (e) {
          try {
            final jsonString = await rootBundle.loadString(assetPath);
            final jsonMap = json.decode(jsonString);
            drugs.add(Drug.fromJson(jsonMap));
          } catch (_) {}
        }
      }
    } catch (_) {
      // In test environments or when AssetManifest is not generated, fallback gracefully
    }
    return drugs;
  }
}