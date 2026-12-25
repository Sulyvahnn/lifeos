import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/widgets/paper_card.dart';
import '../../../core/photos/photo_link_provider.dart';
import '../../../core/theme/lifeos_tokens.dart';
import '../../../core/updates/web_update_reloader.dart';
import '../../atlas/application/atlas_providers.dart';
import '../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../journal/application/journal_providers.dart';
import '../../log_nodes/application/log_node_providers.dart';
import '../../log_nodes/presentation/pages/schema_studio_page.dart';
import '../../plan/application/plan_providers.dart';
import '../application/app_update_controller.dart';
import '../application/premade_profile_controller.dart';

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
            PaperCard(
              subtle: true,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('On This Day Echoes', style: tokens.cardTitle),
                subtitle: Text(
                  'Surface prior-year journal entries, logs, and completed '
                  'milestones sharing the same month and day.',
                  style: tokens.caption,
                ),
                value: ref.watch(onThisDayEnabledProvider),
                onChanged: (value) {
                  unawaited(
                    ref
                        .read(onThisDayEnabledProvider.notifier)
                        .setEnabled(value),
                  );
                },
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            const _RemindersAndRhythmCard(),
            SizedBox(height: tokens.spaceMd),
            const _PhotosSettingsCard(),
            SizedBox(height: tokens.spaceMd),
            const _SchemaStudioCard(),
            SizedBox(height: tokens.spaceMd),
            const _BasicProfileFillCard(),
            SizedBox(height: tokens.spaceMd),
            const _AppUpdatesCard(),
          ],
        ),
      ),
    );
  }
}

class _RemindersAndRhythmCard extends ConsumerStatefulWidget {
  const _RemindersAndRhythmCard();

  @override
  ConsumerState<_RemindersAndRhythmCard> createState() =>
      _RemindersAndRhythmCardState();
}

