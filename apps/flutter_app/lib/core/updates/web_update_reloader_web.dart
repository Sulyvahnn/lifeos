import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// Calls the cache-busting reload hook defined in `web/index.html` to clear
/// legacy service worker caches and load the newest deployed staging build.
Future<bool> checkAndReloadWebStaging({bool forceReload = false}) async {
  const hookName = '__lifeosCheckAndReloadWebUpdate';
  if (!globalContext.hasProperty(hookName.toJS).toDart) {
    return false;
  }
  final result = globalContext.callMethod<JSPromise<JSBoolean>>(
    hookName.toJS,
    forceReload.toJS,
  );
  return (await result.toDart).toDart;
}
