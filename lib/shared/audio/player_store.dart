import 'package:flutter/foundation.dart';

import 'playback.dart';

class NowPlaying {
  const NowPlaying({required this.item, required this.index, required this.count});

  final PlaybackItem item;
  final int index;
  final int count;
}

/// What is playing right now, for the now-playing bar and the highlighted row.
class PlayerStore extends ChangeNotifier {
  PlayerStore(this._engine);

  final PlaybackEngine _engine;
  NowPlaying? _current;

  /// Bumped on every new queue or stop, so a replaced queue stops advancing.
  int _token = 0;

  NowPlaying? get current => _current;

  bool isPlaying(String key) => _current?.item.key == key;

  Future<void> play(PlaybackItem item) => playQueue([item]);

  /// Plays [items] in order, replacing anything already playing.
  Future<void> playQueue(List<PlaybackItem> items) async {
    final token = ++_token;
    _engine.stop();
    for (var i = 0; i < items.length; i++) {
      if (token != _token) return;
      _current = NowPlaying(item: items[i], index: i, count: items.length);
      notifyListeners();
      await _engine.play(items[i]);
    }
    if (token == _token) {
      _current = null;
      notifyListeners();
    }
  }

  void stop() {
    _token++;
    _engine.stop();
    if (_current != null) {
      _current = null;
      notifyListeners();
    }
  }
}
