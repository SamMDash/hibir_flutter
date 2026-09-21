import 'package:flutter/foundation.dart';
import '../services/content_repository.dart';

class ContentProvider with ChangeNotifier {
  late final ContentRepository contentRepository;
  bool _isSyncing = false;

  bool get isSyncing => _isSyncing;

  ContentProvider() {
    contentRepository = ContentRepository();
    syncContent();
  }

  Future<void> syncContent() async {
    if (_isSyncing) return;
    _isSyncing = true;
    notifyListeners();
    try {
      await contentRepository.syncContent();
    } catch (e) {
      if (kDebugMode) print('Error syncing content: $e');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }
}