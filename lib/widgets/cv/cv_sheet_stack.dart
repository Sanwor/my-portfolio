import 'package:flutter/material.dart';

/// A small stack of "paper sheets" used as the CV illustration.
///
/// When [fanned] is true the back sheets rotate outwards, like a hand
/// fanning a few pages. Everything is drawn with plain containers, so it
/// follows the active theme and needs no image assets.
class CvSheetStack extends StatelessWidget {
  final double size;
  final bool fanned;

  const CvSheetStack({
    super.key,
    this.size = 64,
    this.fanned = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final sheetWidth = size * 0.72;
    final sheetHeight = size * 0.9;
    final radius = BorderRadius.circular(size * 0.09);
    final spread = fanned ? 0.05 : 0.018; // measured in turns

    Widget backSheet(double turns, double fillAlpha) {
      return AnimatedRotation(
        turns: turns,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeOutBack,
        child: Container(
          width: sheetWidth,
          height: sheetHeight,
          decoration: BoxDecoration(
            color: colors.onSurface.withValues(alpha: fillAlpha),
            borderRadius: radius,
            border: Border.all(
              color: colors.onSurface.withValues(alpha: 0.12),
            ),
          ),
        ),
      );
    }

    Widget textLine(double factor, {Color? color}) {
      return FractionallySizedBox(
        widthFactor: factor,
        child: Container(
          height: size * 0.05,
          decoration: BoxDecoration(
            color: color ?? colors.onSurface.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(size),
          ),
        ),
      );
    }

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          backSheet(-spread, 0.05),
          backSheet(spread, 0.08),
          Container(
            width: sheetWidth,
            height: sheetHeight,
            padding: EdgeInsets.all(size * 0.12),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: radius,
              border: Border.all(
                color: colors.primary.withValues(alpha: 0.55),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                textLine(0.5, color: colors.primary.withValues(alpha: 0.85)),
                SizedBox(height: size * 0.07),
                textLine(1),
                SizedBox(height: size * 0.05),
                textLine(0.85),
                SizedBox(height: size * 0.05),
                textLine(0.6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
