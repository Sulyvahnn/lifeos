import 'package:material_ui/material_ui.dart';

import 'settings_page.dart';

export 'settings_page.dart';

/// Backward-compatible launcher forwarding to the full-page [SettingsPage].
abstract final class SettingsSheet {
  static Future<void> show(BuildContext context) {
    return SettingsPage.push(context);
  }
}
