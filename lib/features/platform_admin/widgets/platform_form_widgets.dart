import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' as intl;
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_tap_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/pick_lavkoo_days.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// The languages a shop writes in, by the codes its server uses for them.
abstract final class PlatformLanguages {
  /// Codes of this platform that are not the codes of their language: Arabic is also kept under the country it is written for.
  static const Set<String> _alsoArabic = <String>{'sa', 'ae', 'sy'};
  static const String _kurdish = 'ks';

  static String name(BuildContext context, String locale) =>
      switch (locale.toLowerCase()) {
        'en' => getTranslated('english', context)!,
        'ar' || 'sa' || 'ae' || 'sy' => getTranslated('arabic', context)!,
        _ => locale.toUpperCase(),
      };

  static TextDirection directionOf(String locale) {
    final String code = locale.toLowerCase();

    return _alsoArabic.contains(code) ||
            code == _kurdish ||
            intl.Bidi.isRtlLanguage(code)
        ? TextDirection.rtl
        : TextDirection.ltr;
  }
}

/// A field of a form of the shell under its name.
class PlatformTextField extends StatelessWidget {
  const PlatformTextField({
    super.key,
    required this.name,
    required this.controller,
    this.note,
    this.error,
    this.isRequired = false,
    this.lines = 1,
    this.most,
    this.keyboard,
    this.formatters,
    this.direction,
    this.onChanged,
    this.leading,
    this.isEnabled = true,
  });

  final String name;
  final TextEditingController controller;
  final String? note;
  final String? error;
  final bool isRequired;
  final int lines;
  final int? most;
  final TextInputType? keyboard;
  final List<TextInputFormatter>? formatters;

  /// The way the words in it are written, where that is not the way of the page.
  final TextDirection? direction;
  final ValueChanged<String>? onChanged;
  final Widget? leading;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) => LavkooFieldWidget(
        name: name,
        note: note,
        isRequired: isRequired,
        child: TextField(
          controller: controller,
          enabled: isEnabled,
          minLines: lines,
          maxLines: lines == 1 ? 1 : lines + 4,
          maxLength: most,
          keyboardType: keyboard ??
              (lines == 1 ? TextInputType.text : TextInputType.multiline),
          inputFormatters: formatters,
          textDirection: direction,
          onChanged: onChanged,
          style: robotoRegular.copyWith(
              fontSize: 14.5, color: LavkooPalette.of(context).text),
          decoration: InputDecoration(
              errorText: error,
              errorMaxLines: 3,
              prefixIcon: leading,
              counterText: ''),
        ),
      );
}

/// A day of a form, chosen from the calendar.
class PlatformDayField extends StatelessWidget {
  const PlatformDayField(
      {super.key,
      required this.name,
      required this.day,
      required this.first,
      required this.onChosen});

  final String name;
  final DateTime day;
  final DateTime first;
  final ValueChanged<DateTime> onChosen;

  static const int _yearsAhead = 5;

  Future<void> _choose(BuildContext context) async {
    final DateTime? chosen = await pickLavkooDay(
      context,
      title: name,
      day: day.isBefore(first) ? first : day,
      first: first,
      last: DateTime(first.year + _yearsAhead),
    );
    if (chosen != null) onChosen(chosen);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: LavkooTapFieldWidget(
          label: name,
          isRequired: true,
          icon: Icons.calendar_today_outlined,
          value: intl.DateFormat.yMMMd(
                  Localizations.localeOf(context).languageCode)
              .format(day),
          onTap: () => _choose(context),
        ),
      );
}

/// The one button at the foot of a form.
class PlatformFormFoot extends StatelessWidget {
  const PlatformFormFoot(
      {super.key,
      required this.text,
      required this.onPressed,
      required this.isBusy});

  final String text;
  final VoidCallback? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) => LavkooBottomBarWidget(
        children: <Widget>[
          LavkooBusyButtonWidget(
              text: text, isBusy: isBusy, onPressed: onPressed)
        ],
      );
}
