import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/pos/domain/models/product_scan_refusal_model.dart';
import 'package:syriacosmeticsmanger/features/storefront/domain/models/market_scope.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// Tells the seller that the scanned code belongs to more than one of their products, and what they can do about it.
/// The sheet closes itself before it calls either callback.
Future<void> showAmbiguousCodeSheet({
  required BuildContext context,
  required List<ScanCandidateModel> candidates,
  required bool canChooseCountry,
  required ValueChanged<String> onCountryChosen,
  required VoidCallback onOpenProductList,
}) {
  return showLavkooSheet<void>(
      context,
      (_) => AmbiguousCodeSheetWidget(
            candidates: candidates,
            canChooseCountry: canChooseCountry,
            onCountryChosen: onCountryChosen,
            onOpenProductList: onOpenProductList,
          ));
}

/// One code from which a branch leads to each product that wears it. With [canChooseCountry] the products sit in
/// different countries, so each one can be tapped to scan again for its country. Without it several products share the
/// code inside one country, which no scan can settle: the seller is pointed to the product list instead.
class AmbiguousCodeSheetWidget extends StatelessWidget {
  const AmbiguousCodeSheetWidget({
    super.key,
    required this.candidates,
    required this.canChooseCountry,
    required this.onCountryChosen,
    required this.onOpenProductList,
  });

  final List<ScanCandidateModel> candidates;
  final bool canChooseCountry;
  final ValueChanged<String> onCountryChosen;
  final VoidCallback onOpenProductList;

  @override
  Widget build(BuildContext context) => LavkooSheetWidget(
        title: getTranslated('scan_shared_code_title', context)!,
        actions: <Widget>[
          if (!canChooseCountry)
            FilledButton(
              onPressed: () => _openProductList(context),
              child: Text(getTranslated('scan_open_product_list', context)!,
                  textAlign: TextAlign.center),
            ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              canChooseCountry
                  ? getTranslated('scan_shared_code_choose_country', context)!
                  : getTranslated('scan_shared_code_open_list', context)!,
              style: LavkooType.note.copyWith(
                  height: 1.6, color: LavkooPalette.of(context).secondText),
            ),
            const SizedBox(height: 16),
            if (candidates.isNotEmpty) const _SharedCode(),
            for (final (int place, ScanCandidateModel candidate)
                in candidates.indexed)
              _Branch(
                isLast: place == candidates.length - 1,
                child: _CandidateRowWidget(
                  candidate: candidate,
                  onTap: canChooseCountry && candidate.marketCode != null
                      ? () => _chooseCountry(context, candidate.marketCode!)
                      : null,
                ),
              ),
          ],
        ),
      );

  void _chooseCountry(BuildContext context, String countryCode) {
    Navigator.of(context).pop();
    onCountryChosen(countryCode);
  }

  void _openProductList(BuildContext context) {
    Navigator.of(context).pop();
    onOpenProductList();
  }
}

/// The bars that were read, over the branches that come out of them.
class _SharedCode extends StatelessWidget {
  const _SharedCode();

  @override
  Widget build(BuildContext context) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: CustomPaint(
          size: const Size(132, 36),
          painter: _Bars(LavkooPalette.of(context).text),
        ),
      );
}

class _Bars extends CustomPainter {
  const _Bars(this.ink);

  /// Bars and the room between them, by turns.
  static const List<double> _widths = <double>[
    2, 2, 1, 3, 3, 1, 1, 2, 4, 2, 1, 1, 2, 3, 1, 2, 3, 1, 2, 2, 1, 1, 4, 2, 1,
    3, 2, 1, 1, 2, 3, 2, 1, 1, 2, 2, //
  ];

  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final double unit =
        size.width / _widths.reduce((double sum, double next) => sum + next);
    final Paint bar = Paint()..color = ink;
    double at = 0;
    for (final (int place, double width) in _widths.indexed) {
      if (place.isEven) {
        canvas.drawRect(Rect.fromLTWH(at, 0, width * unit, size.height), bar);
      }
      at += width * unit;
    }
  }

  @override
  bool shouldRepaint(_Bars old) => old.ink != ink;
}

/// The line that leads from the code to one of the products.
class _Branch extends StatelessWidget {
  const _Branch({required this.child, required this.isLast});

  final Widget child;
  final bool isLast;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _BranchLine(
          isLast: isLast,
          isRtl: Directionality.of(context) == TextDirection.rtl,
          color: LavkooPalette.of(context).strongBorder,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: 40, top: 12),
          child: child,
        ),
      );
}

class _BranchLine extends CustomPainter {
  const _BranchLine(
      {required this.isLast, required this.isRtl, required this.color});

  static const double _trunk = 14;
  static const double _bend = 12;
  static const double _end = 40;

  final bool isLast;
  final bool isRtl;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final double middle = (size.height + 12) / 2;
    final Path line = Path()
      ..moveTo(_trunk, 0)
      ..lineTo(_trunk, middle - _bend)
      ..quadraticBezierTo(_trunk, middle, _trunk + _bend, middle)
      ..lineTo(_end, middle);
    if (!isLast) {
      line
        ..moveTo(_trunk, middle - _bend)
        ..lineTo(_trunk, size.height);
    }
    canvas.drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = color);
  }

  @override
  bool shouldRepaint(_BranchLine old) =>
      old.isLast != isLast || old.isRtl != isRtl || old.color != color;
}

class _CandidateRowWidget extends StatelessWidget {
  const _CandidateRowWidget({required this.candidate, required this.onTap});

  final ScanCandidateModel candidate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final BorderRadius borderRadius =
        BorderRadius.circular(Dimensions.radiusDefault);
    final String? countryName = _countryName(context, candidate);
    final bool isChoice = onTap != null;

    return Semantics(
      button: isChoice,
      child: Material(
        color: isChoice ? palette.surface : palette.fill,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: isChoice
              ? BorderSide(color: palette.strongBorder)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: <Widget>[
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(_productName(candidate),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: LavkooType.label
                              .copyWith(height: 1.4, color: palette.text)),
                      if (countryName != null)
                        Text(countryName,
                            style: LavkooType.small.copyWith(
                                fontWeight: FontWeight.w500,
                                color: palette.secondText)),
                    ],
                  ),
                ),
                if (isChoice) ...<Widget>[
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: palette.accent),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }

  String _productName(ScanCandidateModel candidate) {
    if (candidate.name.isNotEmpty) {
      return candidate.name;
    }
    return candidate.id == null ? '-' : '#${candidate.id}';
  }

  String? _countryName(BuildContext context, ScanCandidateModel candidate) {
    return switch (MarketScope.fromCountryCode(candidate.country)) {
      MarketScope.saudiArabia => getTranslated('scan_country_sa', context),
      MarketScope.unitedArabEmirates =>
        getTranslated('scan_country_ae', context),
      MarketScope.kuwait => getTranslated('scan_country_kw', context),
      MarketScope.qatar => getTranslated('scan_country_qa', context),
      MarketScope.bahrain => getTranslated('scan_country_bh', context),
      MarketScope.oman => getTranslated('scan_country_om', context),
      // All Markets, nothing matched, and -- since `MarketScope` became a value object that can carry a market the server lists --
      // any market this build has no `scan_country_*` string for: the country code itself, which is what the row showed before any
      // of these strings existed.
      _ => candidate.country,
    };
  }
}
