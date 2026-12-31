import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_two_in_a_row_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_theme_colours.dart';
import 'package:syriacosmeticsmanger/helper/amount_in_words.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/written_languages.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// What was changed on a form of a theme and not sent yet: the new values, by the keys the server gave the fields.
class PlatformThemeEdits {
  final Map<String, Object?> _first = <String, Object?>{};
  final Map<String, Object?> _now = <String, Object?>{};
  final Map<String, TextEditingController> _typed =
      <String, TextEditingController>{};

  Object? valueOf(String key, Object? first) {
    _first.putIfAbsent(key, () => first);
    return _now.containsKey(key) ? _now[key] : first;
  }

  void write(String key, Object? value) => _now[key] = value;

  TextEditingController controllerOf(String key, Object? first) =>
      _typed.putIfAbsent(key,
          () => TextEditingController(text: '${valueOf(key, first) ?? ''}'));

  Map<String, Object?> get changed => <String, Object?>{
        for (final MapEntry<String, Object?> now in _now.entries)
          if ('${now.value ?? ''}' != '${_first[now.key] ?? ''}')
            now.key: now.value,
      };

  void dispose() {
    for (final TextEditingController typed in _typed.values) {
      typed.dispose();
    }
  }
}

/// The fields of a section, a card or a look, drawn from what the server says of them. The app has no list of components
/// and no list of settings: a setting the web editor gains is here without a new build, as long as it is of a type below.
class PlatformThemeFields extends StatelessWidget {
  final List<PlatformThemeField> fields;
  final PlatformThemeEdits edits;
  final VoidCallback onChanged;
  final bool isEnabled;
  final List<String> refused;

  /// Colours offered beside the ones that are typed: the brand's own.
  final List<String> brand;

  /// Lets a picture be chosen, and answers its address.
  final Future<String?> Function(PlatformThemeField field)? choosePicture;

  const PlatformThemeFields({
    super.key,
    required this.fields,
    required this.edits,
    required this.onChanged,
    required this.isEnabled,
    this.refused = const <String>[],
    this.brand = const <String>[],
    this.choosePicture,
  });

