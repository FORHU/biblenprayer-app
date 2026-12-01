/// A request on the prayer wall. It stays open for 24 hours.
class PrayerRequest {
  const PrayerRequest({
    required this.id,
    required this.title,
    required this.author,
    required this.place,
    required this.hoursLeft,
    required this.prayedCount,
    required this.transcript,
    required this.prayerIds,
    required this.requestSeconds,
  });

  final String id;
  final String title;

  /// "Anonymous" or the author's short name.
  final String author;
  final String place;
  final int hoursLeft;

  /// People who prayed before you opened the app.
  final int prayedCount;

  /// What the request recording says (the simulated audio reads this).
  final String transcript;

  /// People who prayed, newest first, for the faces row.
  final List<String> prayerIds;
  final int requestSeconds;

  static const openHours = 24;
}

/// A short voice prayer someone recorded for you.
class VoicePrayer {
  const VoicePrayer({required this.personId, required this.seconds, required this.transcript, required this.isNew});

  final String personId;
  final int seconds;
  final String transcript;
  final bool isNew;

  VoicePrayer heard() => VoicePrayer(personId: personId, seconds: seconds, transcript: transcript, isNew: false);
}

/// The request you posted, with every voice that prayed for it.
class MyRequest {
  const MyRequest({
    required this.title,
    required this.hoursLeft,
    required this.prayedCount,
    required this.voices,
    required this.anonymous,
    this.gifted = false,
  });

  final String title;
  final int hoursLeft;
  final int prayedCount;

  /// The voices loaded so far (the newest ones); [prayedCount] can be larger.
  final List<VoicePrayer> voices;
  final bool anonymous;

  /// Whether you already sent a love gift to everyone who prayed.
  final bool gifted;

  MyRequest copyWith({List<VoicePrayer>? voices, bool? gifted}) => MyRequest(
        title: title,
        hoursLeft: hoursLeft,
        prayedCount: prayedCount,
        voices: voices ?? this.voices,
        anonymous: anonymous,
        gifted: gifted ?? this.gifted,
      );
}
