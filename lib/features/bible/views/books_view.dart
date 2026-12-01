import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../../home/components/progress_panels.dart';
import '../components/book_row.dart';
import '../components/language_chips.dart';

/// The Bible tab: editions, overall progress, and the books.
class BooksView extends StatelessWidget {
  const BooksView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.bible, services.points],
      builder: (context) {
        final bible = services.bible;
        final points = services.points;
        return TabScreen(
          children: [
            const TopBar(title: 'Bible'),
            const TitleBlock(kicker: 'One verse, one voice', title: 'The Bible, read by all of us'),
            const FullBleed(child: LanguageChips()),
            const WholeBiblePanel(onBibleTab: true),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                const SectionHeader('Books', trailing: LinkLabel('All 66', chevron: true)),
                for (final book in bible.books)
                  BookRow(
                    book: book,
                    detail:
                        '${formatCount(book.voicedVerses)} / ${formatCount(book.totalVerses)} verses'
                        '${book.isComplete ? ' · complete' : ''}',
                    trailing: points.isDownloaded(book.name)
                        ? const StatusTag('Saved', positive: true)
                        : Text('${book.percentVoiced}%', style: AppText.small.copyWith(fontFeatures: AppText.tabular)),
                    onTap: () {
                      if (book.name == 'Genesis') {
                        context.go('/bible/genesis/1');
                      } else {
                        services.toasts.show('Only Genesis 1 is in the mock data for now');
                      }
                    },
                  ),
              ], 10),
            ),
          ],
        );
      },
    );
  }
}
