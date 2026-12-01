import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/people.dart';
import '../../../shared/components/layout.dart';

/// "Kim, Maria and Anna".
String joinNames(List<String> names) =>
    names.length < 2 ? names.join() : '${names.sublist(0, names.length - 1).join(', ')} and ${names.last}';

/// The big photo card on Home. Tapping it plays the verse in each reader's voice.
class VerseOfTheDayCard extends StatelessWidget {
  const VerseOfTheDayCard({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final votd = services.bible.verseOfTheDay;
    final readers = [for (final id in votd.readerIds) personById(id)];
    final verse = votd.verse;

    void play() => services.player.playQueue([
      for (var i = 0; i < readers.length; i++)
        PlaybackItem(
          key: 'votd-$i',
          label: verse.reference,
          subtitle: 'Read by ${readers[i].name}',
          text: verse.text,
          voice: i,
        ),
    ]);

    return Semantics(
      button: true,
      label: 'Play the verse of the day',
      child: PhotoCard(
        scene: Scene.lake,
        seed: 7,
        height: 250,
        onTap: play,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PillRow(
              left: const Pill('Verse of the day'),
              right: Pill('${readers.length} voices', icon: Icons.star_rounded, iconColor: AppColors.star, light: true),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  verse.text,
                  style: const TextStyle(
                    fontFamily: AppFonts.word,
                    fontSize: 24,
                    height: 1.15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.card,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${verse.reference} · Tap to hear it read by ${joinNames([for (final r in readers) r.firstName])}',
                  style: TextStyle(fontSize: 12.5, color: AppColors.card.withValues(alpha: .85)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
