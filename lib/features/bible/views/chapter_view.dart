import 'package:go_router/go_router.dart';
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
import '../../../shared/people.dart';
import '../components/verse_row.dart';
import '../models/take.dart';
import '../models/verse.dart';
import '../sheets/verse_sheet.dart';

/// A chapter, verse by verse, each showing who read it. Only Genesis 1 is in the mock data.
class ChapterView extends StatelessWidget {
  const ChapterView({super.key, required this.book, required this.chapter});

  final String book;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      child: StoreGate(
        stores: [services.bible],
        alsoListenTo: [services.player],
        builder: (context) {
          final bible = services.bible;
          final ch = bible.chapter;
          if (book.toLowerCase() != ch.book.toLowerCase() || chapter != ch.number) {
            return const Center(child: Text('This chapter is not in the mock data yet', style: AppText.muted));
          }
          return TabScreen(
            children: [
              _Hero(chapter: ch, language: bible.language),
              Row(
                children: [
                  AppButton(label: 'Play chapter', icon: Icons.play_arrow_rounded, onPressed: () => _playChapter(ch)),
                  const Spacer(),
                  Text(
                    '${ch.verses.length} verses\n${bible.chapterVoiceCount} voices',
                    textAlign: TextAlign.right,
                    style: AppText.small,
                  ),
                ],
              ),
              FullBleed(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: gapped([for (final verse in ch.verses) _verseRow(context, verse)], 2),
                  ),
                ),
              ),
              const FinePrint('Genesis 1:1–14 in the mock data (KJV, public domain).'),
            ],
          );
        },
      ),
    );
  }

  Widget _verseRow(BuildContext context, Verse verse) {
    final bible = services.bible;
    final top = bible.topTake(verse.number);
    final count = bible.takesFor(verse.number).length;
    return VerseRow(
      verse: verse,
      needsVoice: top == null,
      tag: top == null
          ? 'Needs a voice. Be the first.'
          : '${_readerName(top)} · ${_readerCity(top)} · $count ${count == 1 ? 'take' : 'takes'}',
      playing: services.player.isPlaying(verseKey(verse)),
      onTap: () => showVerseSheet(context, verse.number),
    );
  }

  void _playChapter(Chapter ch) {
    final bible = services.bible;
    services.player.playQueue([
      for (final verse in ch.verses)
        if (bible.topTake(verse.number) case final top?)
          PlaybackItem(
            key: verseKey(verse),
            label: verse.reference,
            subtitle: 'Read by ${top.isMine ? 'you' : _readerName(top)} · ${_readerCity(top)}',
            text: verse.text,
            voice: top.isMine ? 0 : mockPeople.indexOf(personById(top.readerId!)),
          ),
    ]);
  }
}

/// Identifies a verse row for highlighting while it plays.
String verseKey(Verse verse) => '${verse.book}-${verse.chapter}-${verse.number}';

String _readerName(Take take) => take.isMine ? 'You' : personById(take.readerId!).name;

String _readerCity(Take take) => take.isMine ? services.session.user.city : personById(take.readerId!).city;

class _Hero extends StatelessWidget {
  const _Hero({required this.chapter, required this.language});

  final Chapter chapter;
  final String language;

  @override
  Widget build(BuildContext context) {
    return PhotoCard(
      scene: chapter.artwork,
      seed: 3,
      height: 170,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconButton(
                icon: LucideIcons.chevronLeft,
                iconSize: 20,
                semanticLabel: 'Back to books',
                onPressed: () => context.go('/bible'),
              ),
              Pill(language),
            ],
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${chapter.book} · Chapter ${chapter.number}',
                  style: TextStyle(fontSize: 13, color: AppColors.card.withValues(alpha: .85)),
                ),
                Text(chapter.title, style: AppText.h1.copyWith(fontSize: 28, color: AppColors.card)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
