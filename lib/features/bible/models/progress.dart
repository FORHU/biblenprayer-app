class BibleStats {
  const BibleStats({required this.totalVerses, required this.voicedVerses, required this.readers});

  final int totalVerses;
  final int voicedVerses;
  final int readers;
}

class ChurchStanding {
  const ChurchStanding({required this.name, required this.verses, this.city, this.isMine = false});

  final String name;
  final String? city;
  final int verses;

  /// Your church, highlighted with "You".
  final bool isMine;

  String get label => city == null ? name : '$name, $city';

  ChurchStanding copyWith({int? verses}) =>
      ChurchStanding(name: name, city: city, verses: verses ?? this.verses, isMine: isMine);
}

/// Reader levels: you move up by voicing verses.
class Level {
  const Level(this.number, this.name, this.threshold);

  final int number;
  final String name;

  /// Verses voiced to reach this level.
  final int threshold;

  static const all = [
    Level(1, 'Listener', 0),
    Level(2, 'Reader', 5),
    Level(3, 'Faithful Reader', 10),
    Level(4, 'Voice of the Word', 25),
    Level(5, 'Psalmist', 50),
  ];

  static Level forVerses(int verses) => all.lastWhere((l) => verses >= l.threshold);

  /// Verses still to voice for the next level, or null at the top.
  static int? versesToNext(int verses) {
    for (final l in all) {
      if (l.threshold > verses) return l.threshold - verses;
    }
    return null;
  }
}
