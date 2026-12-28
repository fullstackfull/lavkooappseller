import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// Every page seen before somebody is signed in: the shop by night, one thing standing in the light on its counter that says what
/// the page is about, and under the edge of the counter the one thing to do. What stands there goes while somebody is typing.
class LavkooGateWidget extends StatelessWidget {
  const LavkooGateWidget({
    super.key,
    required this.title,
    required this.child,
    this.standing = const LavkooSceneWidget(LavkooScene.door, size: height),
    this.plate,
    this.note,
    this.noteUnder,
    this.onBack,
  });

  final String title;
  final String? note;

  /// What stands on the counter, [height] high.
  final Widget standing;

  /// The words on the plate under the mark, where the door is not the one of a shop.
  final String? plate;

  /// Said under the note in stronger letters: the number a code was sent to.
  final String? noteUnder;
  final VoidCallback? onBack;
  final Widget child;

  static const double height = 156;

  /// Lower before the door of the platform, whose form is the longest.
  static const double _low = 100;
  static const double _bar = 64;
  static const double _plate = 38;

  /// How far what stands there stands in from the edge of the counter.
  static const double _in = 16;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: palette.background,
        body: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: isTyping ? 0 : 1),
          duration: LavkooMotion.isReducedByDevice(context)
              ? Duration.zero
              : LavkooMotion.lightOut,
          curve: LavkooMotion.travel,
          builder: (BuildContext context, double open, _) =>
              _page(context, palette, open),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, LavkooPalette palette, double open) {
    final double above = MediaQuery.paddingOf(context).top +
        _bar +
        (plate == null ? 0 : _plate);
    final double stands = plate == null ? height : _low;
    final double head = above + (stands - _in) * open;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints room) => Stack(children: <
          Widget>[
        _TheNight(height: head + 60, isOfThePlatform: plate != null),
        SingleChildScrollView(
          child: Stack(children: <Widget>[
            Column(children: <Widget>[
              SizedBox(height: head, child: _above(context)),
              _counter(context, palette, least: room.maxHeight - head),
            ]),
            Positioned(
              top: above,
              left: 0,
              right: 0,
              height: stands * open,
              child: ExcludeSemantics(
                child: Opacity(
                    opacity: open,
                    child: Center(
                        child: FittedBox(
                            child:
                                SizedBox(height: height, child: standing)))),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _above(BuildContext context) => SafeArea(
        bottom: false,
        child: Stack(children: <Widget>[
          Align(
            alignment: Alignment.topCenter,
            child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              const SizedBox(height: 12),
              const Hero(
                  tag: 'logo',
                  child: LavkooLogoWidget(height: 40, onDark: true)),
              if (plate != null) _Plate(words: plate!),
            ]),
          ),
          if (onBack != null)
            PositionedDirectional(
              start: 8,
              top: 6,
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_ios, color: LavkooPalette.dark.text),
              ),
            ),
        ]),
      );

  Widget _counter(BuildContext context, LavkooPalette palette,
          {required double least}) =>
      Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: least.clamp(0, 5000)),
        decoration: BoxDecoration(
          color: palette.background,
          gradient: RadialGradient(
            center: Alignment.topCenter,
            radius: 1.1,
            colors: <Color>[
              Color.alphaBlend(
                  LavkooLight.of(context).fieldAbove, palette.background),
              palette.background,
            ],
          ),
          border: Border(
              top: BorderSide(
                  color: LavkooPalette.dark.accent.withValues(alpha: .7),
                  width: 2)),
        ),
        padding: EdgeInsets.fromLTRB(
            24, 34, 24, 24 + MediaQuery.paddingOf(context).bottom),
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text(title,
                      style: LavkooType.pageTitle
                          .copyWith(height: 1.3, color: palette.text)),
                ),
                if (note != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(note!,
                      style: LavkooType.note.copyWith(
                          fontSize: 15,
                          height: 1.6,
                          color: palette.secondText)),
                ],
                if (noteUnder != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(noteUnder!,
                        textDirection: TextDirection.ltr,
                        style: LavkooType.words(
                            17, FontWeight.w800, palette.text)),
                  ),
                const SizedBox(height: 24),
                child,
              ]),
        ),
      );
}

/// The words of a house that is not a shop, engraved on brass.
class _Plate extends StatelessWidget {
  const _Plate({required this.words});

  final String words;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          gradient: LavkooLight.lampOf(LavkooLight.sandLamp),
        ),
        child: Text(words,
            style: LavkooType.words(
                13, FontWeight.w800, LavkooLight.onSandLamp)),
      );
}

/// The shop by night: its walls, the mark in them, and the light that falls on the counter.
class _TheNight extends StatelessWidget {
  const _TheNight({required this.height, required this.isOfThePlatform});

  final double height;
  final bool isOfThePlatform;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isOfThePlatform
                  ? LavkooLight.night.ground
                  : LavkooLight.day.stage,
            ),
          ),
          child: Stack(fit: StackFit.expand, children: <Widget>[
            PositionedDirectional(
              end: -70,
              top: -34,
              width: 300,
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: .06,
                  child:
                      SvgPicture.asset('assets/svg/lavkoo-monogram-ivory.svg'),
                ),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: isOfThePlatform
                      ? Alignment.topCenter
                      : const Alignment(0, .7),
                  radius: .72,
                  colors: <Color>[
                    LavkooPalette.dark.accent
                        .withValues(alpha: isOfThePlatform ? .22 : .3),
                    LavkooPalette.dark.accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ]),
        ),
      );
}
