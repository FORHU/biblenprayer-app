import '../../../shared/people.dart';
import '../../../shared/scene.dart';
import '../models/book.dart';
import '../models/progress.dart';
import '../models/take.dart';

/// Example data from the BibleNPrayer V2 prototype.
/// Bible text: Genesis 1:1–14 and Psalm 23:1, King James Version (public domain).
abstract final class MockBibleData {
  static const languages = ['English', 'Tagalog', 'Korean', 'Español', '日本語'];

  static const genesis1 = [
    'In the beginning God created the heaven and the earth.',
    'And the earth was without form, and void; and darkness was upon the face of the deep. And the Spirit of God moved upon the face of the waters.',
    'And God said, Let there be light: and there was light.',
    'And God saw the light, that it was good: and God divided the light from the darkness.',
    'And God called the light Day, and the darkness he called Night. And the evening and the morning were the first day.',
    'And God said, Let there be a firmament in the midst of the waters, and let it divide the waters from the waters.',
    'And God made the firmament, and divided the waters which were under the firmament from the waters which were above the firmament: and it was so.',
    'And God called the firmament Heaven. And the evening and the morning were the second day.',
    'And God said, Let the waters under the heaven be gathered together unto one place, and let the dry land appear: and it was so.',
    'And God called the dry land Earth; and the gathering together of the waters called he Seas: and God saw that it was good.',
    'And God said, Let the earth bring forth grass, the herb yielding seed, and the fruit tree yielding fruit after his kind, whose seed is in itself, upon the earth: and it was so.',
    'And the earth brought forth grass, and herb yielding seed after his kind, and the tree yielding fruit, whose seed was in itself, after his kind: and God saw that it was good.',
    'And the evening and the morning were the third day.',
    'And God said, Let there be lights in the firmament of the heaven to divide the day from the night; and let them be for signs, and for seasons, and for days, and years.',
  ];

  static const psalm23v1 = 'The Lord is my shepherd; I shall not want.';

  /// Kim, Maria and Anna read the verse of the day.
  static const verseOfTheDayReaders = ['p1', 'p0', 'p4'];

  static const books = [
    Book(name: 'Genesis', totalVerses: 1533, voicedVerses: 1247, artwork: Scene.dawn, artworkSeed: 2),
    Book(name: 'Exodus', totalVerses: 1213, voicedVerses: 688, artwork: Scene.olive, artworkSeed: 3),
    Book(name: 'Psalms', totalVerses: 2461, voicedVerses: 1902, artwork: Scene.meadow, artworkSeed: 4),
    Book(name: 'Proverbs', totalVerses: 915, voicedVerses: 540, artwork: Scene.lake, artworkSeed: 5),
    Book(name: 'Matthew', totalVerses: 1071, voicedVerses: 1071, artwork: Scene.dusk, artworkSeed: 6),
    Book(name: 'John', totalVerses: 879, voicedVerses: 812, artwork: Scene.lake, artworkSeed: 7),
    Book(name: 'Romans', totalVerses: 433, voicedVerses: 205, artwork: Scene.olive, artworkSeed: 8),
    Book(name: 'Revelation', totalVerses: 404, voicedVerses: 96, artwork: Scene.dusk, artworkSeed: 9),
  ];

  static const stats = BibleStats(totalVerses: 31102, voicedVerses: 8413, readers: 6940);

  static const churchRace = [
    ChurchStanding(name: 'Onnuri Church', city: 'Seoul', verses: 2318),
    ChurchStanding(name: 'Davao Victory Church', verses: 1204, isMine: true),
    ChurchStanding(name: 'Baguio Cathedral', verses: 987),
  ];

  /// You start with 11 verses voiced: level 3, Faithful Reader.
  static const myVersesVoiced = 11;

  /// Takes for Genesis 1, seeded exactly like the prototype: verses 12 and 14 have none,
  /// the others have one to three takes from the example people.
  static Map<int, List<Take>> genesis1Takes() {
    return {
      for (var i = 0; i < genesis1.length; i++)
        i + 1: (i == 11 || i == 13)
            ? <Take>[]
            : [
                for (var k = 0; k < 1 + (i * 5) % 3; k++)
                  Take(
                    id: 'v${i}t$k',
                    readerId: mockPeople[(i * 3 + k * 5) % mockPeople.length].id,
                    likes: 40 - k * 13 + (i * 7) % 11,
                    seconds: 6 + (i + k) % 7,
                  ),
              ],
    };
  }
}
