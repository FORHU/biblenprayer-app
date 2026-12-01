import '../features/auth/stores/session_store.dart';
import '../features/bible/api/mock_bible_repository.dart';
import '../features/bible/stores/bible_store.dart';
import '../features/points/api/mock_points_repository.dart';
import '../features/points/stores/points_store.dart';
import '../features/prayers/api/mock_prayer_repository.dart';
import '../features/prayers/stores/prayer_store.dart';
import '../shared/audio/playback.dart';
import '../shared/audio/player_store.dart';
import '../shared/audio/recorder.dart';
import '../shared/components/toast.dart';

/// The composition root: the one place that decides which implementations the app uses.
///
/// To move a feature onto the real API, write `ApiBibleRepository implements BibleRepository`
/// (and so on) and pass it here instead of the mock. Screens and stores do not change.
class Services {
  Services({
    required BibleRepository bibleRepository,
    required PrayerRepository prayerRepository,
    required PointsRepository pointsRepository,
    required PlaybackEngine playback,
    required this.newRecorder,
  }) : bible = BibleStore(bibleRepository),
       prayers = PrayerStore(prayerRepository),
       points = PointsStore(pointsRepository),
       player = PlayerStore(playback);

  /// Everything on mock data with simulated audio.
  factory Services.mock({Duration latency = const Duration(milliseconds: 250)}) => Services(
    bibleRepository: MockBibleRepository(latency: latency),
    prayerRepository: MockPrayerRepository(latency: latency),
    pointsRepository: MockPointsRepository(latency: latency),
    playback: SimulatedPlaybackEngine(),
    newRecorder: SimulatedRecorder.new,
  );

  final session = SessionStore();
  final toasts = ToastController();
  final BibleStore bible;
  final PrayerStore prayers;
  final PointsStore points;
  final PlayerStore player;

  /// A fresh recorder for each recording sheet.
  final VoiceRecorder Function() newRecorder;

  void loadAll() {
    bible.load();
    prayers.load();
    points.load();
  }
}

/// The app's services. Tests replace this with `Services.mock(latency: Duration.zero)`.
Services services = Services.mock();