  void _write(String key, Object? value) {
    edits.write(key, value);
    onChanged();
  }

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: <Widget>[
        for (final List<PlatformThemeField> run in _runs)
          if (run.first.type == PlatformThemeFieldType.color)
            _palette(context, run)
          else
            for (final PlatformThemeField field in run) ...<Widget>[
              _field(context, field,
                  key: field.key,
                  name: field.label,
                  value: field.value,
                  note: field.hint),
              for (final PlatformThemeFieldLanguage language in field.languages)
                _field(
                  context,
                  field,
                  key: language.key,
                  name:
                      '${field.label} (${WrittenLanguages.name(context, language.locale)})',
                  value: language.value,
                  direction: WrittenLanguages.directionOf(language.locale),
                ),
            ],
      ]);

  /// The fields in the order of the server, the colours that follow each other together.
  List<List<PlatformThemeField>> get _runs {
    final List<List<PlatformThemeField>> runs = <List<PlatformThemeField>>[];
    for (final PlatformThemeField field in fields) {
      final bool goesOn = field.type == PlatformThemeFieldType.color &&
          runs.lastOrNull?.first.type == PlatformThemeFieldType.color;
      goesOn ? runs.last.add(field) : runs.add(<PlatformThemeField>[field]);
    }
    return runs;
  }

  /// The colours as pots beside each other, two in a row where there is room.
  Widget _palette(BuildContext context, List<PlatformThemeField> colours) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints room) {
            final bool isNarrow =
                room.maxWidth < MediaQuery.textScalerOf(context).scale(300);

            return Wrap(spacing: 14, runSpacing: 18, children: <Widget>[
              for (final PlatformThemeField field in colours)
                SizedBox(
                  width: isNarrow ? room.maxWidth : (room.maxWidth - 14) / 2,
                  child: _field(context, field,
                      key: field.key,
                      name: field.label,
                      value: field.value,
                      note: field.hint),
                ),
            ]);
          },
        ),
      );

  Widget _field(
    BuildContext context,
    PlatformThemeField field, {
    required String key,
    required String name,
    required Object? value,
    String? note,
    TextDirection? direction,
  }) {
    final Object? now = edits.valueOf(key, value);
    final String? error = PlatformAdminTexts.fieldError(context, refused, key);

    return switch (field.type) {
      PlatformThemeFieldType.text ||
      PlatformThemeFieldType.textarea ||
      PlatformThemeFieldType.link =>
        PlatformTextField(
          key: ValueKey<String>(key),
          name: name,
          note: note,
          error: error,
          controller: edits.controllerOf(key, value),
          isEnabled: isEnabled,
          lines: field.type == PlatformThemeFieldType.textarea ? 3 : 1,
          keyboard: field.type == PlatformThemeFieldType.link
              ? TextInputType.url
              : null,
          direction: field.type == PlatformThemeFieldType.link
              ? TextDirection.ltr
              : direction,
          onChanged: (String typed) => _write(key, typed),
        ),
      PlatformThemeFieldType.image => PlatformPictureField(
          key: ValueKey<String>(key),
          name: name,
          note: note,
          error: error,
          address: now is String ? now : null,
          fits: field.fits,
          onPick: !isEnabled || choosePicture == null
              ? null
              : () async {
                  final String? chosen = await choosePicture!(field);
                  if (chosen != null) _write(key, chosen);
                },
          onRemove: isEnabled ? () => _write(key, null) : null,
        ),
      PlatformThemeFieldType.boolean => Padding(
          key: ValueKey<String>(key),
          padding: const EdgeInsets.only(bottom: 16),
          child: LavkooSwitchFieldWidget(
            title: name,
            note: error ?? note,
            value: now == true || now == 1 || now == '1',
            onChanged: isEnabled ? (bool isOn) => _write(key, isOn) : null,
          ),
        ),
      PlatformThemeFieldType.select => Padding(
          key: ValueKey<String>(key),
          padding: const EdgeInsets.only(bottom: 16),
          child: LavkooSelectWidget<int>(
            label: name,
            options: <int, String>{
              for (final (int index, PlatformThemeOption option)
                  in field.options.indexed)
                index: option.label,
            },
            chosen: switch (field.options.indexWhere(
                (PlatformThemeOption option) => '${option.value}' == '$now')) {
              -1 => null,
              final int index => index,
            },
            onChosen: isEnabled
                ? (int index) => _write(key, field.options[index].value)
                : null,
          ),
        ),
      PlatformThemeFieldType.number => _NumberField(
          key: ValueKey<String>(key),
          field: field,
          name: name,
          note: note,
          error: error,
          value: now is num ? now : num.tryParse('$now'),
          controller: edits.controllerOf(key, value),
          onChanged: isEnabled ? (num? typed) => _write(key, typed) : null,
        ),
      PlatformThemeFieldType.color => _ColourField(
          key: ValueKey<String>(key),
          name: name,
          note: note,
          error: error,
          value: now is String ? now : '',
          brand: brand,
          onChanged: isEnabled ? (String colour) => _write(key, colour) : null,
        ),
    };
  }
}

/// A number between two ends is slid to, and one with no ends is typed.
class _NumberField extends StatelessWidget {
  final PlatformThemeField field;
  final String name;
  final String? note;
  final String? error;
  final num? value;
  final TextEditingController controller;
  final ValueChanged<num?>? onChanged;

  const _NumberField({
    super.key,
    required this.field,
    required this.name,
    required this.value,
    required this.controller,
    required this.onChanged,
    this.note,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final num? least = field.min;
    final num? most = field.max;
    if (least == null || most == null || most <= least) {
      return PlatformTextField(
        name: name,
        note: note,
        error: error,
        controller: controller,
        isEnabled: onChanged != null,
        keyboard:
            const TextInputType.numberWithOptions(decimal: true, signed: true),
        direction: TextDirection.ltr,
        formatters: <TextInputFormatter>[
          FilteringTextInputFormatter.allow(RegExp('[0-9.-]'))
        ],
        onChanged: (String typed) => onChanged?.call(num.tryParse(typed)),
      );
    }

    final num step = field.step ?? 1;
    final num shown = (value ?? least).clamp(least, most);
    num stepped(double at) {
      final num to = least + ((at - least) / step).round() * step;
      return to == to.roundToDouble() ? to.round() : to;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            PlatformNamedBand(
              band: PlatformBandWidget(
                name: name,
                value: shown.toDouble(),
                least: least.toDouble(),
                most: most.toDouble(),
                step: step.toDouble(),
                written: (double at) => '${stepped(at)}',
                onChanged: onChanged == null
                    ? null
                    : (double at) => onChanged!(stepped(at)),
              ),
            ),
            _Below(note: note, error: error),
          ]),
    );
  }
}

