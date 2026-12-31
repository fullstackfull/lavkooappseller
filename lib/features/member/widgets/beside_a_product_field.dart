import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_row_widget.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_beside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The picture or film beside one product: what is there, a file of the phone in its place, or the address of a film on YouTube.
class BesideAProductField extends StatefulWidget {
  const BesideAProductField({
    super.key,
    required this.rules,
    required this.beside,
    required this.onChanged,
    this.chooseFile = _fromThePhone,
  });

  final BesideRules rules;
  final OwnBeside? beside;
  final ValueChanged<OwnBeside?> onChanged;
  final Future<String?> Function(List<String> endings) chooseFile;

  static Future<String?> _fromThePhone(List<String> endings) async =>
      (await FilePicker.platform
              .pickFiles(type: FileType.custom, allowedExtensions: endings))
          ?.files
          .firstOrNull
          ?.path;

  @override
  State<BesideAProductField> createState() => _BesideAProductFieldState();
}

class _BesideAProductFieldState extends State<BesideAProductField> {
  late final TextEditingController _link = TextEditingController(
      text: widget.beside?.kind == BesideKind.link
          ? widget.beside!.address
          : null);

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _choose() async {
    final List<String> endings = widget.rules.endings;
    final String? path = await widget.chooseFile(endings);
    if (path == null || !mounted) return;
    final int? largest = widget.rules.largestKilobytes;
    final String? refusal =
        !endings.contains(path.split('.').last.toLowerCase())
            ? getTranslated('invalid_file_type', context)
            : largest != null && File(path).lengthSync() > largest * 1024
                ? getTranslated('member_file_is_too_large', context)!
                    .replaceFirst('{size}', '${largest ~/ 1024}')
                : null;
    if (refusal != null) {
      showCustomSnackBarWidget(refusal, context,
          sanckBarType: SnackBarType.warning);
      return;
    }
    _link.clear();
    widget.onChanged(OwnBeside.file(path));
  }

  void _takeAway() {
    _link.clear();
    widget.onChanged(null);
  }

  void _write(String address) => widget.onChanged(
      address.trim().isEmpty ? null : OwnBeside.link(address.trim()));

  @override
  Widget build(BuildContext context) {
    final OwnBeside? beside = widget.beside;
    final bool isFile = beside != null && beside.kind != BesideKind.link;
    final bool takesFiles = widget.rules.endings.isNotEmpty;

    return Column(children: <Widget>[
      if (takesFiles || isFile)
        LavkooFieldWidget(
          name: getTranslated('member_beside', context)!,
          note: takesFiles
              ? getTranslated('member_beside_files', context)!
                  .replaceFirst(
                      '{kinds}', widget.rules.endings.join(' ').toUpperCase())
                  .replaceFirst('{size}',
                      '${(widget.rules.largestKilobytes ?? 0) ~/ 1024}')
              : null,
          child: beside?.kind == BesideKind.film
              ? LavkooRowWidget(
                  icon: Icons.videocam_outlined,
                  title: getTranslated('member_a_film', context)!,
                  note: beside!.path?.split('/').last ??
                      getTranslated('member_change_the_film', context),
                  onTap: takesFiles ? _choose : null,
                  trailing: IconButton(
                    onPressed: _takeAway,
                    tooltip: getTranslated('member_take_it_away', context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                )
              : LavkooPhotoFieldWidget(
                  path: beside?.path,
                  address: isFile ? beside.address : null,
                  onPick: takesFiles ? _choose : () {},
                  onRemove: isFile ? _takeAway : null,
                ),
        ),
      if (widget.rules.allowed.contains(BesideKind.link) ||
          beside?.kind == BesideKind.link)
        LavkooFieldWidget(
          name: getTranslated('member_film_on_youtube', context)!,
          note: getTranslated('member_film_on_youtube_note', context),
          child: TextField(
            controller: _link,
            textDirection: TextDirection.ltr,
            keyboardType: TextInputType.url,
            autocorrect: false,
            maxLength: 300,
            onChanged: _write,
            decoration: const InputDecoration(
                counterText: '',
                hintText: 'https://youtu.be/…',
                hintTextDirection: TextDirection.ltr),
          ),
        ),
    ]);
  }
}
