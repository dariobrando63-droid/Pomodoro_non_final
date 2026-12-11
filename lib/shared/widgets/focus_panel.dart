import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Permukaan merah khas Pomodoro dengan ornamen cincin statis.
class FocusPanel extends StatelessWidget {
  const FocusPanel({required this.child, super.key});

  final Widget child;
  static const ink = Colors.white;
  static const softInk = AppColors.lightBlush;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.lightPrimaryDark, Color(0xFF761F19)],
          ),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              end: -60,
              top: -64,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: SizedBox.square(
                    dimension: 240,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        for (final size in [92.0, 140.0, 188.0, 236.0])
                          Container(
                            width: size,
                            height: size,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0x33FFFFFF)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: double.infinity, child: child),
          ],
        ),
      ),
    );
  }
}
