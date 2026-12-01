import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/sheet.dart';
import '../../points/stores/points_store.dart';

Future<void> showLoveGiftSheet(BuildContext context) => showAppSheet<void>(context, (_) => const LoveGiftSheet());

/// An optional thank-you: points split evenly among everyone who prayed for you.
class LoveGiftSheet extends StatefulWidget {
  const LoveGiftSheet({super.key});

  static const amounts = [100, 300, 500, 1000];

  @override
  State<LoveGiftSheet> createState() => _LoveGiftSheetState();
}

class _LoveGiftSheetState extends State<LoveGiftSheet> {
  int _amount = 300;

  /// Each person's share once sent.
  int? _share;

  Future<void> _give(int recipients) async {
    final share = await services.points.sendLoveGift(amount: _amount, recipients: recipients);
    if (share == null) return;
    services.prayers.markGifted();
    if (mounted) setState(() => _share = share);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: services.points,
      builder: (context, _) {
        final people = services.prayers.myRequest.prayedCount;
        if (_share case final share?) {
          return SheetBody(
            children: [
              SuccessView(
                title: 'Thank you sent',
                body:
                    '$people people just received about $share points each, with a note that their prayer reached you.',
              ),
            ],
          );
        }
        final balance = services.points.balance;
        final affordable = _amount <= balance;
        return SheetBody(
          children: [
            SheetHeader(kicker: 'Love gift', title: 'Thank the $people people who prayed'),
            Row(
              children: gapped(
                [
                  for (final a in LoveGiftSheet.amounts)
                    Expanded(
                      child: _AmountButton(
                        key: Key('gift-$a'),
                        amount: a,
                        selected: a == _amount,
                        onTap: a <= balance ? () => setState(() => _amount = a) : null,
                      ),
                    ),
                ],
                8,
                axis: Axis.horizontal,
              ),
            ),
            Panel(
              gap: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                _SumRow(label: 'You give', value: '$_amount points'),
                _SumRow(
                  label: 'Each person receives',
                  value: '≈ ${PointsStore.sharePerPerson(amount: _amount, recipients: people)} points',
                ),
                _SumRow(label: 'Your balance after', value: formatCount(balance - _amount), last: true),
              ],
            ),
            const Text(
              'Completely optional. People pray freely; this is only a way to say thank you. '
              'Points can be used to download Bible books.',
              style: AppText.small,
            ),
            AppButton(
              label: 'Send $_amount points',
              icon: LucideIcons.gift,
              expand: true,
              onPressed: affordable ? () => _give(people) : null,
            ),
          ],
        );
      },
    );
  }
}

class _AmountButton extends StatelessWidget {
  const _AmountButton({super.key, required this.amount, required this.selected, required this.onTap});

  final int amount;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? .35 : 1,
        child: Material(
          color: selected ? AppColors.espresso : AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: selected ? AppColors.espresso : AppColors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Text(
                '$amount',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600, color: selected ? AppColors.card : AppColors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SumRow extends StatelessWidget {
  const _SumRow({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppText.muted),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: AppText.tabular),
          ),
        ],
      ),
    );
  }
}
