import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_switch_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_theme_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_form_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_picture.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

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
        for (final PlatformThemeField field in fields) ...<Widget>[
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
                  '${field.label} · ${PlatformLanguages.name(context, language.locale)}',
              value: language.value,
              direction: PlatformLanguages.directionOf(language.locale),
            ),
        ],
      ]);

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

    return LavkooFieldWidget(
      name: name,
      note: error ?? note,
      trailing: Text('$shown',
          style: robotoBold.copyWith(
              fontSize: 14, color: LavkooPalette.of(context).primary)),
      child: Semantics(
        label: name,
        child: Slider(
          min: least.toDouble(),
          max: most.toDouble(),
          divisions: ((most - least) / step).round(),
          value: shown.toDouble(),
          semanticFormatterCallback: (double at) => '${stepped(at)}',
          onChanged:
              onChanged == null ? null : (double at) => onChanged!(stepped(at)),
        ),
      ),
    );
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

    return LavkooFieldWidget(
      name: name,
      note: error ?? note,
      child: Material(
        color: palette.surfaceAlt,
        shape:
            LavkooShape.field(error == null ? palette.border : palette.error),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onChanged == null ? null : () => _choose(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(children: <Widget>[
                _Swatch(colour: _Hex.parse(value)),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                        value.isEmpty
                            ? getTranslated(
                                'platform_admin_no_colour', context)!
                            : value,
                        textDirection: value.isEmpty ? null : TextDirection.ltr,
                        style: robotoRegular.copyWith(
                            fontSize: 14.5, color: palette.text)),
                  ),
                ),
                if (onChanged != null)
                  Icon(Icons.palette_outlined,
                      color: palette.mutedText, size: 20),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class _Hex {
  static final RegExp _shape = RegExp(r'^#[0-9A-Fa-f]{6}$');

  static Color? parse(String typed) => _shape.hasMatch(typed)
      ? Color(0xFF000000 | int.parse(typed.substring(1), radix: 16))
      : null;

  static String of(Color colour) =>
      '#${(colour.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

class _Swatch extends StatelessWidget {
  final Color? colour;
  final double size;

  const _Swatch({required this.colour, this.size = 28});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: colour,
          shape: BoxShape.circle,
          border: Border.all(color: LavkooPalette.of(context).border),
        ),
      );
}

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
  late HSVColor _mixed =
      HSVColor.fromColor(_Hex.parse(widget.first) ?? const Color(0xFF053522));

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _take(Color colour) => setState(() {
        _mixed = HSVColor.fromColor(colour);
        _typed.text = _Hex.of(colour);
      });

  void _mix(HSVColor mixed) => setState(() {
        _mixed = mixed;
        _typed.text = _Hex.of(mixed.toColor());
      });

  Widget _slider(String name, double value, double most,
          HSVColor Function(double value) mix) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
        Text(name,
            style: robotoRegular.copyWith(
                fontSize: 13, color: LavkooPalette.of(context).mutedText)),
        Semantics(
          label: name,
          child: Slider(
              value: value, max: most, onChanged: (double at) => _mix(mix(at))),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final Color? typed = _Hex.parse(_typed.text);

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
            if (widget.brand.isNotEmpty) ...<Widget>[
              Text(getTranslated('platform_admin_brand_colours', context)!,
                  style: robotoMedium.copyWith(
                      fontSize: 13.5, color: LavkooPalette.of(context).text)),
              const SizedBox(height: 8),
              Wrap(spacing: 4, runSpacing: 4, children: <Widget>[
                for (final String colour in widget.brand)
                  if (_Hex.parse(colour) case final Color parsed)
                    IconButton(
                      tooltip: colour,
                      onPressed: () => _take(parsed),
                      icon: _Swatch(colour: parsed, size: 34),
                    ),
              ]),
              const SizedBox(height: 12),
            ],
            Row(children: <Widget>[
              _Swatch(colour: typed, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _typed,
                  textDirection: TextDirection.ltr,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp('[#0-9A-Fa-f]')),
                    LengthLimitingTextInputFormatter(7),
                  ],
                  decoration: InputDecoration(
                      labelText: getTranslated(
                          'platform_admin_colour_figures', context)),
                  onChanged: (String now) => setState(() {
                    final Color? parsed = _Hex.parse(now);
                    if (parsed != null) _mixed = HSVColor.fromColor(parsed);
                  }),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            _slider(getTranslated('platform_admin_colour_hue', context)!,
                _mixed.hue, 360, _mixed.withHue),
            _slider(getTranslated('platform_admin_colour_strength', context)!,
                _mixed.saturation, 1, _mixed.withSaturation),
            _slider(getTranslated('platform_admin_colour_brightness', context)!,
                _mixed.value, 1, _mixed.withValue),
          ]),
    );
  }
}
