import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../models/prayer_request.dart';
import '../sheets/request_sheet.dart';

/// A request on the wall: title, who and where, the hours left, and who already prayed.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request});

  final PrayerRequest request;

  @override
  Widget build(BuildContext context) {
    final prayers = services.prayers;
    final prayed = prayers.hasPrayed(request.id);
    void open() => showRequestSheet(context, request.id);
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(request.title, style: AppText.h3.copyWith(fontSize: 17)),
                        const SizedBox(height: 4),
                        Text('${request.author} · ${request.place}', style: AppText.small),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  CountdownRing(hoursLeft: request.hoursLeft, totalHours: PrayerRequest.openHours),
                ],
              ),
              WaveMini(seed: request.id.codeUnitAt(1) + request.title.length),
              Row(
                children: [
                  FaceStack(people: [for (final id in request.prayerIds.take(4)) personById(id)]),
                  if (request.prayerIds.isNotEmpty) const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${prayers.prayedCount(request)} prayed',
                      style: AppText.small.copyWith(fontFeatures: AppText.tabular),
                    ),
                  ),
                  if (prayed)
                    const StatusTag('You prayed', positive: true)
                  else
                    AppButton(label: 'Pray', icon: LucideIcons.mic, small: true, onPressed: open),
                ],
              ),
            ], 12),
          ),
        ),
      ),
    );
  }
}
