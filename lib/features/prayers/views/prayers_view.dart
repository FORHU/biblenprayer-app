import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../components/for_me_section.dart';
import '../components/request_card.dart';
import '../sheets/new_request_sheet.dart';
import '../stores/prayer_store.dart';

/// The prayer wall (requests from strangers) and "For me" (everyone who prayed for you).
class PrayersView extends StatelessWidget {
  const PrayersView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.prayers, services.points],
      alsoListenTo: [services.player],
      builder: (context) {
        final prayers = services.prayers;
        final onWall = prayers.tab == PrayerTab.wall;
        return Stack(
          children: [
            TabScreen(
              children: [
                const TopBar(title: 'Prayers'),
                onWall
                    ? TitleBlock(kicker: '${prayers.openCount} open requests', title: 'Someone needs your voice')
                    : const TitleBlock(kicker: 'Your request', title: 'Voices praying for you'),
                const _PrayerTabs(),
                if (onWall)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: gapped([for (final r in prayers.requests) RequestCard(request: r)], 12),
                  )
                else
                  const ForMeSection(),
              ],
            ),
            if (onWall)
              Positioned(
                right: 18,
                // Clear of the now-playing bar when it is showing.
                bottom: services.player.current != null ? 88 : 16,
                child: AppButton(
                  label: 'Ask for prayer',
                  icon: LucideIcons.plus,
                  shadow: true,
                  onPressed: () => showNewRequestSheet(context),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PrayerTabs extends StatelessWidget {
  const _PrayerTabs();

  @override
  Widget build(BuildContext context) => Watch([services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    final prayers = services.prayers;
    final newVoices = prayers.newVoiceCount;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              label: 'Prayer wall',
              selected: prayers.tab == PrayerTab.wall,
              onTap: () => prayers.showTab(PrayerTab.wall),
            ),
          ),
          Expanded(
            child: _Segment(
              label: 'For me',
              badge: newVoices > 0 ? CountBadge('$newVoices') : null,
              selected: prayers.tab == PrayerTab.mine,
              onTap: () => prayers.showTab(PrayerTab.mine),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.selected, required this.onTap, this.badge});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.card : Colors.transparent,
        shape: const StadiumBorder(),
        elevation: selected ? 1 : 0,
        shadowColor: const Color(0x14000000),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: TextStyle(fontWeight: FontWeight.w600, color: selected ? AppColors.ink : AppColors.muted),
                ),
                if (badge != null) ...[const SizedBox(width: 6), badge!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
