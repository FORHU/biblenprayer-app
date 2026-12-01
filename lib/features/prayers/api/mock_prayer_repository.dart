import '../../../shared/people.dart';
import '../models/prayer_request.dart';
import 'prayer_repository.dart';

export 'prayer_repository.dart';

/// Serves the prototype's example prayer requests with a short delay, like a network would.
class MockPrayerRepository implements PrayerRepository {
  MockPrayerRepository({this.latency = const Duration(milliseconds: 250)});

  final Duration latency;
  int _nextId = 0;

  Future<T> _respond<T>(T Function() value) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return value();
  }

  static const _prayerTexts = [
    'Lord Jesus, I lift up this little one to you. Touch her body and give her parents your peace tonight. Amen.',
    'Father, you are the great physician. Bring healing and strength, and let this family feel how loved they are. In Jesus name.',
    'God, we stand together from far away. Calm every fear and restore health completely. Amen.',
    'Heavenly Father, hold this family close. Guide the doctors hands and give rest to the tired parents. Amen.',
    'Lord, nothing is impossible for you. We ask for a full recovery and for joy in this home again. Amen.',
  ];

  static PrayerRequest _request(
    String id,
    String title,
    String author,
    String place,
    int hoursLeft,
    int count,
    String said,
    List<int> prayers,
  ) => PrayerRequest(
    id: id,
    title: title,
    author: author,
    place: place,
    hoursLeft: hoursLeft,
    prayedCount: count,
    transcript: said,
    prayerIds: [for (final i in prayers) mockPeople[i].id],
    requestSeconds: 12 + title.length % 15,
  );

  @override
  Future<List<PrayerRequest>> fetchOpenRequests() => _respond(
    () => [
      _request(
        'r1',
        'Healing for my 6-year-old daughter',
        'Anonymous',
        'Davao, Philippines',
        18,
        23,
        'Please pray for my daughter Ana. She has had a high fever for five days and the doctors are running tests. I am scared.',
        [0, 1, 2, 3, 4, 5, 6],
      ),
      _request(
        'r2',
        'Job interview on Friday',
        'Joshua R.',
        'Cebu, Philippines',
        9,
        41,
        'I have a job interview this Friday. My family depends on it. Pray for calm and wisdom.',
        [2, 4, 6],
      ),
      _request(
        'r3',
        'Father in surgery tomorrow',
        'Anonymous',
        'Seoul, Korea',
        22,
        112,
        'My father has heart surgery tomorrow morning. Please pray for the surgeons and for his recovery.',
        [1, 3, 5, 7],
      ),
      _request(
        'r4',
        'Bar exam results next week',
        'Anonymous',
        'Manila, Philippines',
        4,
        67,
        'I took the bar exam and results come next week. Pray for peace whatever the outcome.',
        [0, 5],
      ),
      _request(
        'r5',
        'Reconciliation with my brother',
        'Grace L.',
        'Singapore',
        15,
        18,
        'My brother and I have not spoken in three years. Pray that God softens both our hearts.',
        [6, 2],
      ),
    ],
  );

  @override
  Future<MyRequest> fetchMyRequest() => _respond(
    () => MyRequest(
      title: 'Healing for my 6-year-old daughter',
      hoursLeft: 18,
      prayedCount: 23,
      anonymous: true,
      voices: [
        for (var i = 0; i < mockPeople.length; i++)
          VoicePrayer(
            personId: mockPeople[i].id,
            seconds: 14 + (i * 3) % 7,
            transcript: _prayerTexts[i % _prayerTexts.length],
            isNew: i < 3,
          ),
      ],
    ),
  );

  @override
  Future<void> sendPrayer(String requestId, Duration length) => _respond(() {});

  @override
  Future<PrayerRequest> postRequest({
    required String title,
    required bool anonymous,
    required Duration length,
    required String authorName,
    required String place,
  }) => _respond(
    () => PrayerRequest(
      id: 'new${_nextId++}',
      title: title,
      author: anonymous ? 'Anonymous' : authorName,
      place: place,
      hoursLeft: PrayerRequest.openHours,
      prayedCount: 0,
      transcript: title,
      prayerIds: const [],
      requestSeconds: length.inSeconds,
    ),
  );
}
