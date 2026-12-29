import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_urgency_mark.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_alert_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_texts.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_choice_chips.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_severity_style.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// A lantern on its wire: the more a matter presses, the brighter it burns. Its sign stays the same whether it burns or not.
class PlatformLantern extends StatelessWidget {
  const PlatformLantern({
    super.key,
    required this.icon,
    required this.burns,
    this.wire = 10,
    this.height = 56,
  });

  /// The lantern of an alert of this [severity], burning as bright as the alert presses.
  PlatformLantern.of(String severity,
      {super.key, bool isLit = true, this.wire = 10, this.height = 56})
      : icon = PlatformSeverityStyle.icon(severity),
        burns =
            isLit ? _brightness(PlatformSeverityStyle.urgency(severity)) : 0;

  final IconData icon;

  /// From dark, which is nothing, to full light, which is one.
  final double burns;

  /// How far under its hook it hangs.
  final double wire;
  final double height;

  static double _brightness(LavkooUrgency urgency) => switch (urgency) {
        LavkooUrgency.now => 1,
        LavkooUrgency.soon => .5,
        LavkooUrgency.later || LavkooUrgency.known => .12,
      };

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: burns),
        duration: LavkooMotion.of(context).duration,
        curve: LavkooMotion.curve,
        builder: (BuildContext context, double burning, _) => CustomPaint(
          painter: _Lantern(burning: burning, wire: wire, palette: palette),
          child: SizedBox(
            width: height * .8,
            height: wire + height,
            child: Padding(
              padding: EdgeInsets.only(top: wire + height * .16),
              child: Icon(icon,
                  size: height * .38,
                  color: burning > .8 ? LavkooLight.onSandLamp : palette.text),
            ),
          ),
        ),
      ),
    );
  }
}

class _Lantern extends CustomPainter {
  const _Lantern(
      {required this.burning, required this.wire, required this.palette});

  final double burning;
  final double wire;
  final LavkooPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final double wide = size.width;
    final double high = size.height - wire;
    final double middle = wide / 2;
    final Color metal = palette.accent;
    final Rect glass = Rect.fromLTRB(
        wide * .08, wire + high * .19, wide * .92, wire + high * .9);

    canvas.drawLine(
        Offset(middle, 0),
        Offset(middle, wire + high * .06),
        Paint()
          ..color = metal
          ..strokeWidth = 1.2);
    _glow(canvas, glass);
    _glass(canvas, glass);
    _metal(canvas, glass, middle, wide, high, metal);
  }

  void _glow(Canvas canvas, Rect glass) {
    if (burning < .05) return;
    final double reach = glass.width * (1 + burning * .55);
    canvas.drawCircle(
        glass.center,
        reach,
        Paint()
          ..shader = RadialGradient(colors: <Color>[
            LavkooLight.sandLamp[1].withValues(alpha: .75 * burning),
            LavkooLight.sandLamp[1].withValues(alpha: 0),
          ]).createShader(
              Rect.fromCircle(center: glass.center, radius: reach)));
  }

  void _glass(Canvas canvas, Rect glass) {
    final Path body = _body(glass);
    canvas.drawPath(body, Paint()..color = palette.surface);
    canvas.drawPath(
        body,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              for (final Color colour in LavkooLight.sandLamp)
                colour.withValues(alpha: burning),
            ],
          ).createShader(glass));
    canvas.drawPath(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = burning > .05 ? palette.accent : palette.strongBorder);
  }

  /// Narrow under the cap and wide at the foot.
  static Path _body(Rect glass) {
    final double inset = glass.width * .2;
    final double round = glass.width * .16;

    return Path()
      ..moveTo(glass.left + inset, glass.top)
      ..lineTo(glass.right - inset, glass.top)
      ..quadraticBezierTo(
          glass.right, glass.center.dy, glass.right, glass.bottom - round)
      ..quadraticBezierTo(
          glass.right, glass.bottom, glass.right - round, glass.bottom)
      ..lineTo(glass.left + round, glass.bottom)
      ..quadraticBezierTo(
          glass.left, glass.bottom, glass.left, glass.bottom - round)
      ..quadraticBezierTo(
          glass.left, glass.center.dy, glass.left + inset, glass.top)
      ..close();
  }

  void _metal(Canvas canvas, Rect glass, double middle, double wide,
      double high, Color metal) {
    final Paint paint = Paint()..color = metal;
    void bar(double at, double width, double thick) => canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset(middle, at), width: width, height: thick),
            Radius.circular(thick / 2)),
        paint);

    bar(wire + high * .08, wide * .2, high * .045);
    bar(glass.top - high * .015, wide * .58, high * .07);
    bar(glass.bottom + high * .035, wide * .5, high * .055);
  }

  @override
  bool shouldRepaint(_Lantern old) =>
      old.burning != burning || old.palette != palette || old.wire != wire;
}

/// The lanterns of how much a matter presses, hung on one wire. The one that is chosen burns.
class PlatformLanternRow extends StatelessWidget {
  const PlatformLanternRow(
      {super.key, required this.chosen, required this.onChosen});

  /// A severity, or none for all of them.
  final String? chosen;
  final ValueChanged<String?> onChosen;

  static const double _sag = 16;
  static const double _height = 46;

  @override
  Widget build(BuildContext context) => PlatformChipRow<String?>(
        selected: chosen,
        onSelected: onChosen,
        options: <PlatformChipOption<String?>>[
          PlatformChipOption<String?>(
              value: null,
              label: getTranslated('platform_admin_severity_all', context)!),
          for (final String severity in PlatformSeverity.all)
            PlatformChipOption<String?>(
                value: severity,
                label: PlatformAdminTexts.severity(context, severity)),
        ],
        laidOut: _onTheWire,
        drawnAs: _lantern,
      );

  Widget _onTheWire(List<Widget> lanterns) => Builder(
        builder: (BuildContext context) => CustomPaint(
          painter: _Wire(sag: _sag, colour: LavkooPalette.of(context).accent),
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final Widget lantern in lanterns) Expanded(child: lantern),
              ]),
        ),
      );

  Widget _lantern(PlatformChipOption<String?> option, bool isChosen) {
    final int at = option.value == null
        ? 0
        : PlatformSeverity.all.indexOf(option.value!) + 1;
    final double hook =
        _Wire.fallOf(_sag, (at + .5) / (PlatformSeverity.all.length + 1));

    return Builder(builder: (BuildContext context) {
      final LavkooPalette palette = LavkooPalette.of(context);

      return Padding(
        padding: EdgeInsets.only(top: hook, bottom: 6),
        child: Column(children: <Widget>[
          PlatformLantern(
            icon: option.value == null
                ? Icons.apps_rounded
                : PlatformSeverityStyle.icon(option.value!),
            burns: isChosen ? 1 : 0,
            height: _height,
          ),
          const SizedBox(height: 6),
          Text(option.label,
              textAlign: TextAlign.center,
              style: LavkooType.words(13.5, FontWeight.w700,
                      isChosen ? palette.text : palette.mutedText)
                  .copyWith(height: 1.3)),
        ]),
      );
    });
  }
}

class _Wire extends CustomPainter {
  const _Wire({required this.sag, required this.colour});

  final double sag;
  final Color colour;

  /// How deep the wire hangs at [along], from one end, which is nothing, to the other, which is one.
  static double fallOf(double sag, double along) =>
      4 * along * (1 - along) * sag;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(size.width / 2, sag * 2, size.width, 0),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = colour);

  @override
  bool shouldRepaint(_Wire old) => old.sag != sag || old.colour != colour;
}
