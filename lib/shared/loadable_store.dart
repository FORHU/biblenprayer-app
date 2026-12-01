import 'package:flutter/foundation.dart';

/// A store whose data comes from a repository: tracks loading and the last error so screens can
/// show a spinner or a retry button. Subclasses fetch in [fetch]; callers use [load].
abstract class LoadableStore extends ChangeNotifier {
  bool _loading = false;
  bool _loaded = false;
  Object? _error;

  bool get isLoading => _loading;
  bool get isLoaded => _loaded;
  Object? get error => _error;

  @protected
  Future<void> fetch();

  /// Loads once; [force] reloads (the retry button).
  Future<void> load({bool force = false}) async {
    if (_loading || (_loaded && !force)) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await fetch();
      _loaded = true;
    } catch (e) {
      _error = e;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
