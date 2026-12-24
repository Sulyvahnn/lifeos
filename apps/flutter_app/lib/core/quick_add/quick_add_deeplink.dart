import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Parsed deep-link route targeting either the Quick-Add sheet or a specific
/// Log Node schema editor.
@immutable
class QuickAddRoute {
  const QuickAddRoute({this.schemaSlug});

  final String? schemaSlug;

  /// Parses `lifeos://quick-add`, `lifeos://quick-add?schema=<slug>`, and
  /// web PWA shortcut query parameters (`?quick_add=1` or `?quick_add=<slug>`).
  static QuickAddRoute? tryParse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null) {
      return null;
    }

    if (uri.scheme == 'lifeos' && uri.host == 'quick-add') {
      final rawSlug = uri.queryParameters['schema']?.trim().toLowerCase();
      final slug = (rawSlug == null || rawSlug.isEmpty) ? null : rawSlug;
      return QuickAddRoute(schemaSlug: slug);
    }

    final quickAddParam = uri.queryParameters['quick_add']?.trim().toLowerCase();
    if (quickAddParam != null && quickAddParam.isNotEmpty) {
      if (quickAddParam == '1' || quickAddParam == 'true') {
        return const QuickAddRoute();
      }
      return QuickAddRoute(schemaSlug: quickAddParam);
    }

    return null;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuickAddRoute && other.schemaSlug == schemaSlug;

  @override
  int get hashCode => schemaSlug.hashCode;

  @override
  String toString() =>
      schemaSlug == null ? 'QuickAddRoute()' : 'QuickAddRoute($schemaSlug)';
}

/// Cross-platform bridge delivering `lifeos://quick-add` deep links from the
/// Android Home-Screen Widget and Web PWA shortcuts cleanly into [LifeOsShell].
class QuickAddDeepLinkBridge {
  QuickAddDeepLinkBridge({MethodChannel? channel})
      : _channel = channel ??
            const MethodChannel('dev.lifeos.lifeos_app/quick_add_deeplink');

  final MethodChannel _channel;
  bool _webInitialConsumed = false;

  /// Registers a callback for deep links delivered while the app is already
  /// running (`onNewIntent` on Android).
  void listen(void Function(QuickAddRoute route) onRoute) {
    if (kIsWeb) {
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onQuickAddUri') {
        final raw = call.arguments;
        if (raw is String) {
          final route = QuickAddRoute.tryParse(raw);
          if (route != null) {
            onRoute(route);
          }
        }
      }
    });
  }

  /// Disposes the method channel handler.
  void dispose() {
    if (kIsWeb) {
      return;
    }
    _channel.setMethodCallHandler(null);
  }

  /// Returns and clears any initial Quick-Add URI that cold-launched the app.
  Future<QuickAddRoute?> consumeInitialRoute() async {
    if (kIsWeb) {
      if (_webInitialConsumed) {
        return null;
      }
      _webInitialConsumed = true;
      return QuickAddRoute.tryParse(Uri.base.toString());
    }
    try {
      final raw = await _channel.invokeMethod<String>('consumeInitialUri');
      if (raw == null || raw.isEmpty) {
        return null;
      }
      return QuickAddRoute.tryParse(raw);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