class _RemindersAndRhythmCardState
    extends ConsumerState<_RemindersAndRhythmCard> {
  bool? _hasNotifPermission;
  bool? _canExactAlarms;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshPermissionStatus());
  }

  Future<void> _refreshPermissionStatus() async {
    final platform = ref.read(notificationPlatformProvider);
    if (!platform.isSupported) {
      return;
    }
    final notif = await platform.hasNotificationPermission();
    final exact = await platform.canScheduleExactAlarms();
    if (!mounted) {
      return;
    }
    setState(() {
      _hasNotifPermission = notif;
      _canExactAlarms = exact;
    });
  }

  String _formatTime(int hour, int minute) {
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    final suffix = hour >= 12 ? 'PM' : 'AM';
    return '$h12:$mm $suffix';
  }

  Future<void> _pickTime({
    required int hour,
    required int minute,
    required ValueChanged<TimeOfDay> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null && mounted) {
      onSelected(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final config = ref.watch(dailyRhythmConfigProvider);
    final platform = ref.watch(notificationPlatformProvider);
    final scheduledCount =
        ref.watch(activeNotificationStatesStreamProvider).value?.length ?? 0;

    return PaperCard(
      subtle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Reminders & Daily Rhythm', style: tokens.cardTitle),
              ),
              AtlasBadge(
                label: '$scheduledCount scheduled',
                muted: true,
              ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          Text(
            platform.isSupported
                ? 'Exact local Android alarms for tasks, appointments, and optional rhythm nudges.'
                : 'Preferences sync across builds. Exact local alarms trigger on Android.',
            style: tokens.caption,
          ),
          SizedBox(height: tokens.spaceSm),
          SwitchListTile(
            key: const Key('settings_morning_nudge_switch'),
            contentPadding: EdgeInsets.zero,
            title: Text('Morning Check-In', style: tokens.body),
            subtitle: Text(
              _formatTime(config.morningHour, config.morningMinute),
              style: tokens.mono,
            ),
            value: config.morningEnabled,
            onChanged: (value) => unawaited(
              ref
                  .read(dailyRhythmConfigProvider.notifier)
                  .updateConfig(config.copyWith(morningEnabled: value)),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => unawaited(
                _pickTime(
                  hour: config.morningHour,
                  minute: config.morningMinute,
                  onSelected: (time) => unawaited(
                    ref.read(dailyRhythmConfigProvider.notifier).updateConfig(
                          config.copyWith(
                            morningHour: time.hour,
                            morningMinute: time.minute,
                          ),
                        ),
                  ),
                ),
              ),
              icon: const Icon(Icons.wb_sunny_outlined, size: 16),
              label: Text(
                'Morning time · ${_formatTime(config.morningHour, config.morningMinute)}',
              ),
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          SwitchListTile(
            key: const Key('settings_evening_nudge_switch'),
            contentPadding: EdgeInsets.zero,
            title: Text('Evening Journal Nudge', style: tokens.body),
            subtitle: Text(
              _formatTime(config.eveningHour, config.eveningMinute),
              style: tokens.mono,
            ),
            value: config.eveningEnabled,
            onChanged: (value) => unawaited(
              ref
                  .read(dailyRhythmConfigProvider.notifier)
                  .updateConfig(config.copyWith(eveningEnabled: value)),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => unawaited(
                _pickTime(
                  hour: config.eveningHour,
                  minute: config.eveningMinute,
                  onSelected: (time) => unawaited(
                    ref.read(dailyRhythmConfigProvider.notifier).updateConfig(
                          config.copyWith(
                            eveningHour: time.hour,
                            eveningMinute: time.minute,
                          ),
                        ),
                  ),
                ),
              ),
              icon: const Icon(Icons.nightlight_outlined, size: 16),
              label: Text(
                'Evening time · ${_formatTime(config.eveningHour, config.eveningMinute)}',
              ),
            ),
          ),
          if (platform.isSupported) ...[
            SizedBox(height: tokens.spaceMd),
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceXs,
              children: [
                if (_hasNotifPermission == false)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => unawaited(() async {
                      await platform.requestNotificationPermission();
                      await _refreshPermissionStatus();
                    }()),
                    icon: const Icon(Icons.notifications_active_outlined, size: 16),
                    label: const Text('Allow Notifications'),
                  )
                else if (_hasNotifPermission == true)
                  const AtlasBadge(
                    label: 'Notifications allowed',
                    icon: Icons.check_circle_outline,
                    muted: true,
                  ),
                if (_canExactAlarms == false)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                    ),
                    onPressed: () => unawaited(() async {
                      await platform.openExactAlarmSettings();
                      await _refreshPermissionStatus();
                    }()),
                    icon: const Icon(Icons.alarm_outlined, size: 16),
                    label: const Text('Allow Exact Alarms'),
                  )
                else if (_canExactAlarms == true)
                  const AtlasBadge(
                    label: 'Exact alarms ready',
                    icon: Icons.alarm_on_outlined,
                    muted: true,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotosSettingsCard extends ConsumerWidget {
  const _PhotosSettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final providerKind = ref.watch(photoProviderKindProvider);
    final template = ref.watch(googlePhotosDateTemplateProvider);
    final supportsDevice =
        ref.watch(photoPlatformProvider).supportsDeviceMediaStore;

    return PaperCard(
      subtle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Photos', style: tokens.cardTitle),
          SizedBox(height: tokens.spaceXs),
          Text(
            'Zero-storage date links open photos externally or read Android '
            'MediaStore transiently without copying media.',
            style: tokens.caption,
          ),
          if (supportsDevice) ...[
            SizedBox(height: tokens.spaceMd),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<PhotoProviderKind>(
                segments: const [
                  ButtonSegment<PhotoProviderKind>(
                    value: PhotoProviderKind.googlePhotos,
                    label: Text('Google Photos'),
                  ),
                  ButtonSegment<PhotoProviderKind>(
                    value: PhotoProviderKind.androidMediaStore,
                    label: Text('Device Gallery'),
                  ),
                ],
                selected: <PhotoProviderKind>{providerKind},
                onSelectionChanged: (selection) => unawaited(
                  ref
                      .read(photoProviderKindProvider.notifier)
                      .setKind(selection.first),
                ),
              ),
            ),
          ],
          SizedBox(height: tokens.spaceMd),
          DropdownButtonFormField<String>(
            key: const Key('settings_photo_template_dropdown'),
            initialValue: kGooglePhotosDateTemplates.contains(template)
                ? template
                : kDefaultGooglePhotosDateTemplate,
            decoration: const InputDecoration(
              labelText: 'Google Photos date format',
            ),
            items: [
              for (final pattern in kGooglePhotosDateTemplates)
                DropdownMenuItem<String>(
                  value: pattern,
                  child: Text(pattern),
                ),
            ],
            onChanged: (value) {
              if (value == null) {
                return;
              }
              unawaited(
                ref
                    .read(googlePhotosDateTemplateProvider.notifier)
                    .setTemplate(value),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SchemaStudioCard extends ConsumerWidget {
  const _SchemaStudioCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final activeCount =
        ref.watch(activeLogSchemaBundlesProvider).value?.length ?? 0;

    return PaperCard(
      subtle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Schema Studio', style: tokens.cardTitle),
              ),
              AtlasBadge(
                label: '$activeCount active',
                muted: true,
              ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          Text(
            'Create custom Log Nodes, reorder Quick-Add pins, toggle Repeat Last '
            'prefill, and edit versioned fields safely.',
            style: tokens.caption,
          ),
          SizedBox(height: tokens.spaceMd),
          OutlinedButton.icon(
            onPressed: () => unawaited(SchemaStudioPage.push(context)),
            icon: const Icon(Icons.tune_outlined),
            label: const Text('Open Schema Studio'),
          ),
        ],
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
            Row(
              children: [
                Expanded(
                  child: Text('Web Staging Preview', style: tokens.cardTitle),
                ),
                if (kWebStagingBuildLabel.isNotEmpty)
                  Text(kWebStagingBuildLabel, style: tokens.mono),
              ],
            ),
            SizedBox(height: tokens.spaceXs),
            Text(
              'Running in Web Preview. Tap below to clear cached web assets '
              'and load the newest staging build without touching local data.',
              style: tokens.bodySecondary,
            ),
            SizedBox(height: tokens.spaceMd),
            OutlinedButton.icon(
              onPressed: () => unawaited(
                ref.read(webStagingReloaderProvider)(forceReload: true),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Reload Latest Build'),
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

class _BasicProfileFillCard extends ConsumerWidget {
  const _BasicProfileFillCard();

  Future<void> _confirmAndClear(BuildContext context, WidgetRef ref) async {
    final tokens = context.tokens;
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear premade profile?'),
        content: Text(
          'Removes Owen Mercer’s seeded regions, goals, milestones, chapters, '
          'logs, journals, tasks, saved views, and profile details. Any separate '
          'data you created stays untouched.',
          style: tokens.bodySecondary,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    final result = await ref.read(premadeProfileControllerProvider.notifier).clear();
    if (result != null) {
      final preservedNote = (result.preservedRegions > 0 || result.preservedSchemas > 0)
          ? ' Preserved shared user data.'
          : '';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Cleared premade profile (${result.removedEntities} items removed).$preservedNote',
            ),
          ),
        );
    }
  }

  Future<void> _fillOrUpdate(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final status =
        await ref.read(premadeProfileControllerProvider.notifier).fillOrUpdate();
    if (status != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Loaded Owen Mercer premade profile (v${status.installedVersion}, '
              '${status.totalEntities} items).',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final state = ref.watch(premadeProfileControllerProvider);
    final status = state.status;

    return PaperCard(
      subtle: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Basic Profile Fill', style: tokens.cardTitle),
              ),
              if (status.isLoaded)
                AtlasBadge(
                  label: status.needsUpdate
                      ? 'Update v${status.latestVersion}'
                      : 'Loaded · v${status.installedVersion}',
                  highlighted: status.needsUpdate,
                ),
            ],
          ),
          SizedBox(height: tokens.spaceXs),
          Text(
            'Populate a premade life for Owen Mercer (35, wayfinding consultant, '
            'married to Maya, dad to Leo) spanning Family, Career, Fitness, '
            'Finances, and Gaming. Updated as new features ship.',
            style: tokens.caption,
          ),
          if (state.errorMessage != null) ...[
            SizedBox(height: tokens.spaceSm),
            Text(
              state.errorMessage!,
              style: tokens.caption.copyWith(color: tokens.accent),
            ),
          ],
          SizedBox(height: tokens.spaceMd),
          if (state.isBusy)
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
                Text('Updating premade profile…', style: tokens.bodySecondary),
              ],
            )
          else if (!status.isLoaded)
            FilledButton.icon(
              onPressed: () => unawaited(_fillOrUpdate(context, ref)),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Fill Basic Profile'),
            )
          else
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceSm,
              children: [
                if (status.needsUpdate)
                  FilledButton.icon(
                    onPressed: () => unawaited(_fillOrUpdate(context, ref)),
                    icon: const Icon(Icons.system_update_alt_outlined),
                    label: const Text('Update Premade Profile'),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () => unawaited(_fillOrUpdate(context, ref)),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh Premade Profile'),
                  ),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_confirmAndClear(context, ref)),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Clear Premade Profile'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

