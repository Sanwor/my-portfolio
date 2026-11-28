import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

/// Desktop browsers (Chrome, Edge, Firefox, Safari) render PDFs inline inside
/// an iframe with their own toolbar: zoom, search, print, download.
///
/// Mobile browsers do not. Android Chrome ignores PDFs in iframes and iOS
/// Safari shows only the first page, so on phones/tablets we show an
/// "Open / Download" panel instead of a broken viewer.
bool get supportsInlinePdf {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
    case TargetPlatform.iOS:
    case TargetPlatform.fuchsia:
      return false;
    case TargetPlatform.windows:
    case TargetPlatform.macOS:
    case TargetPlatform.linux:
      return true;
  }
}

/// Resolves a bundled asset to its served URL. This respects `<base href>`,
/// so it also works when the site is hosted under a sub-path
/// (e.g. https://user.github.io/my_portfolio/).
String _assetUrl(String assetPath) => ui_web.assetManager.getAssetUrl(assetPath);

final Set<String> _registeredViews = <String>{};

Widget buildInlinePdfViewer(String assetPath) {
  final viewType = 'cv-pdf-viewer-$assetPath';

  if (_registeredViews.add(viewType)) {
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..src = '${_assetUrl(assetPath)}#view=FitH&navpanes=0'
        ..title = 'Curriculum vitae (PDF)'
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
      return iframe;
    });
  }

  return HtmlElementView(viewType: viewType);
}

void openCvInNewTab(String assetPath) {
  web.window.open(_assetUrl(assetPath), '_blank');
}

void downloadCv(String assetPath, String fileName) {
  final anchor = web.HTMLAnchorElement()
    ..href = _assetUrl(assetPath)
    ..download = fileName
    ..style.display = 'none';

  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}
