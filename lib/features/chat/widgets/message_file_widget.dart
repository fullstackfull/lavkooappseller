import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/message_model.dart';
import 'package:syriacosmeticsmanger/features/chat/helper/keep_on_the_phone.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_file_leaf_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A file that was sent: the sheet with its kind, its name and size. A touch loads it onto the phone.
class MessageFileWidget extends StatelessWidget {
  const MessageFileWidget({super.key, required this.file});

  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: () => keepOnThePhone(context, <Attachment>[file]),
      child: Container(
        width: 256,
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
        decoration: LavkooShape.paper(context),
        child: Row(spacing: 12, children: <Widget>[
          LavkooFileLeafWidget(name: '${file.key}'),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('${file.key}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: LavkooType.small.copyWith(color: palette.text)),
                  Text('${file.size}',
                      textDirection: TextDirection.ltr,
                      style: LavkooType.note
                          .copyWith(fontSize: 13, color: palette.mutedText)),
                ]),
          ),
          Icon(Icons.file_download_outlined,
              size: 22,
              color: palette.accent,
              semanticLabel: getTranslated('download', context)),
        ]),
      ),
    );
  }
}
