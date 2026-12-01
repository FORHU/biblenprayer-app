import '../../../shared/scene.dart';

class Book {
  const Book({
    required this.name,
    required this.totalVerses,
    required this.voicedVerses,
    required this.artwork,
    required this.artworkSeed,
  });

  final String name;
  final int totalVerses;

  /// Verses that already have at least one recorded take.
  final int voicedVerses;

  /// Stand-in cover until the API supplies images.
  final Scene artwork;
  final int artworkSeed;

  int get percentVoiced => (voicedVerses / totalVerses * 100).round();
  bool get isComplete => percentVoiced >= 100;

  /// Listening time for the whole book, at about six seconds a verse.
  int get listenMinutes => (totalVerses * 6 / 60).round();

  Book copyWith({int? voicedVerses}) => Book(
        name: name,
        totalVerses: totalVerses,
        voicedVerses: voicedVerses ?? this.voicedVerses,
        artwork: artwork,
        artworkSeed: artworkSeed,
      );
}
