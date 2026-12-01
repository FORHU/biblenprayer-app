import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/people.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockBibleRepository', () {
    final bible = MockBibleRepository(latency: Duration.zero);

    test('Genesis 1 has the 14 verses from the prototype', () async {
      final chapter = await bible.fetchChapter('English', 'Genesis', 1);
      expect(chapter.verses, hasLength(14));
      expect(chapter.verses.first.text, 'In the beginning God created the heaven and the earth.');
      expect(chapter.verses.last.reference, 'Genesis 1:14');
    });

    test('takes are seeded exactly like the prototype', () async {
      final takes = await bible.fetchTakes('English', 'Genesis', 1);
      expect(takes[12], isEmpty);
      expect(takes[14], isEmpty);
      expect(takes[1], hasLength(1));
      expect(takes[1]!.single.readerId, mockPeople[0].id);
      expect(takes[2], hasLength(3));
      expect(takes[2]!.map((t) => t.likes), [47, 34, 21]);
    });

    test('only Genesis 1 is in the mock data', () {
      expect(bible.fetchChapter('English', 'Exodus', 1), throwsA(isA<ChapterNotAvailable>()));
    });

    test('has 8 books, 5 languages and the whole-Bible totals', () async {
      expect(await bible.fetchBooks('English'), hasLength(8));
      expect(await bible.fetchLanguages(), ['English', 'Tagalog', 'Korean', 'Español', '日本語']);
      final stats = await bible.fetchStats('English');
      expect(stats.voicedVerses, 8413);
      expect(stats.totalVerses, 31102);
      expect(stats.readers, 6940);
    });

    test('verse of the day is Psalm 23:1 read by Kim, Maria and Anna', () async {
      final votd = await bible.fetchVerseOfTheDay('English');
      expect(votd.verse.reference, 'Psalm 23:1');
      expect(votd.readerIds.map((id) => personById(id).firstName), ['Kim', 'Maria', 'Anna']);
    });
  });

  group('MockPrayerRepository', () {
    final prayers = MockPrayerRepository(latency: Duration.zero);

    test('has 5 open requests, the first with 18 hours left', () async {
      final requests = await prayers.fetchOpenRequests();
      expect(requests, hasLength(5));
      expect(requests.first.title, 'Healing for my 6-year-old daughter');
      expect(requests.first.hoursLeft, 18);
      expect(requests.first.prayedCount, 23);
    });

    test('your request has 8 voices, 3 of them new', () async {
      final mine = await prayers.fetchMyRequest();
      expect(mine.voices, hasLength(8));
      expect(mine.voices.where((v) => v.isNew), hasLength(3));
      expect(mine.prayedCount, 23);
    });
  });

  group('MockPointsRepository', () {
    test('starts with 1,240 points, Matthew saved and 3 activity rows', () async {
      final wallet = await MockPointsRepository(latency: Duration.zero).fetchWallet();
      expect(wallet.balance, 1240);
      expect(wallet.downloadedBooks, {'Matthew'});
      expect(wallet.activity, hasLength(3));
      expect(wallet.packs.map((p) => p.points), [500, 1000, 2500]);
    });
  });
}
