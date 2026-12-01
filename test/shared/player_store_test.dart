import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/player_store.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

List<PlaybackItem> _items(String prefix, int n) => [
  for (var i = 0; i < n; i++)
    PlaybackItem(key: '$prefix$i', label: 'Item $i', subtitle: 'Read by someone', text: 'Text $i'),
];

PlayerStore _player() =>
    PlayerStore(SimulatedPlaybackEngine(perCharacter: Duration.zero, minimum: const Duration(seconds: 1)));

void main() {
  test('plays a queue one item at a time, then clears', () {
    fakeAsync((async) {
      final player = _player();
      player.playQueue(_items('a', 3));
      async.flushMicrotasks();
      expect(player.current!.index, 0);
      expect(player.current!.count, 3);
      async.elapse(const Duration(seconds: 1));
      expect(player.current!.index, 1);
      async.elapse(const Duration(seconds: 1));
      expect(player.current!.index, 2);
      async.elapse(const Duration(seconds: 1));
      expect(player.current, isNull);
    });
  });

  test('stop clears what is playing and ends the queue', () {
    fakeAsync((async) {
      final player = _player();
      player.playQueue(_items('a', 3));
      async.flushMicrotasks();
      player.stop();
      async.flushMicrotasks();
      expect(player.current, isNull);
      async.elapse(const Duration(seconds: 5));
      expect(player.current, isNull);
    });
  });

  test('a new queue replaces the one playing', () {
    fakeAsync((async) {
      final player = _player();
      player.playQueue(_items('a', 3));
      async.elapse(const Duration(milliseconds: 500));
      player.playQueue(_items('b', 1));
      async.flushMicrotasks();
      expect(player.current!.item.key, 'b0');
      expect(player.current!.count, 1);
      async.elapse(const Duration(seconds: 1));
      expect(player.current, isNull);
      async.elapse(const Duration(seconds: 5));
      expect(player.current, isNull);
    });
  });

  test('isPlaying is true only for the current key', () {
    fakeAsync((async) {
      final player = _player();
      player.play(_items('a', 1).single);
      async.flushMicrotasks();
      expect(player.isPlaying('a0'), isTrue);
      expect(player.isPlaying('a1'), isFalse);
      player.stop();
    });
  });

  test('longer text plays for longer', () {
    final engine = SimulatedPlaybackEngine();
    const short = PlaybackItem(key: 's', label: '', subtitle: '', text: 'Amen.');
    const long = PlaybackItem(
      key: 'l',
      label: '',
      subtitle: '',
      text: 'And God said, Let there be light: and there was light.',
    );
    expect(engine.durationOf(long), greaterThan(engine.durationOf(short)));
  });
}
