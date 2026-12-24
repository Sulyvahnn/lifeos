import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/theme/lifeos_tokens.dart';
import '../../application/atlas_providers.dart';
import '../../domain/atlas_icons.dart';
import '../widgets/atlas_progress_bar.dart';

/// Modal bottom sheet for creating or editing an Atlas Region.
class RegionEditorSheet extends ConsumerStatefulWidget {
  const RegionEditorSheet({
    super.key,
    this.existing,
  });

  final AtlasRegion? existing;

  static Future<AtlasRegion?> show(
    BuildContext context, {
    AtlasRegion? existing,
  }) {
    return showModalBottomSheet<AtlasRegion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => RegionEditorSheet(existing: existing),
    );
  }

  @override
  ConsumerState<RegionEditorSheet> createState() => _RegionEditorSheetState();
}

class _RegionEditorSheetState extends ConsumerState<RegionEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late String _iconKey;
  String? _accentToken;
  bool _saving = false;
  String? _errorText;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.existing?.description ?? '');
    _iconKey = widget.existing?.iconKey ?? 'explore';
    _accentToken = widget.existing?.accentToken;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _saving = true;
      _errorText = null;
    });

    final repo = ref.read(atlasRepositoryProvider);
    try {
      AtlasRegion? created;
      if (_isEditing) {
        await repo.updateRegion(
          id: widget.existing!.id,
          name: _nameController.text,
          description: _descriptionController.text,
          iconKey: _iconKey,
          accentToken: _accentToken,
        );
      } else {
        created = await repo.createRegion(
          name: _nameController.text,
          description: _descriptionController.text,
          iconKey: _iconKey,
          accentToken: _accentToken,
        );
      }
      if (mounted) {
        Navigator.of(context).pop(created ?? widget.existing);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = error.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceXl + viewInsets.bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AtlasSheetHandle(),
            SizedBox(height: tokens.spaceLg),
            Text(
              _isEditing ? 'Edit Region' : 'New Region',
              style: tokens.sectionTitle,
            ),
            SizedBox(height: tokens.spaceXs),
            Text(
              'Group related goals under a calm, durable life area.',
              style: tokens.bodySecondary,
            ),
            SizedBox(height: tokens.spaceLg),
            TextFormField(
              controller: _nameController,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Health, Craft, Family',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a region name.';
                }
                return null;
              },
            ),
            SizedBox(height: tokens.spaceMd),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'What matters most in this region?',
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            Text('Icon', style: tokens.label),
            SizedBox(height: tokens.spaceSm),
            Wrap(
              spacing: tokens.spaceSm,
              runSpacing: tokens.spaceSm,
              children: [
                for (final option in atlasIconRegistry)
                  ChoiceChip(
                    label: Text(option.label),
                    avatar: Icon(
                      option.icon,
                      size: 16,
                      color: _iconKey == option.key
                          ? tokens.accent
                          : tokens.inkSecondary,
                    ),
                    selected: _iconKey == option.key,
                    onSelected: (_) => setState(() => _iconKey = option.key),
                  ),
              ],
            ),
            SizedBox(height: tokens.spaceLg),
            Text('Accent tint', style: tokens.label),
            SizedBox(height: tokens.spaceSm),
            Wrap(
              spacing: tokens.spaceSm,
              children: [
                for (final option in atlasAccentOptions)
                  ChoiceChip(
                    label: Text(option.label),
                    avatar: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: resolveRegionAccentColor(option.tokenKey, tokens),
                        shape: BoxShape.circle,
                      ),
                    ),
                    selected: _accentToken == option.tokenKey,
                    onSelected: (_) =>
                        setState(() => _accentToken = option.tokenKey),
                  ),
              ],
            ),
            if (_errorText != null) ...[
              SizedBox(height: tokens.spaceMd),
              Text(
                _errorText!,
                style: tokens.caption.copyWith(color: tokens.accent),
              ),
            ],
            SizedBox(height: tokens.spaceXl),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                SizedBox(width: tokens.spaceSm),
                FilledButton(
                  onPressed: _saving ? null : () => unawaited(_save()),
                  child: Text(_isEditing ? 'Save Region' : 'Create Region'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
