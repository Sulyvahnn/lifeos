import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/lifeos_tokens.dart';

/// Prompts the user to name a new or renamed `SavedView`.
class SaveViewDialog extends StatefulWidget {
  const SaveViewDialog({
    super.key,
    required this.title,
    this.initialName = '',
    this.subtitle,
    this.confirmLabel = 'Save',
  });

  final String title;
  final String initialName;
  final String? subtitle;
  final String confirmLabel;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    String initialName = '',
    String? subtitle,
    String confirmLabel = 'Save',
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) => SaveViewDialog(
        title: title,
        initialName: initialName,
        subtitle: subtitle,
        confirmLabel: confirmLabel,
      ),
    );
  }

  @override
  State<SaveViewDialog> createState() => _SaveViewDialogState();
}

class _SaveViewDialogState extends State<SaveViewDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      setState(() => _error = 'Enter a name for this view.');
      return;
    }
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.subtitle != null && widget.subtitle!.isNotEmpty) ...[
            Text(widget.subtitle!, style: tokens.caption),
            SizedBox(height: tokens.spaceSm),
          ],
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'View name',
              hintText: 'e.g. Morning Sleep Trend',
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
