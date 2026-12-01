import '../../../shared/loadable_store.dart';
import '../api/bible_repository.dart';
import '../models/book.dart';
import '../models/progress.dart';
import '../models/take.dart';
import '../models/verse.dart';

/// Bible state: books, Genesis 1 and its takes, your progress and the church race.
///
/// Your takes count everywhere at once: your level, Genesis progress, the whole-Bible total and
/// your church's score in the race.
class BibleStore extends LoadableStore {
  BibleStore(this._repository);

  final BibleRepository _repository;

  String _language = 'English';
  List<String> _languages = const [];
  List<Book> _books = const [];
  BibleStats _stats = const BibleStats(totalVerses: 1, voicedVerses: 0, readers: 0);
  VerseOfTheDay? _verseOfTheDay;
  Chapter? _chapter;
  Map<int, List<Take>> _takes = const {};
  List<ChurchStanding> _race = const [];
  int _versesVoicedBefore = 0;
  int _myTakes = 0;
  final Set<String> _liked = {};

  @override
  Future<void> fetch() async {
    // In parallel, and awaited together so a failure in any of them reaches load().
    final (languages, books, stats, votd, chapter, takes, race, voiced) = await (
      _repository.fetchLanguages(),
      _repository.fetchBooks(_language),
      _repository.fetchStats(_language),
      _repository.fetchVerseOfTheDay(_language),
      _repository.fetchChapter(_language, 'Genesis', 1),
      _repository.fetchTakes(_language, 'Genesis', 1),
      _repository.fetchChurchRace(),
      _repository.fetchMyVersesVoiced(),
    ).wait;
    _languages = languages;
    _books = books;
    _stats = stats;
    _verseOfTheDay = votd;
    _chapter = chapter;
    _takes = {
      for (final e in takes.entries) e.key: [...e.value],
    };
    _race = race;
    _versesVoicedBefore = voiced;
  }

  // Language

  String get language => _language;
  List<String> get languages => _languages;

  void setLanguage(String language) {
    if (language == _language) return;
    _language = language;
    notifyListeners();
  }

  // Your progress

  int get myTakes => _myTakes;
  int get versesVoiced => _versesVoicedBefore + _myTakes;
  Level get level => Level.forVerses(versesVoiced);
  int? get versesToNextLevel => Level.versesToNext(versesVoiced);

  // Whole Bible

  int get totalVerses => _stats.totalVerses;
  int get wholeBibleVoiced => _stats.voicedVerses + _myTakes;
  double get wholeBibleProgress => wholeBibleVoiced / totalVerses;
  int get readers => _stats.readers;

  /// Books, with your Genesis takes added to Genesis.
  List<Book> get books => [
    for (final b in _books) b.name == 'Genesis' ? b.copyWith(voicedVerses: b.voicedVerses + _myTakes) : b,
  ];

  List<ChurchStanding> get churchRace => [
    for (final c in _race) c.isMine ? c.copyWith(verses: c.verses + _myTakes) : c,
  ];

  VerseOfTheDay get verseOfTheDay => _verseOfTheDay!;

  // Genesis 1

  Chapter get chapter => _chapter!;

  /// Takes for a verse, most-liked first.
  List<Take> takesFor(int verse) {
    final list = [...?_takes[verse]];
    // Most likes first; ties keep the order they were recorded in.
    final order = {for (var i = 0; i < list.length; i++) list[i].id: i};
    list.sort((a, b) {
      final byLikes = b.likes.compareTo(a.likes);
      return byLikes != 0 ? byLikes : order[a.id]!.compareTo(order[b.id]!);
    });
    return list;
  }

  /// The take that plays in the audio Bible, or null if nobody has read the verse.
  Take? topTake(int verse) {
    final list = takesFor(verse);
    return list.isEmpty ? null : list.first;
  }

  /// The first verse with no voice yet (Home's "Read a verse"), or 1 if every verse has one.
  int get firstVerseNeedingVoice {
    for (final v in chapter.verses) {
      if ((_takes[v.number] ?? const []).isEmpty) return v.number;
    }
    return 1;
  }

  /// How many different people read this chapter, you included.
  int get chapterVoiceCount => {
    for (final takes in _takes.values)
      for (final t in takes) t.readerId ?? 'me',
  }.length;

  bool isLiked(String takeId) => _liked.contains(takeId);

  /// Adds your take. Returns true if it is the verse's first, which makes it the one in the Bible.
  Future<bool> submitTake(int verse, Duration length) async {
    final first = (_takes[verse] ?? const []).isEmpty;
    final take = await _repository.submitTake(chapter.verse(verse), length, first: first);
    _takes = {
      ..._takes,
      verse: [...?_takes[verse], take],
    };
    _myTakes++;
    notifyListeners();
    return first;
  }

  Future<void> toggleLike(int verse, String takeId) async {
    final liked = !_liked.contains(takeId);
    liked ? _liked.add(takeId) : _liked.remove(takeId);
    _takes = {
      ..._takes,
      verse: [
        for (final t in _takes[verse] ?? const <Take>[])
          t.id == takeId ? t.copyWith(likes: t.likes + (liked ? 1 : -1)) : t,
      ],
    };
    notifyListeners();
    await _repository.setLiked(takeId, liked);
  }
}
