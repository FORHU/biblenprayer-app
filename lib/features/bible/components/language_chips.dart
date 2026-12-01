import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/components/layout.dart';

/// One chip per Bible edition. Each language will get its own text and progress.
class LanguageChips extends StatelessWidget {
  const LanguageChips({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: bible.languages.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final language = bible.languages[i];
          final on = language == bible.language;
          return Semantics(
            selected: on,
            child: Material(
              color: on ? AppColors.espresso : AppColors.card,
              shape: StadiumBorder(side: BorderSide(color: on ? AppColors.espresso : AppColors.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  bible.setLanguage(language);
                  if (language != 'English') {
                    services.toasts.show('$language edition: same flow, its own 31,102 verses');
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: Text(
                    language,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: on ? AppColors.card : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
