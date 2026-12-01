import '../../../shared/loadable_store.dart';
import '../api/prayer_repository.dart';
import '../models/prayer_request.dart';

enum PrayerTab { wall, mine }

/// The prayer wall, the requests you prayed for, and your own request.
class PrayerStore extends LoadableStore {
  PrayerStore(this._repository);

  final PrayerRepository _repository;

  List<PrayerRequest> _requests = const [];
  MyRequest? _mine;
  final Set<String> _prayed = {};
  PrayerTab _tab = PrayerTab.wall;

  @override
  Future<void> fetch() async {
    final (requests, mine) = await (_repository.fetchOpenRequests(), _repository.fetchMyRequest()).wait;
    _requests = requests;
    _mine = mine;
  }

  /// Which half of the Prayers screen is showing. Home's tiles can switch it before navigating.
  PrayerTab get tab => _tab;

  void showTab(PrayerTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }

  // The wall

  List<PrayerRequest> get requests => _requests;
  int get openCount => _requests.length;
  int get unprayedCount => _requests.where((r) => !_prayed.contains(r.id)).length;

  PrayerRequest requestById(String id) => _requests.firstWhere((r) => r.id == id);

  bool hasPrayed(String requestId) => _prayed.contains(requestId);

  /// Everyone who prayed, you included once you have.
  int prayedCount(PrayerRequest request) => request.prayedCount + (hasPrayed(request.id) ? 1 : 0);

  Future<void> pray(String requestId, Duration length) async {
    if (hasPrayed(requestId)) return;
    _prayed.add(requestId);
    notifyListeners();
    await _repository.sendPrayer(requestId, length);
  }

  Future<void> postRequest({
    required String title,
    required bool anonymous,
    required Duration length,
    required String authorName,
    required String place,
  }) async {
    final request = await _repository.postRequest(
      title: title,
      anonymous: anonymous,
      length: length,
      authorName: authorName,
      place: place,
    );
    _requests = [request, ..._requests];
    _tab = PrayerTab.wall;
    notifyListeners();
  }

  // Your request

  MyRequest get myRequest => _mine!;
  int get newVoiceCount => myRequest.voices.where((v) => v.isNew).length;

  /// You listened, so nothing is new any more.
  void markHeard() {
    if (newVoiceCount == 0) return;
    _mine = myRequest.copyWith(voices: [for (final v in myRequest.voices) v.heard()]);
    notifyListeners();
  }

  void markGifted() {
    _mine = myRequest.copyWith(gifted: true);
    notifyListeners();
  }
}
