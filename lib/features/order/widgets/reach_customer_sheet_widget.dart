import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pane_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_facts.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_light.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The ways to whoever placed an order. Only those there are: an order without a mail address offers none.
class ReachCustomerSheetWidget extends StatelessWidget {
  const ReachCustomerSheetWidget({super.key, required this.order});

  final Order order;

  static Future<void> show(BuildContext context, Order order) =>
      showLavkooSheet<void>(
          context, (_) => ReachCustomerSheetWidget(order: order));

  static Uri mailTo(String email) => Uri(
      scheme: 'mailto',
      path: email,
      query: Uri.encodeFull('subject=Support&body='));

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = order.customerName(context) ?? '';
    final String phone = order.customerPhone;
    final String email = order.customerEmail;

    return LavkooSheetWidget(
      title: getTranslated('reach_the_customer', context)!,
      child: Column(children: <Widget>[
        Row(children: <Widget>[
          LavkooFaceWidget(
              name: name,
              address: order.customer?.imageFullPath?.path,
              size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    style: LavkooType.title
                        .copyWith(height: 1.3, color: palette.text)),
                Text('${getTranslated('order', context)} ${order.id}',
                    style: LavkooType.note.copyWith(color: palette.secondText)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 18),
        if (phone.isNotEmpty)
          _Way(
            icon: Icons.call_outlined,
            name: getTranslated('call', context)!,
            to: phone,
            isLit: true,
            onTap: () => openOutside(context, 'tel:$phone'),
          ),
        if (email.isNotEmpty)
          _Way(
            icon: Icons.mail_outline_rounded,
            name: getTranslated('email', context)!,
            to: email,
            isLit: phone.isEmpty,
            onTap: () => openOutside(context, '${mailTo(email)}'),
          ),
      ]),
    );
  }
}

class _Way extends StatelessWidget {
  const _Way({
    required this.icon,
    required this.name,
    required this.to,
    required this.isLit,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String to;

  /// The nearest way burns, the other waits beside it.
  final bool isLit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final Color ink = isLit ? LavkooLight.onSandLamp : palette.text;

    return Semantics(
      button: true,
      child: LavkooPaneWidget(
        kind: isLit ? LavkooPaneKind.lamp : LavkooPaneKind.pane,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
        onTap: onTap,
        child: Row(children: <Widget>[
          Icon(icon, size: 24, color: ink),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: LavkooType.label.copyWith(color: ink)),
                Text(to,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LavkooType.figure(16, weight: 400, color: ink)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
