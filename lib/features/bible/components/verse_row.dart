import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../models/verse.dart';

/// A verse in the chapter: number, text, and who read it (or that it still needs a voice).
/// While it plays it turns white with an espresso bar on the left.
class VerseRow extends StatelessWidget {
  const VerseRow({
    super.key,
    required this.verse,
    required this.tag,
    required this.needsVoice,
    required this.playing,
    required this.onTap,
  });

  final Verse verse;
  final String tag;
  final bool needsVoice;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tagColor = needsVoice ? AppColors.warm : AppColors.muted;
    return Material(
      color: playing ? AppColors.card : Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: playing
              ? const BoxDecoration(
                  border: Border(left: BorderSide(color: AppColors.espresso, width: 3)),
                )
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${verse.number}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(verse.text, style: AppText.scripture),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: needsVoice ? AppColors.warm : AppColors.good,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            tag,
                            style: TextStyle(
                              fontSize: 12,
                              color: tagColor,
                              fontWeight: needsVoice ? FontWeight.w600 : FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
