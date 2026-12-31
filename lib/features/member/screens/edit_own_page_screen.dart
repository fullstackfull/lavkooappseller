import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/ask_before_leaving_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_field_widget.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/language_of_the_words_widget.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';
import 'package:syriacosmeticsmanger/helper/image_size_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The words of the page in each of its languages, and its two pictures. It keeps them as a draft; customers see nothing of it.
class EditOwnPageScreen extends StatefulWidget {
  const EditOwnPageScreen({super.key, this.choosePicture = _fromThePhone});

  final Future<String?> Function(BuildContext context) choosePicture;

  static Future<String?> _fromThePhone(BuildContext context) async =>
      (await ImageValidationHelper.validateAndPickImage(
              context: context, source: ImageSource.gallery))
          ?.path;

  @override
  State<EditOwnPageScreen> createState() => _EditOwnPageScreenState();
}

class _EditOwnPageScreenState extends State<EditOwnPageScreen> {
  /// Each field, the word over it, how long it may be and how many lines it shows.
  static const List<(String, String, int, int)> _fields =
      <(String, String, int, int)>[
    ('name', 'member_name', 120, 1),
    ('headline', 'member_headline', 160, 2),
    ('about', 'member_about', 3000, 7),
  ];

  late final OwnPage _page = context.read<MemberController>().page!;
  late final Map<String, Map<String, TextEditingController>> _said =
      <String, Map<String, TextEditingController>>{
    for (final OwnLanguage language in _page.languages)
      language.code: <String, TextEditingController>{
        for (final (String field, _, _, _) in _fields)
          field: TextEditingController(
              text: _page.words[language.code]?[field] ?? '')
            ..addListener(_touch),
      },
  };
  final Map<String, OwnPictureChoice> _pictures = <String, OwnPictureChoice>{};

  late OwnLanguage? _language = _page.languages.firstOrNull;
  Map<String, String> _faults = const <String, String>{};
  bool _isChanged = false;

  @override
  void dispose() {
    for (final Map<String, TextEditingController> fields in _said.values) {
      for (final TextEditingController field in fields.values) {
        field.dispose();
      }
    }
    super.dispose();
  }

  void _touch() {
    if (!_isChanged && mounted) setState(() => _isChanged = true);
  }

  Future<void> _choose(String place) async {
    final String? path = await widget.choosePicture(context);
    if (path == null || !mounted) return;
    setState(() {
      _pictures[place] = OwnPictureChoice.file(path);
      _isChanged = true;
    });
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final MemberAnswer answer = await context.read<MemberController>().savePage(
          words: _page.parts.words
              ? <String, Map<String, String>>{
                  for (final MapEntry(key: String language, value: fields)
                      in _said.entries)
                    language: <String, String>{
                      for (final MapEntry(key: String field, value: written)
                          in fields.entries)
                        field: written.text.trim(),
                    },
                }
              : null,
          pictures: _pictures,
        );
    if (!mounted) return;
    tellMember(context, answer);
    if (answer.isTaken) {
      setState(() => _isChanged = false);
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _faults = answer.faults;
      _language = _withAFault ?? _language;
    });
  }

  /// The language whose field is refused is the one to be looked at.
  OwnLanguage? get _withAFault => _page.languages
      .where((OwnLanguage language) => _faults.keys
          .any((String field) => field.startsWith('words.${language.code}.')))
      .firstOrNull;

  @override
  Widget build(BuildContext context) => AskBeforeLeavingWidget(
        isChanged: _isChanged,
        child: Scaffold(
          appBar: LavkooPageBarWidget(
              name: getTranslated(
                  !_page.parts.pictures
                      ? 'member_words'
                      : !_page.parts.words
                          ? 'member_pictures'
                          : 'member_words_and_pictures',
                  context)!,
              onBack: () => Navigator.of(context).maybePop()),
          bottomNavigationBar: LavkooBottomBarWidget(children: <Widget>[
            LavkooBusyButtonWidget(
              text: getTranslated('member_keep_as_a_draft', context)!,
              isBusy: context.watch<MemberController>().isBusy,
              onPressed: _isChanged ? _save : null,
            ),
          ]),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: <Widget>[
              if (_page.parts.pictures) ...<Widget>[
                _picture('avatar', 'member_avatar', _page.writtenAvatar,
                    width: 128, height: 128),
                _picture('cover', 'member_cover', _page.writtenCover),
              ],
              if (_page.parts.words && _language != null) ...<Widget>[
                LanguageOfTheWordsWidget(
                  languages: _page.languages,
                  chosen: _language!,
                  onChosen: (OwnLanguage language) =>
                      setState(() => _language = language),
                ),
                for (final (String field, String word, int most, int lines)
                    in _fields)
                  _field(_language!, field, word, most, lines),
              ],
            ],
          ),
        ),
      );

  Widget _picture(String place, String word, String? now,
      {double width = double.infinity, double height = 148}) {
    final OwnPictureChoice? choice = _pictures[place];
    final String? address = choice == null ? now : null;

    return LavkooFieldWidget(
      name: getTranslated(word, context)!,
      note: _page.mostMegabytes == null
          ? null
          : getTranslated('member_picture_most', context)!
              .replaceFirst('{size}', _page.mostMegabytes!.round().toString()),
      fault: _faults[place],
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: LavkooPhotoFieldWidget(
          address: address,
          path: choice?.path,
          width: width,
          height: height,
          onPick: () => _choose(place),
          onRemove: address == null && choice?.path == null
              ? null
              : () => setState(() {
                    now == null
                        ? _pictures.remove(place)
                        : _pictures[place] = const OwnPictureChoice.none();
                    _isChanged = true;
                  }),
        ),
      ),
    );
  }

  Widget _field(OwnLanguage language, String field, String word, int most,
          int lines) =>
      LavkooFieldWidget(
        key: ValueKey<String>('${language.code}.$field'),
        name: getTranslated(word, context)!,
        isRequired: field == 'name' &&
            _page.isNameNeeded &&
            language == _page.languages.first,
        fault: _faults['words.${language.code}.$field'],
        child: TextField(
          controller: _said[language.code]![field],
          textDirection: language.isWrittenFromTheRight
              ? TextDirection.rtl
              : TextDirection.ltr,
          maxLength: most,
          minLines: lines,
          maxLines: lines,
          decoration: const InputDecoration(counterText: ''),
        ),
      );
}
