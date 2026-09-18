
import 'dart:convert';
import 'dart:io';

import '../lib/data/protocol_data.dart';
import '../lib/models/protocol_model.dart';

void main() {
  final protocols = ProtocolData.all;
  final jsonList = protocols.map((protocol) => protocol.toJson()).toList();
  final jsonString = jsonEncode(jsonList);

  final file = File('assets/content/protocols.json');
  file.createSync(recursive: true);
  file.writeAsStringSync(jsonString);

  print('Successfully converted ${protocols.length} protocols to JSON.');
}