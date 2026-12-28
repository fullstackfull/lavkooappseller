import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/features/order/screens/edit_address_screen.dart';
import 'package:syriacosmeticsmanger/features/order_details/controllers/order_details_controller.dart';
import 'package:syriacosmeticsmanger/features/order_details/widgets/show_on_map_dialog_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Where the order goes, as it is written on its parcel, and under the fold who the bill is made out to.
/// Both can be corrected until the order leaves.
class ParcelLabelWidget extends StatelessWidget {
  const ParcelLabelWidget(
      {super.key, required this.order, required this.isOnlyDigital});

  final Order order;
  final bool isOnlyDigital;

  static const Set<String> _hasLeft = <String>{
    'out_for_delivery',
    'delivered',
    'returned',
  };

  @override
  Widget build(BuildContext context) {
    final BillingAddressData? shipping =
        isOnlyDigital ? null : order.shippingAddressData;
    final BillingAddressData? billing = order.billingAddressData;
    if (shipping == null && billing == null) return const SizedBox.shrink();

    final bool isSame = shipping != null && shipping.id == billing?.id;
    final bool hasMap =
        context.read<SplashController>().configModel?.mapApiStatus == 1 &&
            order.shippingAddressData != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: LavkooPaneWidget(
        corner: LavkooShape.photo,
        padding: EdgeInsets.zero,
        isClipped: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _PostalEdge(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (shipping != null)
                    _Address(
                      title: getTranslated('shipping_address', context)!,
                      address: shipping,
                      isGoingThere: true,
                      onMap: hasMap ? () => _showMap(context) : null,
                      onEdit: _editOf(context, shipping, isBilling: false),
                    ),
                  if (shipping != null && billing != null)
                    const LavkooDottedLineWidget(height: 29),
                  if (billing != null)
                    _Address(
                      title: getTranslated('billing_address', context)!,
                      address: isSame ? null : billing,
                      onEdit: _editOf(context, billing, isBilling: true),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  VoidCallback? _editOf(BuildContext context, BillingAddressData address,
      {required bool isBilling}) {
    if (_hasLeft.contains(order.orderStatus)) return null;

    return () => Navigator.push(
        context,
        MaterialPageRoute<void>(
            builder: (_) => EditAddressScreen(
                  isBilling: isBilling,
                  orderId: order.id.toString(),
                  address: address.address ?? '',
                  city: address.city ?? '',
                  zip: address.zip ?? '',
                  name: address.contactPersonName ?? '',
                  email: address.email ?? '',
                  number: address.phone ?? '',
                  lat: address.latitude ?? '0',
                  lng: address.longitude ?? '0',
                )));
  }

  void _showMap(BuildContext context) {
    final BillingAddressData address = context
        .read<OrderDetailsController>()
        .getAddressForMap(order.shippingAddressData!, order.billingAddressData);

    showLavkooSheet<void>(
        context, (_) => ShowOnMapDialogWidget(billingAddressData: address));
  }
}

class _Address extends StatelessWidget {
  const _Address({
    required this.title,
    required this.address,
    required this.onEdit,
    this.isGoingThere = false,
    this.onMap,
  });

  final String title;

  /// Null where it is the address the order goes to.
  final BillingAddressData? address;
  final VoidCallback? onEdit;
  final bool isGoingThere;
  final VoidCallback? onMap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title,
                    style: LavkooType.note.copyWith(color: palette.mutedText)),
                const SizedBox(height: 2),
                Text(
                    address == null
                        ? getTranslated('same_as_shipping_address', context)!
                        : address!.contactPersonName ?? '',
                    style: isGoingThere
                        ? LavkooType.title.copyWith(color: palette.text)
                        : LavkooType.label.copyWith(color: palette.text)),
              ],
            ),
          ),
          if (onMap != null)
            LavkooRoundButtonWidget(
              icon: Icons.map_outlined,
              label: getTranslated('show_on_map', context)!,
              onTap: onMap,
            ),
          if (onEdit != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: LavkooRoundButtonWidget(
                icon: Icons.edit_location_alt_outlined,
                label: '${getTranslated('edit', context)} $title',
                onTap: onEdit,
              ),
            ),
        ]),
        if (address != null)
          _Lines(address: address!, isGoingThere: isGoingThere),
      ],
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines({required this.address, required this.isGoingThere});

  final BillingAddressData address;
  final bool isGoingThere;

  bool _has(String? part) =>
      part != null && part.trim().isNotEmpty && part != 'null';

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        LavkooType.note.copyWith(height: 1.55, color: palette.secondText);
    final String? kind = _kind(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (_has(address.address)) Text(address.address!, style: quiet),
        if (_has(address.phone))
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SelectableText(address.phone!,
                textDirection: TextDirection.ltr, style: quiet),
          ),
        if (_has(address.city) || _has(address.zip))
          Padding(
            padding: EdgeInsets.only(top: isGoingThere ? 8 : 0),
            child: LavkooFairLineWidget(
              words: Text(address.city ?? '',
                  style: isGoingThere
                      ? LavkooType.words(22, FontWeight.w800, palette.text)
                      : quiet),
              figure: _has(address.zip)
                  ? LavkooFigureText(address.zip!,
                      size: isGoingThere ? 22 : 15, color: palette.text)
                  : const SizedBox.shrink(),
            ),
          ),
        Wrap(spacing: 12, children: <Widget>[
          if (_has(address.country))
            Text(address.country!,
                style: quiet.copyWith(color: palette.mutedText)),
          if (_has(kind))
            Text(kind!, style: quiet.copyWith(color: palette.mutedText)),
        ]),
      ],
    );
  }

  /// Home, office, or whatever the customer called the place.
  String? _kind(BuildContext context) {
    final String key = 'place_${address.addressType?.toLowerCase()}';
    final String? name = getTranslated(key, context);
    return name == key ? address.addressType : name;
  }
}

/// The slanted stripes along the edge of what goes by post.
class _PostalEdge extends StatelessWidget {
  const _PostalEdge();

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return ExcludeSemantics(
      child: SizedBox(
        height: 9,
        child: CustomPaint(
            painter:
                _Stripes(first: palette.accent, second: palette.successMark)),
      ),
    );
  }
}

class _Stripes extends CustomPainter {
  const _Stripes({required this.first, required this.second});

  final Color first;
  final Color second;

  static const double _wide = 15;
  static const double _gap = 9;

  @override
  void paint(Canvas canvas, Size size) {
    bool isFirst = true;
    for (double x = -size.height; x < size.width; x += _wide + _gap) {
      canvas.drawPath(
          Path()
            ..moveTo(x + size.height, 0)
            ..lineTo(x + size.height + _wide, 0)
            ..lineTo(x + _wide, size.height)
            ..lineTo(x, size.height)
            ..close(),
          Paint()..color = isFirst ? first : second);
      isFirst = !isFirst;
    }
  }

  @override
  bool shouldRepaint(_Stripes old) =>
      old.first != first || old.second != second;
}
