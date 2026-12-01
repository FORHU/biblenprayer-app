import '../../../shared/scene.dart';
import '../models/book.dart';
import '../models/progress.dart';
import '../models/take.dart';
import '../models/verse.dart';
import 'bible_repository.dart';
import 'mock_bible_data.dart';

export 'bible_repository.dart';

/// Serves the prototype's example data with a short delay, like a network would.
/// Every language returns the same English text for now, as in the prototype.
class MockBibleRepository implements BibleRepository {
  MockBibleRepository({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;
  int _nextTakeId = 0;

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return value();
  }

  @override
  Future<List<String>> fetchLanguages() => _respond(() => MockBibleData.languages);

  @override
  Future<List<Book>> fetchBooks(String language) => _respond(() => MockBibleData.books);

  @override
  Future<BibleStats> fetchStats(String language) => _respond(() => MockBibleData.stats);

  @override
  Future<VerseOfTheDay> fetchVerseOfTheDay(String language) => _respond(
        () => const VerseOfTheDay(
          verse: Verse(book: 'Psalm', chapter: 23, number: 1, text: MockBibleData.psalm23v1),
          readerIds: MockBibleData.verseOfTheDayReaders,
        ),
      );

  @override
  Future<Chapter> fetchChapter(String language, String book, int chapter) => _respond(() {
        if (book != 'Genesis' || chapter != 1) throw ChapterNotAvailable(book, chapter);
        return Chapter(
          book: 'Genesis',
          number: 1,
          title: 'In the beginning',
          artwork: Scene.dawn,
          verses: [
            for (var i = 0; i < MockBibleData.genesis1.length; i++)
              Verse(book: 'Genesis', chapter: 1, number: i + 1, text: MockBibleData.genesis1[i]),
          ],
        );
      });

  @override
  Future<Map<int, List<Take>>> fetchTakes(String language, String book, int chapter) => _respond(() {
        if (book != 'Genesis' || chapter != 1) throw ChapterNotAvailable(book, chapter);
        return MockBibleData.genesis1Takes();
      });

  @override
  Future<List<ChurchStanding>> fetchChurchRace() => _respond(() => MockBibleData.churchRace);

  @override
  Future<int> fetchMyVersesVoiced() => _respond(() => MockBibleData.myVersesVoiced);

  @override
  Future<Take> submitTake(Verse verse, Duration length, {required bool first}) => _respond(
        () => Take(
          id: 'me${_nextTakeId++}',
          readerId: null,
          likes: first ? 1 : 0,
          seconds: length.inMilliseconds < 3000 ? 3 : (length.inMilliseconds / 1000).round(),
        ),
      );

  @override
  Future<void> setLiked(String takeId, bool liked) => _respond(() {});
}