/// What helps with a field, or what is wrong with it.
class _Below extends StatelessWidget {
  final String? note;
  final String? error;

  const _Below({this.note, this.error});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? words = error ?? note;

    return words == null
        ? const SizedBox.shrink()
        : Text(words,
            style: LavkooType.words(13, FontWeight.w500,
                    error == null ? palette.mutedText : palette.error)
                .copyWith(height: 1.5));
  }
}

/// A colour, by its six figures, by one of the brand's, or mixed.
class _ColourField extends StatelessWidget {
  final String name;
  final String? note;
  final String? error;
  final String value;
  final List<String> brand;
  final ValueChanged<String>? onChanged;

  const _ColourField({
    super.key,
    required this.name,
    required this.value,
    required this.brand,
    required this.onChanged,
    this.note,
    this.error,
  });

  Future<void> _choose(BuildContext context) async {
    final String? chosen = await showLavkooSheet<String>(
        context, (_) => _ColourSheet(name: name, first: value, brand: brand));
    if (chosen != null) onChanged?.call(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(LavkooShape.photo),
      onTap: onChanged == null ? null : () => _choose(context),
      child: Row(children: <Widget>[
        PlatformColourPot(colour: PlatformThemeColour.parse(value)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    style: LavkooType.words(14, FontWeight.w700, palette.text)
                        .copyWith(height: 1.35)),
                Text(
                    value.isEmpty
                        ? getTranslated('platform_admin_no_colour', context)!
                        : value,
                    textDirection: value.isEmpty ? null : TextDirection.ltr,
                    style: LavkooType.words(
                        13, FontWeight.w500, palette.mutedText)),
                _Below(note: note, error: error),
              ]),
        ),
      ]),
    );
  }
}

/// A colour is chosen out of the brand's own, written by its six figures or mixed on three bands. How words read on it is
/// said beside it, before it is used.
class _ColourSheet extends StatefulWidget {
  final String name;
  final String first;
  final List<String> brand;

  const _ColourSheet(
      {required this.name, required this.first, required this.brand});

  @override
  State<_ColourSheet> createState() => _ColourSheetState();
}

class _ColourSheetState extends State<_ColourSheet> {
  late final TextEditingController _typed =
      TextEditingController(text: widget.first);
  late HSVColor _mixed = HSVColor.fromColor(
      PlatformThemeColour.parse(widget.first) ?? const Color(0xFF053522));

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _take(Color colour) => setState(() {
        _mixed = HSVColor.fromColor(colour);
        _typed.text = PlatformThemeColour.of(colour);
      });

  void _mix(HSVColor mixed) => setState(() {
        _mixed = mixed;
        _typed.text = PlatformThemeColour.of(mixed.toColor());
      });

