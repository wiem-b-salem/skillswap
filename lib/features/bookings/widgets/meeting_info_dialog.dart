import 'package:flutter/material.dart';

import '../../../core/l10n/app_localizations.dart';

/// Demande le lien Meet ou le lieu ; renvoie null si on ferme sans valider.
class MeetingInfoDialog extends StatefulWidget {
  final String title;
  final String actionLabel;
  final String initial;

  const MeetingInfoDialog({
    super.key,
    required this.title,
    required this.actionLabel,
    this.initial = '',
  });

  @override
  State<MeetingInfoDialog> createState() => _MeetingInfoDialogState();
}

class _MeetingInfoDialogState extends State<MeetingInfoDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        maxLength: 150,
        decoration: InputDecoration(
          labelText: context.tr('Lien Meet ou lieu'),
          helperText: context.tr('Tu pourras le modifier plus tard.'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.tr('Retour')),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(widget.actionLabel),
        ),
      ],
    );
  }
}
