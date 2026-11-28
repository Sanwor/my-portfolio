import 'package:flutter/material.dart';

import '../../app/theme/app_fonts.dart';
import 'cv_sheet_stack.dart';
import 'cv_viewer_dialog.dart';

/// Call-to-action banner shown under the project grid.
///
/// Wide screens: [sheet stack] [copy] [button] in one row.
/// Narrow screens: everything stacks and the button becomes full width.
class CvCtaCard extends StatefulWidget {
  const CvCtaCard({super.key});

  @override
  State<CvCtaCard> createState() => _CvCtaCardState();
}

class _CvCtaCardState extends State<CvCtaCard> {
  bool _isHovered = false;

  void _setHovered(bool value) {
    if (mounted && _isHovered != value) {
      setState(() => _isHovered = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isWide = width >= 680;
        final isSmall = width < 360;
        final padding = isSmall ? 18.0 : (isWide ? 28.0 : 22.0);

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colors.primary.withValues(alpha: _isHovered ? 0.13 : 0.07),
                  colors.surface,
                ],
              ),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _isHovered
                    ? colors.primary.withValues(alpha: 0.45)
                    : theme.dividerColor.withValues(alpha: 0.35),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => showCvViewer(context),
                child: Padding(
                  padding: EdgeInsets.all(padding),
                  child: isWide
                      ? _buildWide(context, width)
                      : _buildNarrow(context, isSmall),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWide(BuildContext context, double width) {
    final isLarge = width >= 900;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CvSheetStack(size: isLarge ? 84 : 72, fanned: _isHovered),
        SizedBox(width: isLarge ? 32 : 24),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEyebrow(context),
              const SizedBox(height: 12),
              _buildTitle(context, fontSize: isLarge ? 36 : 30),
              const SizedBox(height: 10),
              _buildBody(context, fontSize: 15),
            ],
          ),
        ),
        SizedBox(width: isLarge ? 32 : 24),
        _buildButton(context, fullWidth: false),
      ],
    );
  }

  Widget _buildNarrow(BuildContext context, bool isSmall) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CvSheetStack(size: isSmall ? 48 : 56, fanned: _isHovered),
            const SizedBox(width: 14),
            Expanded(child: _buildEyebrow(context)),
          ],
        ),
        const SizedBox(height: 18),
        _buildTitle(context, fontSize: isSmall ? 26 : 30),
        const SizedBox(height: 10),
        _buildBody(context, fontSize: isSmall ? 13.5 : 14.5),
        const SizedBox(height: 20),
        _buildButton(context, fullWidth: true),
      ],
    );
  }

  Widget _buildEyebrow(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            'BEYOND THE PORTFOLIO',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: colors.onSurface.withValues(alpha: 0.55),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitle(BuildContext context, {required double fontSize}) {
    final colors = Theme.of(context).colorScheme;

    TextStyle style(Color color) => AppFonts.oswald(
          fontSize: fontSize,
          height: 1.05,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.6,
          color: color,
        );

    return RichText(
      text: TextSpan(
        style: style(colors.onSurface),
        children: [
          const TextSpan(text: 'MORE WORK, '),
          TextSpan(
            text: 'IN MY CV.',
            style: style(colors.primary),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, {required double fontSize}) {
    final theme = Theme.of(context);

    return Text(
      'The apps I have worked on professionally are covered in my CV. '
      'Open it right here.',
      style: theme.textTheme.bodyMedium?.copyWith(
        fontSize: fontSize,
        height: 1.6,
        color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
      ),
    );
  }

  Widget _buildButton(BuildContext context, {required bool fullWidth}) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: _isHovered ? 0.35 : 0.0),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: Text(
              'View my professional work',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
                color: colors.onPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          AnimatedSlide(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            offset: _isHovered ? const Offset(0.18, -0.18) : Offset.zero,
            child: Icon(
              Icons.arrow_outward_rounded,
              size: 18,
              color: colors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
