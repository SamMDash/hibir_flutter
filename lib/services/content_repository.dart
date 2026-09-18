
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import '../models/protocol_model.dart';

class ContentRepository {
  static const _protocolsFilename = 'protocols.json';

  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory();
    return directory.path;
  }

  Future<File> get _localProtocolsFile async {
    final path = await _localPath;
    return File(p.join(path, _protocolsFilename));
  }

  Future<List<ClinicalProtocol>> getProtocols() async {
    try {
      final file = await _localProtocolsFile;
      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> jsonList = json.decode(contents);
        return jsonList
            .map((json) => ClinicalProtocol.fromJson(json))
            .toList();
      } else {
        return await _fetchAndCacheProtocols();
      }
    } catch (e) {
      // If there's an error, fall back to fetching from assets
      return _fetchAndCacheProtocols();
    }
  }

  Future<List<ClinicalProtocol>> _fetchAndCacheProtocols() async {
    final jsonString = await rootBundle.loadString('assets/content/protocols.json');
    final file = await _localProtocolsFile;
    await file.writeAsString(jsonString);

    final List<dynamic> jsonList = json.decode(jsonString);
    return jsonList.map((json) => ClinicalProtocol.fromJson(json)).toList();
  }
}