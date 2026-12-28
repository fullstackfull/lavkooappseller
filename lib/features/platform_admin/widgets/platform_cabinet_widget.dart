import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// One drawer of a cabinet: what lies in it, and how much of it waits.
class PlatformDrawer {
  const PlatformDrawer(
      {required this.icon,
      required this.name,
      required this.onTap,
      this.count,
      this.isOpen = false});

  final IconData icon;
  final String name;
  final int? count;

  /// Whether it is the one that is being worked at.
  final bool isOpen;
  final VoidCallback onTap;
}

/// A cabinet of drawers, two to a line and one where the letters are large, with its name on the board above them.
class PlatformCabinetWidget extends StatelessWidget {
  const PlatformCabinetWidget(
      {super.key, required this.name, required this.drawers});

  final String name;
  final List<PlatformDrawer> drawers;

  static const double _gap = 5;

  @override
  Widget build(BuildContext context) {
    final bool isLarge = MediaQuery.textScalerOf(context).scale(10) > 13;
    final int across = isLarge ? 1 : 2;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.fromLTRB(8, 11, 8, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: LavkooLight.day.stage),
        borderRadius: BorderRadius.circular(LavkooShape.card),
        border: Border.all(color: LavkooPalette.dark.border),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(name,
                  textAlign: TextAlign.center,
                  style: LavkooType.label
                      .copyWith(color: LavkooPalette.dark.accent)),
            ),
            for (int first = 0; first < drawers.length; first += across)
              Padding(
                padding: EdgeInsets.only(top: first == 0 ? 0 : _gap),
                child: IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _gap,
                      children: <Widget>[
                        for (final PlatformDrawer drawer
                            in drawers.skip(first).take(across))
                          Expanded(child: _Front(drawer)),
                      ]),
                ),
              ),
          ]),
    );
  }
}

/// The front of a drawer with its handle of brass. The one that is worked at is drawn out into the light.
class _Front extends StatelessWidget {
  const _Front(this.drawer);

  final PlatformDrawer drawer;

  @override
  Widget build(BuildContext context) {
    const LavkooPalette palette = LavkooPalette.dark;
    final bool isOpen = drawer.isOpen;
    final Color ink = isOpen ? LavkooLight.onSandLamp : palette.text;
    final BorderRadius corners = BorderRadius.circular(LavkooShape.input);
    final int count = drawer.count ?? 0;

    return Semantics(
      button: true,
      selected: isOpen,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: corners,
          onTap: drawer.onTap,
          child: Ink(
            decoration: BoxDecoration(
              color: isOpen ? null : palette.surfaceAlt.withValues(alpha: .55),
              gradient:
                  isOpen ? LavkooLight.lampOf(LavkooLight.sandLamp) : null,
              borderRadius: corners,
              border: Border.all(
                  color: isOpen ? palette.accentBright : palette.border),
              boxShadow: isOpen
                  ? const <BoxShadow>[
                      BoxShadow(
                          color: Color(0x66000000),
                          blurRadius: 10,
                          offset: Offset(0, 5)),
                    ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 9),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 38),
                      child: Row(children: <Widget>[
                        Icon(drawer.icon,
                            size: 22, color: isOpen ? ink : palette.accent),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(drawer.name,
                              style: LavkooType.words(14, FontWeight.w700, ink)
                                  .copyWith(height: 1.3)),
                        ),
                        if (count > 0) ...<Widget>[
                          const SizedBox(width: 6),
                          Text('$count',
                              style: LavkooType.figure(20,
                                  weight: 400,
                                  color: isOpen ? ink : palette.accent)),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 7),
                    _Handle(color: isOpen ? ink : palette.accent),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: 26,
        height: 4,
        decoration: BoxDecoration(
            color: color.withValues(alpha: .75),
            borderRadius: BorderRadius.circular(2)),
      );
}
