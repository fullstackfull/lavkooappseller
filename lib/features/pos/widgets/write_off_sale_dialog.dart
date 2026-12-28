import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/unsent_sale_server.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Lets a sale go that was never sent, once the person has said why: the reason is what the shop reads afterwards. The
/// sheet tells what came of it.
class WriteOffSaleDialog extends StatefulWidget {
  const WriteOffSaleDialog(
      {super.key, required this.sale, required this.onWriteOff});

  /// Whose the sale is and what it comes to.
  final Widget sale;
  final Future<WriteOffAnswer> Function(String reason) onWriteOff;

  /// The shortest and the longest reason the server takes.
  static const int shortestReason = 3;
  static const int longestReason = 300;

  @override
  State<WriteOffSaleDialog> createState() => _WriteOffSaleDialogState();
}

class _WriteOffSaleDialogState extends State<WriteOffSaleDialog> {
  final TextEditingController _reason = TextEditingController();
  WriteOffAnswer? _answer;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<String?> _writeOff() async {
    final WriteOffAnswer answer = await widget.onWriteOff(_reason.text.trim());
    if (mounted) setState(() => _answer = answer);

    return answer == WriteOffAnswer.refused ? '' : null;
  }

  @override
  Widget build(BuildContext context) => LavkooDeedSheetWidget(
        title: getTranslated('write_off_sale', context)!,
        action: getTranslated('write_off_sale', context)!,
        icon: Icons.assignment_late_outlined,
        isGrave: true,
        strip: LavkooStrip.sandTurn,
        filled: _reason.text,
        isReady:
            _reason.text.trim().length >= WriteOffSaleDialog.shortestReason,
        onDeed: _writeOff,
        done: getTranslated(
            _answer == WriteOffAnswer.recorded
                ? 'sale_had_been_recorded'
                : 'sale_is_written_off',
            context)!,
        refused: getTranslated('sale_was_not_written_off', context)!,
        about: (_, __) => widget.sale,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 14),
            Text(getTranslated('write_off_sale_explained', context)!,
                style: LavkooType.note.copyWith(
                    height: 1.6, color: LavkooPalette.of(context).secondText)),
            const SizedBox(height: 18),
            LavkooFieldWidget(
              name: getTranslated('reason', context)!,
              isRequired: true,
              margin: EdgeInsets.zero,
              child: TextField(
                controller: _reason,
                minLines: 2,
                maxLines: 4,
                maxLength: WriteOffSaleDialog.longestReason,
                decoration: InputDecoration(
                    hintText: getTranslated('why_the_sale_is_let_go', context)),
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
      );
}
