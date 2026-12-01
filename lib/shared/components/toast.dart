import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Short confirmations ("+500 points (demo)") shown at the top, over everything, for 2.4 seconds.
class ToastController extends ChangeNotifier {
  String? _message;
  int _serial = 0;

  String? get message => _message;

  /// Changes with every [show], so the same message twice restarts the timer.
  int get serial => _serial;

  void show(String message) {
    _message = message;
    _serial++;
    notifyListeners();
  }

  void clear() {
    if (_message == null) return;
    _message = null;
    notifyListeners();
  }
}

class ToastHost extends StatefulWidget {
  const ToastHost({super.key, required this.controller});

  static const visibleFor = Duration(milliseconds: 2400);

  final ToastController controller;

  @override
  State<ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<ToastHost> {
  Timer? _timer;
  int _shown = -1;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final c = widget.controller;
    if (c.message != null && c.serial != _shown) {
      _shown = c.serial;
      _timer?.cancel();
      _timer = Timer(ToastHost.visibleFor, c.clear);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.controller.message;
    if (message == null) return const SizedBox.shrink();
    return IgnorePointer(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Center(
            child: Material(
              color: AppColors.espresso,
              shape: const StadiumBorder(),
              elevation: 8,
              shadowColor: const Color(0x33000000),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.card, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
