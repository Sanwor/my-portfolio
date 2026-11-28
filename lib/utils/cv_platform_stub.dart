import 'package:flutter/widgets.dart';

/// Non-web targets cannot embed the browser PDF viewer.
bool get supportsInlinePdf => false;

Widget buildInlinePdfViewer(String assetPath) => const SizedBox.shrink();

void openCvInNewTab(String assetPath) {
  debugPrint('openCvInNewTab is only available on web.');
}

void downloadCv(String assetPath, String fileName) {
  debugPrint('downloadCv is only available on web.');
}
