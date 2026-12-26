import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Every page seen before somebody is signed in: the house green with the mark on it, and a slab
/// that rises over it with the one thing to do.
class LavkooGateWidget extends StatelessWidget {
  const LavkooGateWidget({
    super.key,
    required this.title,
    required this.child,
    this.note,
    this.noteUnder,
    this.onBack,
  });

  final String title;
  final String? note;

  /// Said under the note in stronger letters: the number a code was sent to.
  final String? noteUnder;
  final VoidCallback? onBack;
  final Widget child;

  static const double _head = 168;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final double top = MediaQuery.paddingOf(context).top;
    const LavkooPalette night = LavkooPalette.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: palette.background,
        body: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints room) =>
              Stack(children: <Widget>[
            Container(
              height: _head + top + 60,
              clipBehavior: Clip.hardEdge,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[Color(0xFF114032), Color(0xFF053522)],
                ),
              ),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: ExcludeSemantics(
                  child: Transform.translate(
                    offset: const Offset(0, -24),
                    child: Opacity(
                      opacity: .07,
                      child: SvgPicture.asset(
                          'assets/svg/lavkoo-monogram-ivory.svg',
                          width: 300),
                    ),
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              child: Column(children: <Widget>[
                SizedBox(
                  height: _head + top,
                  child: Padding(
                    padding: EdgeInsets.only(top: top),
                    child: Stack(children: <Widget>[
                      const Center(
                          child: Hero(
                              tag: 'logo',
                              child:
                                  LavkooLogoWidget(height: 58, onDark: true))),
                      if (onBack != null)
                        PositionedDirectional(
                          start: 8,
                          top: 4,
                          child: IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .backButtonTooltip,
                            onPressed: onBack,
                            icon: Icon(Icons.arrow_back_ios, color: night.text),
                          ),
                        ),
                    ]),
                  ),
                ),
                Container(
                  width: double.infinity,
                  constraints: BoxConstraints(
                      minHeight: (room.maxHeight - _head - top).clamp(0, 5000)),
                  decoration: BoxDecoration(
                    color: palette.background,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  padding: EdgeInsets.fromLTRB(
                      24, 32, 24, 24 + MediaQuery.paddingOf(context).bottom),
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Semantics(
                            header: true,
                            child: Text(title,
                                style: robotoBold.copyWith(
                                    fontSize: 24, color: palette.text)),
                          ),
                          if (note != null) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(note!,
                                style: robotoRegular.copyWith(
                                    fontSize: 14.5,
                                    height: 1.6,
                                    color: palette.mutedText)),
                          ],
                          if (noteUnder != null)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Text(noteUnder!,
                                  textDirection: TextDirection.ltr,
                                  style: robotoBold.copyWith(
                                      fontSize: 16, color: palette.primary)),
                            ),
                          const SizedBox(height: 24),
                          child,
                        ]),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
