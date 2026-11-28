import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/theme/app_fonts.dart';
import '../../controllers/portfolio_controller.dart';
import '../../utils/breakpoints.dart';
import '../../utils/cv_platform.dart';
import 'cv_sheet_stack.dart';

/// Opens the CV popup with a soft scale + fade entrance.
Future<void> showCvViewer(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close CV viewer',
    barrierColor: Colors.black.withValues(alpha: 0.72),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const CvViewerDialog();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );

      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.95, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class CvViewerDialog extends GetView<PortfolioController> {
  const CvViewerDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final size = MediaQuery.sizeOf(context);

    final isMobile = size.width < Breakpoints.mobile;
    final isTablet = !isMobile && size.width < Breakpoints.tablet;

    // Near full-screen on phones, roomier margins as the screen grows.
    final horizontalInset = isMobile ? 12.0 : (isTablet ? 32.0 : 56.0);
    final verticalInset = isMobile ? 16.0 : 28.0;

    final dialogWidth =
        (size.width - horizontalInset * 2).clamp(280.0, 1000.0).toDouble();
    final dialogHeight =
        (size.height - verticalInset * 2).clamp(360.0, 1100.0).toDouble();

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          Navigator.of(context).maybePop();
        },
      },
      child: Focus(
        autofocus: true,
        child: Dialog(
          insetPadding: EdgeInsets.symmetric(
            horizontal: horizontalInset,
            vertical: verticalInset,
          ),
          backgroundColor: colors.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: theme.dividerColor.withValues(alpha: 0.5),
            ),
          ),
          child: SizedBox(
            width: dialogWidth,
            height: dialogHeight,
            child: Column(
              children: [
                _CvHeader(compact: isMobile),
                Divider(
                  height: 1,
                  color: theme.dividerColor.withValues(alpha: 0.4),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(isMobile ? 8 : 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: ColoredBox(
                        color: colors.onSurface.withValues(alpha: 0.04),
                        child: const _CvBody(),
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

// ============================================================
// HEADER
// ============================================================

class _CvHeader extends GetView<PortfolioController> {
  final bool compact;

  const _CvHeader({required this.compact});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final iconColor = colors.onSurface.withValues(alpha: 0.75);

    return Padding(
      padding: EdgeInsets.fromLTRB(compact ? 16 : 24, 8, compact ? 4 : 10, 8),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              compact ? 'MY CV' : 'CURRICULUM VITAE',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 2.2,
                color: colors.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ),
          Obx(() {
            if (!controller.cvAvailable.value) {
              return const SizedBox.shrink();
            }

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (compact)
                  IconButton(
                    tooltip: 'Download CV',
                    onPressed: () => downloadCv(
                      controller.cvAssetPath,
                      controller.cvFileName,
                    ),
                    icon: Icon(Icons.download_rounded, color: iconColor),
                  )
                else
                  TextButton.icon(
                    onPressed: () => downloadCv(
                      controller.cvAssetPath,
                      controller.cvFileName,
                    ),
                    icon: Icon(Icons.download_rounded, size: 18, color: iconColor),
                    label: Text(
                      'Download',
                      style: AppFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: iconColor,
                      ),
                    ),
                  ),
                IconButton(
                  tooltip: 'Open in new tab',
                  onPressed: () => openCvInNewTab(controller.cvAssetPath),
                  icon: Icon(Icons.open_in_new_rounded, color: iconColor),
                ),
              ],
            );
          }),
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.of(context).maybePop(),
            icon: Icon(Icons.close_rounded, color: iconColor),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// BODY (loading / coming soon / inline PDF / open-or-download)
// ============================================================

class _CvBody extends GetView<PortfolioController> {
  const _CvBody();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.cvChecked.value) {
        return const Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        );
      }

      if (!controller.cvAvailable.value) {
        return const _CvComingSoon();
      }

      if (supportsInlinePdf) {
        return buildInlinePdfViewer(controller.cvAssetPath);
      }

      return const _CvOpenPanel();
    });
  }
}

/// Shown until the PDF is added to assets/cv/.
class _CvComingSoon extends GetView<PortfolioController> {
  const _CvComingSoon();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return _CenteredScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CvSheetStack(size: 76, fanned: true),
          const SizedBox(height: 24),
          Text(
            'CV COMING SOON',
            textAlign: TextAlign.center,
            style: AppFonts.oswald(
              fontSize: 30,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.4,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'I am putting the finishing touches on it. '
            'In the meantime, feel free to reach out and I will '
            'happily share my professional work directly.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14.5,
              height: 1.65,
              color: colors.onSurface.withValues(alpha: 0.68),
            ),
          ),
          const SizedBox(height: 22),
          _PanelButton(
            icon: Icons.mail_outline_rounded,
            label: 'Email me',
            filled: true,
            onPressed: () => launchUrl(
              Uri(scheme: 'mailto', path: controller.email),
            ),
          ),
        ],
      ),
    );
  }
}

/// Phones and tablets: mobile browsers cannot embed PDFs reliably, so we
/// hand the file to the browser's own viewer instead of showing a blank box.
class _CvOpenPanel extends GetView<PortfolioController> {
  const _CvOpenPanel();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return _CenteredScroll(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CvSheetStack(size: 76, fanned: true),
          const SizedBox(height: 24),
          Text(
            'READ MY CV',
            textAlign: TextAlign.center,
            style: AppFonts.oswald(
              fontSize: 30,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.4,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Phones open PDFs best in their own viewer. '
            'Pick whichever is easier for you.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14.5,
              height: 1.65,
              color: colors.onSurface.withValues(alpha: 0.68),
            ),
          ),
          const SizedBox(height: 22),
          _PanelButton(
            icon: Icons.open_in_new_rounded,
            label: 'Open CV',
            filled: true,
            onPressed: () => openCvInNewTab(controller.cvAssetPath),
          ),
          const SizedBox(height: 10),
          _PanelButton(
            icon: Icons.download_rounded,
            label: 'Download PDF',
            filled: false,
            onPressed: () => downloadCv(
              controller.cvAssetPath,
              controller.cvFileName,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// SHARED PIECES
// ============================================================

/// Centers its child, but scrolls instead of overflowing on very short
/// screens (for example a phone in landscape).
class _CenteredScroll extends StatelessWidget {
  final Widget child;

  const _CenteredScroll({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0.0, constraints.maxHeight - 48),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PanelButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onPressed;

  const _PanelButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    const padding = EdgeInsets.symmetric(horizontal: 22, vertical: 16);
    final textStyle = AppFonts.inter(
      fontSize: 14,
      fontWeight: FontWeight.w700,
    );

    return SizedBox(
      width: double.infinity,
      child: filled
          ? FilledButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                padding: padding,
                shape: shape,
                textStyle: textStyle,
              ),
            )
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon, size: 18),
              label: Text(label),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.onSurface,
                side: BorderSide(
                  color: colors.onSurface.withValues(alpha: 0.2),
                ),
                padding: padding,
                shape: shape,
                textStyle: textStyle,
              ),
            ),
    );
  }
}
