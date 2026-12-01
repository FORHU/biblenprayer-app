import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/audio/recorder_controller.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/recorder_panel.dart';
import '../../../shared/components/sheet.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';

Future<void> showRequestSheet(BuildContext context, String requestId) =>
    showAppSheet<void>(context, (_) => RequestSheet(requestId: requestId));

/// Hear someone's request and answer with a 20-second voice prayer.
class RequestSheet extends StatefulWidget {
  const RequestSheet({super.key, required this.requestId});

  static const maxSeconds = 20;

  final String requestId;

  @override
  State<RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<RequestSheet> {
  late final _recorder = RecorderController(maxSeconds: RequestSheet.maxSeconds, recorder: services.newRecorder());
  bool _sent = false;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    await services.prayers.pray(widget.requestId, _recorder.clip!.length);
    if (mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([services.prayers, services.player, _recorder]),
      builder: (context, _) {
        if (_sent) {
          return const SheetBody(
            children: [
              SuccessView(
                title: 'Prayer sent',
                body: 'Your voice is now in their inbox. If they send a love gift, you will see it in Points.',
              ),
            ],
          );
        }
        final prayers = services.prayers;
        final request = prayers.requestById(widget.requestId);
        final playKey = 'req-${request.id}';
        return SheetBody(
          children: [
            SheetHeader(
              kicker: '${request.hoursLeft} hours left · ${request.author}, ${request.place}',
              title: request.title,
            ),
            VoiceRow(
              title: 'Their request',
              subtitle: formatClock(request.requestSeconds),
              textWidth: 92,
              playLabel: 'Play request',
              onPlay: () => services.player.play(
                PlaybackItem(
                  key: playKey,
                  label: request.title,
                  subtitle: '${request.author} · ${request.place}',
                  text: request.transcript,
                  voice: 5,
                ),
              ),
              wave: WaveMini(seed: request.title.length, bars: 20, active: services.player.isPlaying(playKey)),
            ),
            Row(
              children: [
                FaceStack(people: [for (final id in request.prayerIds.take(5)) personById(id)]),
                if (request.prayerIds.isNotEmpty) const SizedBox(width: 10),
                Expanded(child: Text('${prayers.prayedCount(request)} people have prayed', style: AppText.muted)),
              ],
            ),
            if (prayers.hasPrayed(request.id))
              const SuccessView(
                title: 'You prayed',
                body: 'Your 20-second prayer was delivered. They will hear your voice.',
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  const Text('Pray for them', style: AppText.h2),
                  RecorderPanel(controller: _recorder, label: 'Speak a short prayer'),
                  AppButton(
                    label: 'Send my prayer',
                    expand: true,
                    onPressed: _recorder.phase == RecorderPhase.done && _recorder.clip != null ? _send : null,
                  ),
                ], 12),
              ),
          ],
        );
      },
    );
  }
}
