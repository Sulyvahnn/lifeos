import 'package:material_ui/material_ui.dart';

import '../../../core/theme/lifeos_tokens.dart';

/// Metadata for a selectable Atlas Region icon.
@immutable
class AtlasIconOption {
  const AtlasIconOption({
    required this.key,
    required this.label,
    required this.icon,
  });

  final String key;
  final String label;
  final IconData icon;
}

/// Curated icon registry persisted by `atlas_regions.icon_key`.
const List<AtlasIconOption> atlasIconRegistry = <AtlasIconOption>[
  AtlasIconOption(key: 'explore', label: 'Explore', icon: Icons.explore_outlined),
  AtlasIconOption(key: 'favorite', label: 'Health', icon: Icons.favorite_outline),
  AtlasIconOption(key: 'work', label: 'Craft', icon: Icons.work_outline),
  AtlasIconOption(key: 'menu_book', label: 'Study', icon: Icons.menu_book_outlined),
  AtlasIconOption(key: 'groups', label: 'People', icon: Icons.groups_outlined),
  AtlasIconOption(
    key: 'account_balance',
    label: 'Finance',
    icon: Icons.account_balance_outlined,
  ),
  AtlasIconOption(key: 'brush', label: 'Creative', icon: Icons.brush_outlined),
  AtlasIconOption(key: 'home', label: 'Home', icon: Icons.home_outlined),
  AtlasIconOption(key: 'hiking', label: 'Adventure', icon: Icons.hiking_outlined),
  AtlasIconOption(key: 'spa', label: 'Calm', icon: Icons.spa_outlined),
  AtlasIconOption(key: 'flag', label: 'Mission', icon: Icons.flag_outlined),
  AtlasIconOption(key: 'code', label: 'Build', icon: Icons.code_outlined),
  AtlasIconOption(
    key: 'sports_esports',
    label: 'Gaming',
    icon: Icons.sports_esports_outlined,
  ),
];

/// Resolves a stored `icon_key` string to its [IconData] with safe fallback.
IconData resolveAtlasIcon(String iconKey) {
  for (final option in atlasIconRegistry) {
    if (option.key == iconKey) {
      return option.icon;
    }
  }
  return Icons.explore_outlined;
}

/// Selectable semantic region accent tokens mapped strictly through
/// [LifeOsTokens].
@immutable
class AtlasAccentOption {
  const AtlasAccentOption({
    required this.tokenKey,
    required this.label,
  });

  final String? tokenKey;
  final String label;
}

const List<AtlasAccentOption> atlasAccentOptions = <AtlasAccentOption>[
  AtlasAccentOption(tokenKey: null, label: 'Default'),
  AtlasAccentOption(tokenKey: 'accent', label: 'Terracotta'),
  AtlasAccentOption(tokenKey: 'muted', label: 'Muted'),
];

/// Resolves a stored `atlas_regions.accent_token` strictly against [tokens].
Color resolveRegionAccentColor(String? accentToken, LifeOsTokens tokens) {
  return switch (accentToken) {
    'accent' => tokens.accent,
    'muted' => tokens.inkMuted,
    _ => tokens.inkSecondary,
  };
}
