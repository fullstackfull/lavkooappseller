import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_setting_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_server_words.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// A setting as the plate by the door that customers read: what it says now in large letters, what it is for, and who had it put
/// up. A plate nobody has written on is only marked out.
class PlatformSettingPlate extends StatelessWidget {
  const PlatformSettingPlate({super.key, required this.setting, this.onChange});

  final PlatformMarketSettingModel setting;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String? value = setting.value;
    final bool isWritten = value != null && value.isNotEmpty;
    final String name = PlatformServerWords.setting(context, setting.setting);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: CustomPaint(
        foregroundPainter: _Screws(palette.accent),
        child: LavkooPaneWidget(
          padding: const EdgeInsets.fromLTRB(26, 18, 26, 18),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(children: <Widget>[
                  Icon(_iconOf(setting.setting),
                      size: 20, color: palette.accent),
                  const SizedBox(width: 9),
                  Expanded(
                      child: Text(name,
                          style: LavkooType.label
                              .copyWith(height: 1.4, color: palette.accent))),
                  if (onChange != null)
                    LavkooIconButtonWidget(
                        icon: Icons.edit_outlined,
                        label:
                            '${getTranslated('platform_admin_change_setting', context)!}: $name',
                        onTap: onChange!),
                ]),
                const SizedBox(height: 6),
                if (isWritten)
                  LavkooNameText(_ltrFigures(value),
                      style: LavkooType.words(value.length > 60 ? 16 : 21,
                              FontWeight.w700, palette.text)
                          .copyWith(height: 1.45))
                else
                  const _Unwritten(),
                const SizedBox(height: 10),
                Text(
                    PlatformServerWords.settingMeans(
                        context, setting.setting, setting.means),
                    style: LavkooType.note
                        .copyWith(height: 1.5, color: palette.secondText)),
                const SizedBox(height: 4),
                Text(whoSetIt(context, setting),
                    style: LavkooType.small.copyWith(
                        height: 1.5,
                        fontWeight: FontWeight.w500,
                        color: palette.mutedText)),
              ]),
        ),
      ),
    );
  }

  /// Three states and not two, because a setting nobody has touched and one an operator CLEARED are different facts (L2-5).
  static String whoSetIt(
      BuildContext context, PlatformMarketSettingModel setting) {
    if (!setting.set) {
      return getTranslated('platform_admin_setting_never_set', context)!;
    }

    final String how = getTranslated(
        setting.cleared
            ? 'platform_admin_setting_cleared'
            : 'platform_admin_setting_changed',
        context)!;

    return listed(context, <String?>[
      '$how #${setting.changedBy ?? 0}',
      if (setting.changedAt != null)
        PlatformAdminTexts.moment(setting.changedAt!),
    ]);
  }

  /// A telephone number is read from its first figure also on a page that runs the other way.
  static String _ltrFigures(String value) =>
      RegExp(r'^[\d\s+()\-./]+$').hasMatch(value)
          ? '\u2066$value\u2069'
          : value;

  static IconData _iconOf(String setting) => switch (setting) {
        'support_telephone' => Icons.call_rounded,
        'delivery_window' => Icons.local_shipping_outlined,
        'order_note_template' => Icons.edit_note_rounded,
        _ => Icons.storefront_outlined,
      };
}

/// The place of the words on a plate that has none.
class _Unwritten extends StatelessWidget {
  const _Unwritten();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LavkooDottedLineWidget(),
      );
}

/// The four screws a plate is held by.
class _Screws extends CustomPainter {
  const _Screws(this.metal);

  final Color metal;

  static const double _in = 13;
  static const double _radius = 3.6;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint head = Paint()..color = metal.withValues(alpha: .28);
    final Paint slot = Paint()
      ..strokeWidth = 1.2
      ..color = metal;
    for (final Offset at in <Offset>[
      const Offset(_in, _in),
      Offset(size.width - _in, _in),
      Offset(_in, size.height - _in),
      Offset(size.width - _in, size.height - _in),
    ]) {
      canvas
        ..drawCircle(at, _radius, head)
        ..drawLine(
            at - const Offset(2.4, 1.4), at + const Offset(2.4, 1.4), slot);
    }
  }

  @override
  bool shouldRepaint(_Screws old) => old.metal != metal;
}
