import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Asks why a sale that was never sent is let go. It answers the reason, or null when the person changes their mind; without a reason there
/// is nothing to press, because the reason is what the shop reads afterwards.
class WriteOffSaleDialog extends StatefulWidget {
  const WriteOffSaleDialog({super.key});

  /// The shortest and the longest reason the server takes.
  static const int shortestReason = 3;
  static const int longestReason = 300;

  @override
  State<WriteOffSaleDialog> createState() => _WriteOffSaleDialogState();
}

class _WriteOffSaleDialogState extends State<WriteOffSaleDialog> {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(getTranslated('write_off_sale', context) ?? ''),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('write_off_sale_explained', context) ?? ''),
          TextField(
            controller: _reason,
            maxLength: WriteOffSaleDialog.longestReason,
            decoration:
                InputDecoration(labelText: getTranslated('reason', context)),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(getTranslated('cancel', context) ?? '')),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _reason,
          builder: (BuildContext context, TextEditingValue value, _) =>
              FilledButton(
            onPressed:
                value.text.trim().length < WriteOffSaleDialog.shortestReason
                    ? null
                    : () => Navigator.of(context).pop(value.text.trim()),
            child: Text(getTranslated('write_off_sale', context) ?? ''),
          ),
        ),
      ],
    );
  }
}
