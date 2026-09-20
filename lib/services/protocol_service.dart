import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/protocol_model.dart';

class ProtocolService {
  Future<List<ClinicalProtocol>> loadProtocols() async {
    // For now, we'll just load the one file.
    // In the future, this would list all files in the directory.
    final manifestContent = await rootBundle.loadString('AssetManifest.json');
    final Map<String, dynamic> manifestMap = json.decode(manifestContent);

    final protocolPaths = manifestMap.keys
        .where((String key) => key.startsWith('assets/data/protocols/'))
        .toList();

    final List<ClinicalProtocol> protocols = [];
    for (final path in protocolPaths) {
      final jsonString = await rootBundle.loadString(path);
      final jsonMap = json.decode(jsonString);
      protocols.add(ClinicalProtocol.fromJson(jsonMap));
    }

    return protocols;
  }
}