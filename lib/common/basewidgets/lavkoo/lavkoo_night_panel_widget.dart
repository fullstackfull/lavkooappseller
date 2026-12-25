import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_theme.dart';

/// The one dark panel of a page, for the figure the page is opened for: forest green with the double-O
/// monogram pressed into it. Everything inside wears the night colours, by day as well.
class LavkooNightPanelWidget extends StatelessWidget {
  const LavkooNightPanelWidget({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    const LavkooPalette night = LavkooPalette.dark;
    final BorderRadius corners = BorderRadius.circular(LavkooShape.glass);

    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corners,
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: <Color>[Color(0xFF114032), Color(0xFF053522)],
          ),
          border: Border.all(color: night.accent.withValues(alpha: .35)),
          boxShadow: <BoxShadow>[
            BoxShadow(
                color: Colors.black.withValues(alpha: .14),
                blurRadius: 28,
                offset: const Offset(0, 12)),
          ],
        ),
        child: ClipRRect(
          borderRadius: corners,
          child: Stack(children: <Widget>[
            PositionedDirectional(
              end: -26,
              top: -20,
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: .06,
                  child: SvgPicture.asset(
                      'assets/svg/lavkoo-monogram-ivory.svg',
                      width: 190),
                ),
              ),
            ),
            Theme(
              data: lavkooTheme(Brightness.dark,
                  languageCode: LavkooType.languageCode),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: night.text),
                    child: Padding(padding: padding, child: child),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
