import 'dart:math' as math;

/// A finished recording. [path] is where a real recorder saved the audio; null when simulated.
class RecordedClip {
  const RecordedClip({required this.length, this.path});

  final Duration length;
  final String? path;
}

/// Records from the microphone. Swap [SimulatedRecorder] for a real one (for example the
/// `record` package) when uploads exist; [RecorderController] does not change.
abstract interface class VoiceRecorder {
  bool get isSimulated;

  Future<void> start();

  /// The input level from 0 to 1, [elapsed] into the recording.
  double level(Duration elapsed);

  Future<RecordedClip> stop(Duration length);

  Future<void> cancel();
}

/// Pretends to record: no microphone, no permission, a believable moving level.
class SimulatedRecorder implements VoiceRecorder {
  @override
  bool get isSimulated => true;

  @override
  Future<void> start() async {}

  @override
  double level(Duration elapsed) {
    final t = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    return .25 + .6 * (math.sin(t * 5.3) * math.sin(t * 1.7 + 1)).abs();
  }

  @override
  Future<RecordedClip> stop(Duration length) async => RecordedClip(length: length);

  @override
  Future<void> cancel() async {}
}
