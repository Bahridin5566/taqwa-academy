import 'package:flutter/material.dart';

/// Alert dialog that owns its [TextEditingController] until the route closes.
class ManagedTextFieldDialog extends StatefulWidget {
  const ManagedTextFieldDialog({
    super.key,
    required this.title,
    required this.cancelLabel,
    required this.saveLabel,
    this.initialText = '',
    this.maxLines = 5,
    this.hintText,
  });

  final String title;
  final String cancelLabel;
  final String saveLabel;
  final String initialText;
  final int maxLines;
  final String? hintText;

  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String cancelLabel,
    required String saveLabel,
    String initialText = '',
    int maxLines = 5,
    String? hintText,
  }) {
    return showDialog<String>(
      context: context,
      builder:
          (_) => ManagedTextFieldDialog(
            title: title,
            cancelLabel: cancelLabel,
            saveLabel: saveLabel,
            initialText: initialText,
            maxLines: maxLines,
            hintText: hintText,
          ),
    );
  }

  @override
  State<ManagedTextFieldDialog> createState() => _ManagedTextFieldDialogState();
}

class _ManagedTextFieldDialogState extends State<ManagedTextFieldDialog> {
  late final TextEditingController _controller;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_isSaving) return;
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSaving = true);
    Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLines: widget.maxLines,
        enabled: !_isSaving,
        decoration: InputDecoration(
          hintText: widget.hintText,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(widget.cancelLabel),
        ),
        TextButton(
          onPressed: _isSaving ? null : _submit,
          child:
              _isSaving
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : Text(widget.saveLabel),
        ),
      ],
    );
  }
}
