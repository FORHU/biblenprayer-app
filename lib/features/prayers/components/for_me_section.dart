import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../models/prayer_request.dart';
import '../sheets/love_gift_sheet.dart';

/// Your request and every voice that prayed for it, with Play all and the optional love gift.
class ForMeSection extends StatelessWidget {
  const ForMeSection({super.key});

  PlaybackItem _item(int i, VoicePrayer v) {
    final person = personById(v.personId);
    return PlaybackItem(
      key: 'mine-$i',
      label: 'Prayer from ${person.name}',
      subtitle: person.city,
      text: v.transcript,
      voice: i,
    );
  }

  @override
  Widget build(BuildContext context) => Watch([services.prayers, services.player], builder: _build);

  Widget _build(BuildContext context) {
    final prayers = services.prayers;
    final player = services.player;
    final mine = prayers.myRequest;
    final voices = mine.voices;

    void playAll() {
      prayers.markHeard();
      player.playQueue([for (var i = 0; i < voices.length; i++) _item(i, voices[i])]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        PhotoCard(
          scene: Scene.meadow,
          seed: 11,
          height: 190,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PillRow(
                left: Pill(mine.anonymous ? 'Posted anonymously' : 'Posted by you'),
                right: Pill('${mine.hoursLeft}h left', light: true),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(mine.title, style: AppText.h2.copyWith(color: AppColors.card)),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('${mine.prayedCount}', style: AppText.bigNumber.copyWith(color: AppColors.card)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'people prayed for you',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.card.withValues(alpha: .85)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: AppButton(label: 'Play all', icon: Icons.play_arrow_rounded, expand: true, onPressed: playAll),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AppButton(
                label: mine.gifted ? 'Gift sent' : 'Love gift',
                icon: LucideIcons.gift,
                variant: AppButtonVariant.white,
                expand: true,
                onPressed: mine.gifted ? null : () => showLoveGiftSheet(context),
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            for (var i = 0; i < voices.length; i++)
              VoiceRow(
                title: personById(voices[i].personId).name,
                subtitle: '${personById(voices[i].personId).city} · ${formatClock(voices[i].seconds)}',
                textWidth: 116,
                playLabel: 'Play prayer from ${personById(voices[i].personId).name}',
                onPlay: () {
                  prayers.markHeard();
                  player.play(_item(i, voices[i]));
                },
                wave: WaveMini(seed: i + 3, bars: 18, active: player.isPlaying('mine-$i')),
                trailing: [if (voices[i].isNew) const CountBadge('new')],
              ),
            if (mine.prayedCount > voices.length) FinePrint('+ ${mine.prayedCount - voices.length} more prayers'),
          ], 8),
        ),
      ], 24),
    );
  }
}
