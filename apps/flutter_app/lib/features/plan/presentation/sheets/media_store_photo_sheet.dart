import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/widgets/paper_card.dart';
import '../../../../core/photos/photo_link_provider.dart';
import '../../../../core/photos/photo_platform.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../../../core/time/logical_date.dart';
import '../../../atlas/presentation/widgets/atlas_progress_bar.dart';
import '../../application/plan_providers.dart';

/// Opens the configured zero-storage photo provider for [date].
///
/// For Google Photos, opens an external date search link (falling back to a
/// copyable SnackBar when launching is unavailable). For Android MediaStore,
/// shows the transient read-only [MediaStorePhotoSheet].
Future<void> openPhotosForDate(
  BuildContext context,
  WidgetRef ref,
  LogicalDate date,
) async {
  final provider = ref.read(activePhotoLinkProvider);
  final result = await provider.openPhotosForDate(date);
  if (!context.mounted) {
    return;
  }
  if (provider.kind == PhotoProviderKind.androidMediaStore) {
    await MediaStorePhotoSheet.show(
      context,
      date: date,
      initialResult: result,
    );
    return;
  }

  final messenger = ScaffoldMessenger.of(context);
  final uri = result.openedUri;
  if (result.launchedExternally) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Opened Google Photos for ${date.toIsoString()}.'),
        ),
      );
    return;
  }

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          result.message ?? 'Could not open Google Photos automatically.',
        ),
        action: uri == null
            ? null
            : SnackBarAction(
                label: 'Copy link',
                onPressed: () {
                  unawaited(Clipboard.setData(ClipboardData(text: uri.toString())));
                },
              ),
      ),
    );
}

/// Transient read-only Android MediaStore gallery modal for a single logical
/// day. No photos or paths are cached, copied, or stored in SQLite.
class MediaStorePhotoSheet extends ConsumerStatefulWidget {
  const MediaStorePhotoSheet({
    super.key,
    required this.date,
    required this.initialResult,
  });

  final LogicalDate date;
  final PhotoDateQueryResult initialResult;

  static Future<void> show(
    BuildContext context, {
    required LogicalDate date,
    required PhotoDateQueryResult initialResult,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => MediaStorePhotoSheet(
        date: date,
        initialResult: initialResult,
      ),
    );
  }

  @override
  ConsumerState<MediaStorePhotoSheet> createState() =>
      _MediaStorePhotoSheetState();
}

class _MediaStorePhotoSheetState extends ConsumerState<MediaStorePhotoSheet> {
  late PhotoDateQueryResult _result;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _result = widget.initialResult;
  }

  Future<void> _requestPermissionAndReload() async {
    setState(() => _loading = true);
    final platform = ref.read(photoPlatformProvider);
    final granted = await platform.requestPhotoPermission();
    if (!mounted) {
      return;
    }
    if (!granted) {
      setState(() => _loading = false);
      return;
    }
    final next =
        await ref.read(activePhotoLinkProvider).openPhotosForDate(widget.date);
    if (!mounted) {
      return;
    }
    setState(() {
      _result = next;
      _loading = false;
    });
  }

  Future<void> _openGooglePhotosFallback() async {
    final fallback = GooglePhotosLinkProvider(
      dateTemplate: ref.read(googlePhotosDateTemplateProvider),
      platform: ref.read(photoPlatformProvider),
    );
    final result = await fallback.openPhotosForDate(widget.date);
    if (!mounted) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final uri = result.openedUri;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result.launchedExternally
                ? 'Opened Google Photos for ${widget.date.toIsoString()}.'
                : (result.message ?? 'Could not open Google Photos.'),
          ),
          action: !result.launchedExternally && uri != null
              ? SnackBarAction(
                  label: 'Copy link',
                  onPressed: () {
                    unawaited(
                      Clipboard.setData(ClipboardData(text: uri.toString())),
                    );
                  },
                )
              : null,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final platform = ref.read(photoPlatformProvider);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          tokens.spaceLg,
          tokens.spaceMd,
          tokens.spaceLg,
          tokens.spaceLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceMd),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Photos on this day', style: tokens.sectionTitle),
                      Text(widget.date.toIsoString(), style: tokens.mono),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: tokens.inkSecondary),
                ),
              ],
            ),
            SizedBox(height: tokens.spaceMd),
            Flexible(
              child: _buildBody(tokens, platform),
            ),
            SizedBox(height: tokens.spaceMd),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => unawaited(_openGooglePhotosFallback()),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Open in Google Photos'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(LifeOsTokens tokens, PhotoPlatformBridge platform) {
    if (_loading) {
      return SizedBox(
        height: 160,
        child: Center(
          child: CircularProgressIndicator(color: tokens.accent),
        ),
      );
    }

    if (_result.permissionRequired) {
      return PaperCard(
        subtle: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _result.message ??
                  'Allow photo access to browse images from this date without copying any files.',
              style: tokens.bodySecondary,
            ),
            SizedBox(height: tokens.spaceMd),
            FilledButton.icon(
              onPressed: () => unawaited(_requestPermissionAndReload()),
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Allow Photo Access'),
            ),
          ],
        ),
      );
    }

    final photos = _result.devicePhotos;
    if (photos.isEmpty) {
      return PaperCard(
        subtle: true,
        child: Text(
          _result.message ??
              'No device photos found for ${widget.date.toIsoString()}.',
          style: tokens.bodySecondary,
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: tokens.spaceXs,
        crossAxisSpacing: tokens.spaceXs,
      ),
      itemCount: photos.length,
      itemBuilder: (context, index) {
        final item = photos[index];
        return InkWell(
          borderRadius: BorderRadius.circular(tokens.radiusSm),
          onTap: () => unawaited(platform.openContentUri(item.contentUri)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(tokens.radiusSm),
            child: DecoratedBox(
              decoration: BoxDecoration(color: tokens.surfaceSubtle),
              child: item.thumbnailBytes != null
                  ? Image.memory(
                      item.thumbnailBytes!,
                      fit: BoxFit.cover,
                    )
                  : Center(
                      child: Icon(
                        Icons.image_outlined,
                        color: tokens.inkMuted,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
