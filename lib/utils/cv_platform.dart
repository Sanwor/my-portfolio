// Platform bridge for the CV viewer.
//
// The embedded PDF viewer uses browser-only APIs (iframe, anchor download),
// so they live behind a conditional export. Non-web targets (Android/iOS
// debug runs, `flutter test`) get harmless no-op versions and still compile.
export 'cv_platform_stub.dart'
    if (dart.library.js_interop) 'cv_platform_web.dart';
