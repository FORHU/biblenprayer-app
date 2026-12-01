import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../shared/components/toast.dart';
import 'router/app_router.dart';
import 'services.dart';
import 'theme/app_theme.dart';

class BibleNPrayerApp extends StatefulWidget {
  const BibleNPrayerApp({super.key});

  @override
  State<BibleNPrayerApp> createState() => _BibleNPrayerAppState();
}

class _BibleNPrayerAppState extends State<BibleNPrayerApp> {
  late final GoRouter _router = buildRouter(services.session);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'BibleNPrayer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: _router,
      // The toast sits above the navigator so it shows over bottom sheets too.
      builder: (context, child) => Stack(
        children: [
          child ?? const SizedBox.shrink(),
          Positioned(top: 0, left: 0, right: 0, child: ToastHost(controller: services.toasts)),
        ],
      ),
    );
  }
}
