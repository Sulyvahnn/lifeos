/// No-op web staging reloader used on native platforms and unit tests.
Future<bool> checkAndReloadWebStaging({bool forceReload = false}) async {
  return false;
}
