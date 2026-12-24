import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../atlas/application/atlas_providers.dart';
import '../application/app_update_controller.dart';

/// Phase 1.1 Settings paper sheet allowing live persisted switching of
/// [ThemeMode], logical day rollover hour, and in-app GitHub Release updates.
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

    return SingleChildScrollView(
      child: Padding(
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
            SizedBox(height: tokens.spaceMd),
            PaperCard(
              subtle: true,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Atlas Drift Indicators', style: tokens.cardTitle),
                subtitle: Text(
                  'Show a quiet "Untouched Xd" note on active goals with no '
                  'recent activity for 14+ days.',
                  style: tokens.caption,
                ),
                value: ref.watch(atlasDriftEnabledProvider),
                onChanged: (value) {
                  unawaited(
                    ref
                        .read(atlasDriftEnabledProvider.notifier)
                        .setEnabled(value),
                  );
                },
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            const _AppUpdatesCard(),
          ],
        ),
      ),
    );
  }
}

class _AppUpdatesCard extends ConsumerWidget {
  const _AppUpdatesCard();

  String _formatMegabytes(int bytes) {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final isSupported = ref.watch(appUpdaterProvider).isSupported;

    if (!isSupported) {
      return PaperCard(
        subtle: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Web Staging Preview', style: tokens.cardTitle),
            SizedBox(height: tokens.spaceXs),
            Text(
              'Running in Web Preview. Refresh or reopen from your home screen '
              'to pick up the newest staging build.',
              style: tokens.bodySecondary,
            ),
          ],
        ),
      );
    }

    final state = ref.watch(appUpdateProvider);
    final controller = ref.read(appUpdateProvider.notifier);
    final installed = state.installedVersion;
    final release = state.latestRelease;

    return PaperCard(
      subtle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('App Updates', style: tokens.cardTitle),
              ),
              if (installed != null)
                Text(installed.toDisplayString(), style: tokens.mono),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          Text(
            'Checks the latest public GitHub release and verifies SHA-256.',
            style: tokens.caption,
          ),
          SizedBox(height: tokens.spaceMd),
          ...switch (state.status) {
            AppUpdateStatus.idle => [
                OutlinedButton.icon(
                  onPressed: () => unawaited(controller.checkForUpdates()),
                  icon: const Icon(Icons.system_update_outlined),
                  label: const Text('Check for Updates'),
                ),
              ],
            AppUpdateStatus.checking => [
                Row(
                  children: [
                    SizedBox(
                      width: tokens.spaceLg,
                      height: tokens.spaceLg,
                      child: CircularProgressIndicator(
                        strokeWidth: tokens.borderWidth * 2,
                        color: tokens.accent,
                      ),
                    ),
                    SizedBox(width: tokens.spaceMd),
                    Text('Checking GitHub Releases…', style: tokens.bodySecondary),
                  ],
                ),
              ],
            AppUpdateStatus.upToDate => [
                Text(
                  release == null
                      ? 'You are on the latest version.'
                      : 'Up to date (${release.version.toDisplayString()}).',
                  style: tokens.bodySecondary,
                ),
                SizedBox(height: tokens.spaceSm),
                OutlinedButton.icon(
                  onPressed: () => unawaited(controller.checkForUpdates()),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Check Again'),
                ),
              ],
            AppUpdateStatus.updateAvailable => [
                if (release != null) ...[
                  Text(
                    'Update available: ${release.title}',
                    style: tokens.body,
                  ),
                  if (release.assetSizeBytes > 0) ...[
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      'APK size: ${_formatMegabytes(release.assetSizeBytes)}',
                      style: tokens.caption,
                    ),
                  ],
                  if (release.notes.isNotEmpty) ...[
                    SizedBox(height: tokens.spaceSm),
                    Text(
                      release.notes,
                      style: tokens.bodySecondary,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  SizedBox(height: tokens.spaceMd),
                ],
                Wrap(
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceSm,
                  children: [
                    FilledButton.icon(
                      onPressed: () =>
                          unawaited(controller.downloadAndInstall()),
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Download & Install'),
                    ),
                    OutlinedButton(
                      onPressed: () => unawaited(controller.checkForUpdates()),
                      child: const Text('Recheck'),
                    ),
                  ],
                ),
              ],
            AppUpdateStatus.downloading => [
                LinearProgressIndicator(
                  value: state.downloadProgress,
                  color: tokens.accent,
                  backgroundColor: tokens.hairline,
                ),
                SizedBox(height: tokens.spaceSm),
                Text(
                  state.totalBytes > 0
                      ? 'Downloading ${_formatMegabytes(state.downloadedBytes)} / ${_formatMegabytes(state.totalBytes)}…'
                      : 'Downloading ${_formatMegabytes(state.downloadedBytes)}…',
                  style: tokens.caption,
                ),
              ],
            AppUpdateStatus.permissionNeeded => [
                Text(
                  "Enable 'Install unknown apps' for LifeOS in Android settings, "
                  'then return here and tap Install Update.',
                  style: tokens.bodySecondary,
                ),
                SizedBox(height: tokens.spaceMd),
                FilledButton.icon(
                  onPressed: () => unawaited(controller.downloadAndInstall()),
                  icon: const Icon(Icons.install_mobile_outlined),
                  label: const Text('Install Update'),
                ),
              ],
            AppUpdateStatus.readyToInstall => [
                Text(
                  'Installer opened. Confirm the update prompt to finish installing.',
                  style: tokens.bodySecondary,
                ),
                SizedBox(height: tokens.spaceMd),
                Wrap(
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceSm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () =>
                          unawaited(controller.downloadAndInstall()),
                      icon: const Icon(Icons.install_mobile_outlined),
                      label: const Text('Install Again'),
                    ),
                    OutlinedButton(
                      onPressed: () => unawaited(controller.checkForUpdates()),
                      child: const Text('Check Again'),
                    ),
                  ],
                ),
              ],
            AppUpdateStatus.error => [
                Text(
                  state.errorMessage ?? 'Could not check for updates.',
                  style: tokens.bodySecondary,
                ),
                SizedBox(height: tokens.spaceSm),
                OutlinedButton.icon(
                  onPressed: () => unawaited(controller.checkForUpdates()),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
          },
        ],
      ),
    );
  }
}
