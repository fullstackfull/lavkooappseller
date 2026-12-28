import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_motion.dart';

/// What a message says of what was asked.
enum LavkooToastKind { done, warning, refused }

/// A message that floats over the page: a mark, the words and, where a thing can really be taken back,
/// the button that does it.
class LavkooToastWidget extends StatelessWidget {
  const LavkooToastWidget({
    super.key,
    required this.text,
    this.kind = LavkooToastKind.done,
    this.action,
    this.onAction,
  });

  final String text;
  final LavkooToastKind kind;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final (IconData icon, Color tone) = switch (kind) {
      LavkooToastKind.done => (Icons.check_circle_rounded, palette.successMark),
      LavkooToastKind.warning => (Icons.warning_amber_rounded, palette.accent),
      LavkooToastKind.refused => (Icons.error_rounded, palette.errorMark),
    };

    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(minHeight: LavkooShape.touch),
        padding:
            EdgeInsetsDirectional.fromSTEB(16, 4, action == null ? 18 : 6, 4),
        decoration: BoxDecoration(
          color: palette.surfaceOver,
          borderRadius: BorderRadius.circular(LavkooShape.card),
          border: Border.all(color: palette.strongBorder),
          boxShadow: const <BoxShadow>[
            BoxShadow(
                color: Color(0x5C000A06),
                blurRadius: 34,
                spreadRadius: -10,
                offset: Offset(0, 16)),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Icon(icon, size: 22, color: tone),
          const SizedBox(width: 10),
          Flexible(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(text,
                  maxLines: 4,
                  style: LavkooType.words(14, FontWeight.w700, palette.text)
                      .copyWith(height: 1.4)),
            ),
          ),
          if (action != null) ...<Widget>[
            const SizedBox(width: 10),
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                  foregroundColor: palette.warning,
                  backgroundColor: palette.fill,
                  minimumSize: const Size(64, 40)),
              child: Text(action!),
            ),
          ],
        ]),
      ),
    );
  }
}

/// Shows a message to the end of its time. It hangs from the top of the screen, where the name of the
/// page stands: there it lies over no row, no price and no button that pays.
SnackBar lavkooMessage(
        {required Widget toast, Duration stays = LavkooMotion.toast}) =>
    SnackBar(
      elevation: 0,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.zero,
      backgroundColor: Colors.transparent,
      behavior: SnackBarBehavior.floating,
      duration: stays,
      content: _HungFromTheTop(child: toast),
    );

/// Tells that something was done and keeps the way back open for a moment. Only for what can really be
/// taken back.
void showLavkooUndo(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger
    ..removeCurrentSnackBar()
    ..showSnackBar(lavkooMessage(
      stays: LavkooMotion.undo,
      toast: LavkooToastWidget(
        text: message,
        action: getTranslated('undo', context),
        onAction: () {
          LavkooHaptics.light();
          messenger.hideCurrentSnackBar();
          onUndo();
        },
      ),
    ));
}

/// Draws the message of a snack bar in the layer above the page. It comes down as the snack bar comes
/// up, goes with it, and can be pushed away upwards.
class _HungFromTheTop extends StatefulWidget {
  const _HungFromTheTop({required this.child});

  final Widget child;

  @override
  State<_HungFromTheTop> createState() => _HungFromTheTopState();
}

class _HungFromTheTopState extends State<_HungFromTheTop> {
  final OverlayPortalController _layer = OverlayPortalController()..show();

  static final Animatable<Offset> _comesDown =
      Tween<Offset>(begin: const Offset(0, -.7), end: Offset.zero)
          .chain(CurveTween(curve: LavkooMotion.curve));

  @override
  Widget build(BuildContext context) {
    final double clock =
        MediaQueryData.fromView(View.of(context)).viewPadding.top;
    // Between two pages it is carried across outside its snack bar.
    final Animation<double>? comesAndGoes =
        context.findAncestorWidgetOfExactType<SnackBar>()?.animation;
    final Animation<double> shown =
        comesAndGoes == null || LavkooMotion.isReducedByDevice(context)
            ? kAlwaysCompleteAnimation
            : comesAndGoes;

    return OverlayPortal(
      controller: _layer,
      overlayChildBuilder: (BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, math.max(clock, 8) + 4, 12, 0),
          child: FadeTransition(
            opacity: shown,
            child: SlideTransition(
              position: shown.drive(_comesDown),
              child: Dismissible(
                key: ObjectKey(widget.child),
                direction: DismissDirection.up,
                resizeDuration: null,
                onDismissed: (_) =>
                    ScaffoldMessenger.of(context).removeCurrentSnackBar(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Semantics(
                      container: true, liveRegion: true, child: widget.child),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
