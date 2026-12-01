import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../components/journey_section.dart';
import '../components/level_panel.dart';
import '../components/progress_panels.dart';
import '../components/verse_of_the_day_card.dart';

/// Verse of the day, today's journey, your level, the whole-Bible count and the church race.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.bible, services.prayers, services.points],
      alsoListenTo: [services.session],
      builder: (context) => const TabScreen(
        children: [
          TopBar(title: 'BibleNPrayer'),
          VerseOfTheDayCard(),
          FullBleed(child: JourneySection()),
          LevelPanel(),
          WholeBiblePanel(),
          ChurchRacePanel(),
          FinePrint('Prototype with example data. Points and payments are not real.'),
        ],
      ),
    );
  }
}
