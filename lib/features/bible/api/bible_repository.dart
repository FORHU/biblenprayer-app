import '../models/book.dart';
import '../models/progress.dart';
import '../models/take.dart';
import '../models/verse.dart';

/// Everything the Bible screens need from the backend. `MockBibleRepository` stands in until the
/// API exists; a real implementation only has to satisfy this interface.
abstract interface class BibleRepository {
  Future<List<String>> fetchLanguages();
  Future<List<Book>> fetchBooks(String language);
  Future<BibleStats> fetchStats(String language);
  Future<VerseOfTheDay> fetchVerseOfTheDay(String language);

  /// Throws [ChapterNotAvailable] when the chapter has no text yet.
  Future<Chapter> fetchChapter(String language, String book, int chapter);

  /// Takes for each verse number of a chapter.
  Future<Map<int, List<Take>>> fetchTakes(String language, String book, int chapter);

  Future<List<ChurchStanding>> fetchChurchRace();

  /// How many verses the signed-in reader has voiced so far.
  Future<int> fetchMyVersesVoiced();

  /// Uploads your take and returns it as stored.
  Future<Take> submitTake(Verse verse, Duration length, {required bool first});

  Future<void> setLiked(String takeId, bool liked);
}

class ChapterNotAvailable implements Exception {
  const ChapterNotAvailable(this.book, this.chapter);

  final String book;
  final int chapter;

  @override
  String toString() => '$book $chapter is not available yet';
}
