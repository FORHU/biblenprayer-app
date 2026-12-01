import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/recorder_controller.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/recorder_panel.dart';
import '../../../shared/components/sheet.dart';

Future<void> showNewRequestSheet(BuildContext context) => showAppSheet<void>(context, (_) => const NewRequestSheet());

/// Ask for prayer: a short title, your voice, and whether to stay anonymous.
class NewRequestSheet extends StatefulWidget {
  const NewRequestSheet({super.key});

  static const maxSeconds = 60;
  static const maxTitleLength = 60;

  @override
  State<NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends State<NewRequestSheet> {
  late final _recorder = RecorderController(maxSeconds: NewRequestSheet.maxSeconds, recorder: services.newRecorder());
  final _title = TextEditingController();
  bool _anonymous = true;
  bool _posted = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _recorder.dispose();
    _title.dispose();
    super.dispose();
  }

  bool get _canPost => _recorder.phase == RecorderPhase.done && _recorder.clip != null && _title.text.trim().isNotEmpty;

  Future<void> _post() async {
    final user = services.session.user;
    await services.prayers.postRequest(
      title: _title.text.trim(),
      anonymous: _anonymous,
      length: _recorder.clip!.length,
      authorName: user.name,
      place: user.place,
    );
    if (mounted) setState(() => _posted = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_posted) {
      return const SheetBody(
        children: [
          SuccessView(
            title: 'Request posted',
            body: 'People around the world can now pray for you. You will hear each prayer under “For me”.',
          ),
        ],
      );
    }
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.line),
    );
    return ListenableBuilder(
      listenable: _recorder,
      builder: (context, _) => SheetBody(
        children: [
          const SheetHeader(kicker: 'Ask for prayer', title: 'What can we pray for?'),
          TextField(
            controller: _title,
            maxLength: NewRequestSheet.maxTitleLength,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 15, color: AppColors.ink),
            decoration: const InputDecoration(
              hintText: 'Short title, e.g. Healing for my mother',
              hintStyle: TextStyle(color: AppColors.faint),
              counterText: '',
              filled: true,
              fillColor: AppColors.card,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              border: border,
              enabledBorder: border,
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide(color: AppColors.espresso),
              ),
            ),
          ),
          RecorderPanel(controller: _recorder, label: 'Tell us in your own voice'),
          _ToggleRow(
            title: 'Post anonymously',
            subtitle: 'Only your city is shown',
            value: _anonymous,
            onChanged: (v) => setState(() => _anonymous = v),
          ),
          const Text(
            'Your request stays open for 24 hours. People reply with 20-second voice prayers.',
            style: AppText.small,
          ),
          AppButton(label: 'Post request', expand: true, onPressed: _canPost ? _post : null),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: title,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(subtitle, style: AppText.small),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 46,
                  height: 28,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: value ? AppColors.espresso : AppColors.switchOff,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 150),
                    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.card,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
