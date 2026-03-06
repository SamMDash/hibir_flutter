import 'package:flutter/material.dart';
import '../services/history_save_service.dart';
import '../models/history_entry.dart';

class HistoryProvider extends ChangeNotifier {
  final String module;
  List<HistoryEntry> _entries = [];
  bool _loading = false;

  HistoryProvider({required this.module});

  List<HistoryEntry> get entries => _entries;
  bool get loading => _loading;

  Future<void> loadHistory() async {
    _loading = true;
    notifyListeners();
    _entries = await HistorySaveService.getModuleHistory(module);
    _loading = false;
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await HistorySaveService.clearModuleHistory(module);
    _entries = [];
    notifyListeners();
  }
}
