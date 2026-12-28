import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/features/shipping/controllers/shipping_controller.dart';
import 'package:syriacosmeticsmanger/features/shipping/domain/way_of_charging.dart';
import 'package:syriacosmeticsmanger/features/shipping/widgets/way_of_charging_picture.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// How the shop charges for delivery: the three ways, each drawn and in a sentence, one of them lit.
class ChooseShippingDialogWidget extends StatefulWidget {
  const ChooseShippingDialogWidget({super.key, this.first});

  /// The way that is lit when it opens, instead of the one in use.
  final WayOfCharging? first;

  @override
  State<ChooseShippingDialogWidget> createState() =>
      _ChooseShippingDialogWidgetState();
}

class _ChooseShippingDialogWidgetState
    extends State<ChooseShippingDialogWidget> {
  late WayOfCharging? _chosen = widget.first;
  String? _refusal;

  @override
  void initState() {
    super.initState();
    context.read<ShippingController>().getSelectedShippingMethodType(context);
  }

  Future<void> _save(WayOfCharging way) async {
    setState(() => _refusal = null);
    final SplashController splash = context.read<SplashController>();
    final String? refusal =
        await context.read<ShippingController>().setShippingMethodType(way);
    if (!mounted) return;
    if (refusal != null) return setState(() => _refusal = refusal);

    splash.initConfig();
    Navigator.pop(context);
    showCustomSnackBarWidget(
        getTranslated('shipping_method_updated_successfully', context), context,
        isError: false);
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final ShippingController shipping = context.watch<ShippingController>();
    final WayOfCharging? inUse = shipping.wayInUse;
    final WayOfCharging? chosen = _chosen ?? inUse;

    return LavkooSheetWidget(
      title: getTranslated('choose_shipping', context)!,
      above: _refusal == null
          ? null
          : Text(_refusal!,
              style: LavkooType.note.copyWith(color: palette.error)),
      actions: <Widget>[
        OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(getTranslated('cancel', context)!)),
        LavkooBusyButtonWidget(
          text: getTranslated('charge_this_way', context)!,
          isBusy: shipping.isLoading,
          onPressed: chosen == null || chosen == inUse
              ? null
              : () => _save(chosen),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(getTranslated('select_shipping_method', context)!,
              style: LavkooType.note
                  .copyWith(height: 1.5, color: palette.secondText)),
          const SizedBox(height: 16),
          for (final WayOfCharging way in WayOfCharging.values)
            _Way(
              way: way,
              isChosen: way == chosen,
              isInUse: way == inUse,
              onTap: () => setState(() => _chosen = way),
            ),
        ],
      ),
    );
  }
}

class _Way extends StatelessWidget {
  const _Way(
      {required this.way,
      required this.isChosen,
      required this.isInUse,
      required this.onTap});

  final WayOfCharging way;
  final bool isChosen;
  final bool isInUse;
  final VoidCallback onTap;

  static const EdgeInsets _margin = EdgeInsets.only(bottom: 12);
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(16, 14, 16, 14);

  @override
  Widget build(BuildContext context) {
    final Widget said = Builder(builder: _said);

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isChosen,
      child: isChosen
          ? LavkooStageWidget(
              margin: _margin, padding: _padding, onTap: onTap, child: said)
          : LavkooPaneWidget(
              margin: _margin, padding: _padding, onTap: onTap, child: said),
    );
  }

  Widget _said(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Row(spacing: 16, children: <Widget>[
      WayOfChargingPicture(way: way, width: 104, isLit: isChosen),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: <Widget>[
            Text(getTranslated(way.wire, context)!,
                style: LavkooType.title.copyWith(color: palette.text)),
            Text(getTranslated(way.means, context)!,
                style: LavkooType.note
                    .copyWith(height: 1.5, color: palette.secondText)),
            if (isInUse)
              Text(getTranslated('this_is_how_it_is_now', context)!,
                  style: LavkooType.small.copyWith(color: palette.warning)),
          ],
        ),
      ),
    ]);
  }
}
