export 'web_update_reloader_stub.dart'
    if (dart.library.js_interop) 'web_update_reloader_web.dart';

/// Optional build label compiled into GitHub Pages staging web builds
/// (`--dart-define=LIFEOS_WEB_BUILD_LABEL=build.42 · a3ad79d`).
const String kWebStagingBuildLabel = String.fromEnvironment(
  'LIFEOS_WEB_BUILD_LABEL',
);
