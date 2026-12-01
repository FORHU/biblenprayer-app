import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import 'landscape.dart';

export '../scene.dart';

/// A rounded "photo" (a drawn landscape). With [shade], the bottom darkens so white text reads.
class PhotoCard extends StatelessWidget {
  const PhotoCard({
    super.key,
    required this.scene,
    this.seed = 3,
    this.radius = 24,
    this.shade = true,
    this.padding = const EdgeInsets.all(14),
    this.minHeight = 0,
    this.height,
    this.width,
    this.onTap,
    this.child,
  });

  final Scene scene;
  final int seed;
  final double radius;
  final bool shade;
  final EdgeInsetsGeometry padding;
  final double minHeight;
  final double? height;
  final double? width;
  final VoidCallback? onTap;
  final Widget? child;

  static const _shade = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0, .4, 1],
    colors: [Color(0x14140E0C), Color(0x4D140E0C), Color(0xC7140E0C)],
  );

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(padding: padding, child: child ?? const SizedBox.shrink()),
    );
    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: ColoredBox(
          color: AppColors.soft,
          child: Stack(
            fit: height != null ? StackFit.expand : StackFit.loose,
            children: [
              Positioned.fill(
                child: Landscape(scene: scene, seed: seed),
              ),
              if (shade)
                const Positioned.fill(
                  child: DecoratedBox(decoration: BoxDecoration(gradient: _shade)),
                ),
              content,
              // On top, so the ripple shows over the picture.
              if (onTap != null)
                Positioned.fill(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(onTap: onTap),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
