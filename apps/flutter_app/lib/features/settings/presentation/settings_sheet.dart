import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';

/// Phase 1.1 Settings paper sheet allowing live persisted switching of
/// [ThemeMode] and logical day rollover hour.
class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const SettingsSheet(),
    );
  }

  String _formatHour(int hour) => hour == 0 ? '12:00 AM' : '$hour:00 AM';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final themeMode = ref.watch(themeModeProvider);
    final rolloverHour = ref.watch(dayRolloverHourProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: tokens.space2xl,
              height: tokens.spaceXs,
              decoration: BoxDecoration(
                color: tokens.hairline,
                borderRadius: BorderRadius.circular(tokens.radiusPill),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceLg),
          Text('Settings', style: tokens.sectionTitle),
          SizedBox(height: tokens.spaceXs),
          Text(
            'Preferences persist locally in SQLite.',
            style: tokens.bodySecondary,
          ),
          SizedBox(height: tokens.spaceLg),
          PaperCard(
            subtle: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appearance', style: tokens.cardTitle),
                SizedBox(height: tokens.spaceXs),
                Text(
                  'Follow OS or pin Warm Rag / Warm Charcoal paper.',
                  style: tokens.caption,
                ),
                SizedBox(height: tokens.spaceMd),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.system,
                        label: Text('System'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.light,
                        label: Text('Light'),
                      ),
                      ButtonSegment<ThemeMode>(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                      ),
                    ],
                    selected: <ThemeMode>{themeMode},
                    onSelectionChanged: (selection) {
                      unawaited(
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(selection.first),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          PaperCard(
            subtle: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Logical Day Rollover', style: tokens.cardTitle),
                SizedBox(height: tokens.spaceXs),
                Text(
                  'Late-night entries before this hour attach to the previous day.',
                  style: tokens.caption,
                ),
                SizedBox(height: tokens.spaceMd),
                DropdownButtonFormField<int>(
                  initialValue: rolloverHour,
                  decoration: const InputDecoration(
                    labelText: 'Rollover hour',
                  ),
                  items: [
                    for (var hour = 0; hour <= 6; hour++)
                      DropdownMenuItem<int>(
                        value: hour,
                        child: Text(_formatHour(hour)),
                      ),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    unawaited(
                      ref
                          .read(dayRolloverHourProvider.notifier)
                          .setRolloverHour(value),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
