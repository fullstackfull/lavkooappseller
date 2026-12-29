import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_busy_mark_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The place of one file: an open slot until there is one, then its name with the way to take it out.
class ProductFileSlotWidget extends StatelessWidget {
  const ProductFileSlotWidget({
    super.key,
    required this.label,
    required this.fileName,
    required this.onPick,
    this.onRemove,
    this.isBusy = false,
    this.isFaulty = false,
  });

  /// What a touch on the open slot does, in the words of the reader.
  final String label;
  final String? fileName;
  final VoidCallback onPick;
  final VoidCallback? onRemove;
  final bool isBusy;
  final bool isFaulty;

  bool get _isOpen => fileName == null;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Material(
      color: _isOpen ? palette.surfaceOver : palette.successSoft,
      clipBehavior: Clip.antiAlias,
      shape: LavkooShape.field(
          isFaulty ? palette.error : palette.border, isFaulty ? 1.6 : 1),
      child: InkWell(
        onTap: isBusy ? null : onPick,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 6, 6),
            child: Row(children: <Widget>[
              Icon(
                  _isOpen
                      ? Icons.cloud_upload_rounded
                      : Icons.insert_drive_file_outlined,
                  size: 24,
                  color: _isOpen ? palette.primary : palette.success),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  fileName ?? label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: _isOpen ? null : TextDirection.ltr,
                  textAlign: Directionality.of(context) == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
                  style: LavkooType.label.copyWith(
                      color: _isOpen ? palette.primary : palette.text),
                ),
              ),
              if (isBusy)
                const Padding(
                    padding: EdgeInsets.all(12), child: LavkooBusyMarkWidget())
              else if (!_isOpen && onRemove != null)
                LavkooIconButtonWidget(
                  icon: Icons.close_rounded,
                  label: getTranslated('delete', context)!,
                  color: palette.error,
                  onTap: onRemove,
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