  Widget _band(String name, double value, double most, List<Color> colours,
          HSVColor Function(double value) mix) =>
      PlatformNamedBand(
        band: PlatformBandWidget(
          name: name,
          value: value,
          least: 0,
          most: most,
          step: most / 100,
          written: (double at) => AmountInWords.percent('${(at / most * 100).round()}', language: AmountInWords.languageOf(context)),
          colours: colours,
          knob: _mixed.toColor(),
          onChanged: (double at) => _mix(mix(at)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final Color? typed = PlatformThemeColour.parse(_typed.text);

    return LavkooSheetWidget(
      title: widget.name,
      actions: <Widget>[
        FilledButton(
          onPressed: typed == null
              ? null
              : () => Navigator.pop(context, _typed.text.toUpperCase()),
          child: Text(getTranslated('platform_admin_use_colour', context)!),
        ),
      ],
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(children: <Widget>[
              PlatformColourPot(colour: typed, size: 92),
              const SizedBox(width: 16),
              Expanded(
                child: TextField(
                  controller: _typed,
                  textDirection: TextDirection.ltr,
                  style: LavkooType.words(17, FontWeight.w700),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp('[#0-9A-Fa-f]')),
                    LengthLimitingTextInputFormatter(7),
                  ],
                  decoration: InputDecoration(
                      labelText: getTranslated(
                          'platform_admin_colour_figures', context)),
                  onChanged: (String now) => setState(() {
                    final Color? parsed = PlatformThemeColour.parse(now);
                    if (parsed != null) _mixed = HSVColor.fromColor(parsed);
                  }),
                ),
              ),
            ]),
            if (typed != null) ...<Widget>[
              const SizedBox(height: 16),
              _HowItReads(on: typed),
            ],
            if (widget.brand.isNotEmpty) ...<Widget>[
              const SizedBox(height: 22),
              Text(getTranslated('platform_admin_brand_colours', context)!,
                  style: LavkooType.label
                      .copyWith(color: LavkooPalette.of(context).text)),
              const SizedBox(height: 6),
              Wrap(spacing: 2, runSpacing: 2, children: <Widget>[
                for (final String colour in widget.brand)
                  if (PlatformThemeColour.parse(colour) case final Color parsed)
                    IconButton(
                      tooltip: colour,
                      padding: const EdgeInsets.all(4),
                      onPressed: () => _take(parsed),
                      icon: PlatformColourPot(colour: parsed, size: 40),
                    ),
              ]),
            ],
            const SizedBox(height: 18),
            _band(
                getTranslated('platform_admin_colour_hue', context)!,
                _mixed.hue,
                360,
                <Color>[
                  for (double hue = 0; hue <= 360; hue += 60)
                    HSVColor.fromAHSV(1, hue, 1, 1).toColor()
                ],
                _mixed.withHue),
            const SizedBox(height: 6),
            _band(
                getTranslated('platform_admin_colour_strength', context)!,
                _mixed.saturation,
                1,
                <Color>[
                  _mixed.withSaturation(0).toColor(),
                  _mixed.withSaturation(1).toColor()
                ],
                _mixed.withSaturation),
            const SizedBox(height: 6),
            _band(
                getTranslated('platform_admin_colour_brightness', context)!,
                _mixed.value,
                1,
                <Color>[Colors.black, _mixed.withValue(1).toColor()],
                _mixed.withValue),
          ]),
    );
  }
}

/// White words and dark words on the colour, each with how well it is read.
class _HowItReads extends StatelessWidget {
  final Color on;

  const _HowItReads({required this.on});

  /// What the rules for readable text ask of words of the usual size, and of large ones.
  static const double _usual = 4.5;
  static const double _large = 3;

  @override
  Widget build(BuildContext context) =>
      LavkooTwoInARowWidget(below: 0, children: <Widget>[
        for (final (Color ink, String name) in <(Color, String)>[
          (Colors.white, getTranslated('platform_admin_words_white', context)!),
          (
            const Color(0xFF07150F),
            getTranslated('platform_admin_words_dark', context)!
          ),
        ])
          _one(context, ink, name),
      ]);

  Widget _one(BuildContext context, Color ink, String name) {
    final double apart = PlatformThemeColour.between(on, ink);

    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: on,
              borderRadius: BorderRadius.circular(LavkooShape.inner),
              border: Border.all(color: palette.strongBorder),
            ),
            child: Text(name,
                textAlign: TextAlign.center,
                style: LavkooType.words(14, FontWeight.w700, ink)
                    .copyWith(height: 1.4)),
          ),
          const SizedBox(height: 6),
          Text(
              getTranslated(
                  apart >= _usual
                      ? 'platform_admin_reads_easily'
                      : apart >= _large
                          ? 'platform_admin_reads_large'
                          : 'platform_admin_reads_hardly',
                  context)!,
              textAlign: TextAlign.center,
              style: LavkooType.words(
                      13,
                      FontWeight.w700,
                      apart >= _usual
                          ? palette.success
                          : apart >= _large
                              ? palette.warning
                              : palette.error)
                  .copyWith(height: 1.4)),
        ]);
  }
}
