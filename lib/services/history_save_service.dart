import 'dart:convert';
import 'package:flutter/material.dart';
import '../constants/theme.dart';
import '../models/history_entry.dart';
import 'history_database.dart';

class HistorySaveService {
  /// Saves a history entry with error handling and user feedback
  /// Returns true if successful, false otherwise
  static Future<bool> saveHistoryEntry({
    required String module,
    required String calculatorId,
    required String title,
    required String summary,
    String? patientName,
    String? detailsJson,
    BuildContext? context,
    bool showSnackBar = true,
  }) async {
    try {
      if (summary.isEmpty || title.isEmpty) {
        throw ArgumentError('Title and summary cannot be empty');
      }

      final entry = HistoryEntry(
        module: module,
        calculatorId: calculatorId,
        title: title,
        summary: summary,
        patientId: patientName?.isNotEmpty ?? false ? patientName : null,
        detailsJson: detailsJson,
        createdAt: DateTime.now(),
      );

      final id = await HistoryDatabase.instance.insertEntry(entry);

      if (id > 0 && context != null && context.mounted && showSnackBar) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Calculation saved to history'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      return id > 0;
    } catch (e) {
      debugPrint('Error saving history entry: $e');

      if (context != null && context.mounted && showSnackBar) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save history: ${e.toString()}'),
            duration: const Duration(seconds: 3),
            backgroundColor: AppTheme.errorColor.withValues(alpha: 0.9),
          ),
        );
      }

      return false;
    }
  }

  /// Saves multiple history entries in batch
  /// Returns the number of successfully saved entries
  static Future<int> saveBatchHistoryEntries({
    required List<HistoryEntry> entries,
    BuildContext? context,
    bool showSnackBar = true,
  }) async {
    int successCount = 0;

    for (final entry in entries) {
      try {
        final id = await HistoryDatabase.instance.insertEntry(entry);
        if (id > 0) {
          successCount++;
        }
      } catch (e) {
        debugPrint('Error saving batch entry: $e');
      }
    }

    if (context != null && context.mounted && showSnackBar) {
      if (successCount == entries.length) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$successCount calculations saved to history'),
            duration: const Duration(seconds: 2),
          ),
        );
      } else if (successCount > 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$successCount of ${entries.length} calculations saved'),
            duration: const Duration(seconds: 2),
            backgroundColor: AppTheme.warningColor.withValues(alpha: 0.9),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to save calculations'),
            duration: const Duration(seconds: 3),
            backgroundColor: AppTheme.errorColor.withValues(alpha: 0.9),
          ),
        );
      }
    }

    return successCount;
  }

  /// Gets all entries for a specific module with error handling
  static Future<List<HistoryEntry>> getModuleHistory(String module) async {
    try {
      if (module.isEmpty || module == 'all') {
        return await HistoryDatabase.instance.getAllEntries();
      }
      return await HistoryDatabase.instance.getEntriesByModule(module);
    } catch (e) {
      debugPrint('Error retrieving module history: $e');
      return [];
    }
  }

  /// Gets all history entries with error handling
  static Future<List<HistoryEntry>> getAllHistory() async {
    try {
      return await HistoryDatabase.instance.getAllEntries();
    } catch (e) {
      debugPrint('Error retrieving all history: $e');
      return [];
    }
  }

  /// Exports history as JSON string
  static Future<String> exportHistoryAsJson(String module) async {
    try {
      final entries = await getModuleHistory(module);
      final jsonList = entries
          .map(
            (e) => {
              'title': e.title,
              'summary': e.summary,
              'patientName': e.patientId,
              'calculatorId': e.calculatorId,
              'timestamp': e.createdAt.toIso8601String(),
              'details': e.detailsJson,
            },
          )
          .toList();

      return jsonEncode(jsonList);
    } catch (e) {
      debugPrint('Error exporting history: $e');
      return '[]';
    }
  }

  /// Clears history for a module with confirmation
  static Future<bool> clearModuleHistory(
    String module, {
    BuildContext? context,
  }) async {
    try {
      if (module.isEmpty || module == 'all') {
        final db = await HistoryDatabase.instance.database;
        await db.delete('history_entries');
      } else {
        await HistoryDatabase.instance.clearModule(module);
      }

      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('History cleared successfully'),
            duration: Duration(seconds: 2),
          ),
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error clearing history: $e');

      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to clear history: ${e.toString()}'),
            duration: const Duration(seconds: 3),
            backgroundColor: AppTheme.errorColor.withValues(alpha: 0.9),
          ),
        );
      }

      return false;
    }
  }
}
