import '../models/prayer_request.dart';

/// Everything the prayer screens need from the backend. `MockPrayerRepository` stands in until
/// the API exists.
abstract interface class PrayerRepository {
  Future<List<PrayerRequest>> fetchOpenRequests();
  Future<MyRequest> fetchMyRequest();

  /// Sends your recorded prayer to the person who asked.
  Future<void> sendPrayer(String requestId, Duration length);

  Future<PrayerRequest> postRequest({
    required String title,
    required bool anonymous,
    required Duration length,
    required String authorName,
    required String place,
  });
}
