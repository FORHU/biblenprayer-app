import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/book.dart';
import 'package:biblenprayer/features/bible/models/progress.dart';
import 'package:biblenprayer/features/bible/stores/bible_store.dart';
import 'package:flutter_test/flutter_test.dart';

class _FlakyBibleRepository extends MockBibleRepository {
  _FlakyBibleRepository() : super(latency: Duration.zero);
  bool _failed = false;

  @override
  Future<List<Book>> fetchBooks(String language) async {
    if (!_failed) {
      _failed = true;
      throw Exception('offline');
    }
    return super.fetchBooks(language);
  }
}

void main() {
  late BibleStore store;

  setUp(() async {
    store = BibleStore(MockBibleRepository(latency: Duration.zero));
    await store.load();
  });

  group('levels', () {
    test('you start at level 3, Faithful Reader, 14 verses from the next level', () {
      expect(store.versesVoiced, 11);
      expect(store.level.number, 3);
      expect(store.level.name, 'Faithful Reader');
      expect(store.versesToNextLevel, 14);
    });

    test('voicing 14 more verses makes you a Voice of the Word', () async {
      for (var i = 0; i < 14; i++) {
        await store.submitTake(12, const Duration(seconds: 5));
      }
      expect(store.level.number, 4);
      expect(store.level.name, 'Voice of the Word');
      expect(store.versesToNextLevel, 25);
    });

    test('Psalmist is the last level', () {
      expect(Level.forVerses(50).name, 'Psalmist');
      expect(Level.versesToNext(50), isNull);
      expect(Level.forVerses(0).name, 'Listener');
    });
  });

  group('takes', () {
    test('the first take on an empty verse gets one like and counts everywhere', () async {
      final first = await store.submitTake(12, const Duration(seconds: 4));
      expect(first, isTrue);
      expect(store.takesFor(12).single.likes, 1);
      expect(store.takesFor(12).single.isMine, isTrue);
      expect(store.wholeBibleVoiced, 8414);
      expect(store.books.firstWhere((b) => b.name == 'Genesis').voicedVerses, 1248);
      expect(store.churchRace.firstWhere((c) => c.isMine).verses, 1205);
    });

    test('a take on a verse that already has takes starts with no likes', () async {
      final first = await store.submitTake(2, const Duration(seconds: 6));
      expect(first, isFalse);
      expect(store.takesFor(2).firstWhere((t) => t.isMine).likes, 0);
    });

    test('a take is at least 3 seconds long', () async {
      await store.submitTake(12, const Duration(milliseconds: 800));
      expect(store.takesFor(12).single.seconds, 3);
    });

    test('Genesis 1:12 is the first verse still waiting for a voice', () async {
      expect(store.firstVerseNeedingVoice, 12);
      await store.submitTake(12, const Duration(seconds: 5));
      expect(store.firstVerseNeedingVoice, 14);
    });

    test('the most-liked take is the one that plays in the Bible', () {
      expect(store.topTake(2)!.likes, 47);
      expect(store.topTake(12), isNull);
    });

    test('liking a take adds one, liking it again takes it back', () async {
      final second = store.takesFor(2)[1];
      await store.toggleLike(2, second.id);
      expect(store.isLiked(second.id), isTrue);
      expect(store.takesFor(2)[1].likes, second.likes + 1);
      await store.toggleLike(2, second.id);
      expect(store.isLiked(second.id), isFalse);
      expect(store.takesFor(2)[1].likes, second.likes);
    });

    test('takes are listed most-liked first', () async {
      await store.submitTake(2, const Duration(seconds: 5)); // yours, no likes yet
      expect(store.takesFor(2).map((t) => t.likes), [47, 34, 21, 0]);
      expect(store.takesFor(2).last.isMine, isTrue);
    });

    test('Genesis 1 is read by 8 people, 9 once you add yours', () async {
      expect(store.chapterVoiceCount, 8);
      await store.submitTake(12, const Duration(seconds: 5));
      expect(store.chapterVoiceCount, 9);
    });
  });

  test('the whole Bible is 27% voiced', () {
    expect((store.wholeBibleProgress * 100).round(), 27);
  });

  test('switching language changes the edition', () {
    store.setLanguage('Tagalog');
    expect(store.language, 'Tagalog');
  });

  test('a failed load shows the error and can be retried', () async {
    final flaky = BibleStore(_FlakyBibleRepository());
    await flaky.load();
    expect(flaky.error, isNotNull);
    expect(flaky.isLoaded, isFalse);
    await flaky.load(force: true);
    expect(flaky.error, isNull);
    expect(flaky.isLoaded, isTrue);
  });
}
