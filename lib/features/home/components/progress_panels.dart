import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../bible/models/progress.dart';
import '../../../shared/components/layout.dart';

/// "8,413 of 31,102 verses voiced" with a bar. Also used at the top of the Bible tab.
class WholeBiblePanel extends StatelessWidget {
  const WholeBiblePanel({super.key, this.onBibleTab = false});

  /// The Bible tab's version: "English edition · 6,940 readers" instead of a title.
  final bool onBibleTab;

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    return Panel(
      children: [
        if (onBibleTab)
          Row(
            children: [
              Expanded(
                child: Text('${bible.language} edition', overflow: TextOverflow.ellipsis, style: AppText.small),
              ),
              const SizedBox(width: 12),
              Text('${formatCount(bible.readers)} readers', style: AppText.small),
            ],
          )
        else
          SectionHeader('Whole Bible', trailing: Text(bible.language, style: AppText.small)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(formatCount(bible.wholeBibleVoiced), style: AppText.bigNumber),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'of ${formatCount(bible.totalVerses)} verses${onBibleTab ? '' : ' voiced'}',
                style: AppText.muted,
              ),
            ),
          ],
        ),
        ProgressBar(value: bible.wholeBibleProgress),
      ],
    );
  }
}

/// Churches competing to voice the most verses this month. Your church is marked "You".
class ChurchRacePanel extends StatelessWidget {
  const ChurchRacePanel({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final race = services.bible.churchRace;
    return Panel(
      children: [
        const SectionHeader('Church race', trailing: Text('This month', style: AppText.small)),
        Column(
          children: [
            for (var i = 0; i < race.length; i++) _RaceRow(rank: i + 1, standing: race[i], last: i == race.length - 1),
          ],
        ),
      ],
    );
  }
}

class _RaceRow extends StatelessWidget {
  const _RaceRow({required this.rank, required this.standing, required this.last});

  final int rank;
  final ChurchStanding standing;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$rank',
              style: TextStyle(fontWeight: FontWeight.w600, color: standing.isMine ? AppColors.ink : AppColors.muted),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Flexible(child: Text(standing.label, overflow: TextOverflow.ellipsis)),
                if (standing.isMine) ...[
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(999)),
                    child: const Text('You', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatCount(standing.verses),
            style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: AppText.tabular),
          ),
        ],
      ),
    );
  }
}
