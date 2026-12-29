import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';

/// What the shop does next with an order: one step from where it stands, and never two.
enum OrderStep {
  accept(
    from: 'pending',
    to: 'confirmed',
    icon: Icons.check_rounded,
    action: 'accept_the_order',
    note: 'accept_the_order_note',
    done: 'order_was_accepted',
    scene: LavkooScene.hourglass,
    strip: LavkooStrip.ringsLink,
  ),
  prepare(
    from: 'confirmed',
    to: 'processing',
    icon: Icons.inventory_2_outlined,
    action: 'start_to_prepare_it',
    note: 'start_to_prepare_it_note',
    done: 'order_is_prepared_now',
    scene: LavkooScene.receipt,
    strip: LavkooStrip.parcelPack,
  ),
  send(
    from: 'processing',
    to: 'out_for_delivery',
    icon: Icons.local_shipping_outlined,
    action: 'send_it_on_its_way',
    note: 'send_it_on_its_way_note',
    done: 'order_is_on_its_way',
    scene: LavkooScene.parcelOpen,
    strip: LavkooStrip.vanDrive,
  ),
  arrive(
    from: 'out_for_delivery',
    to: 'delivered',
    icon: Icons.meeting_room_outlined,
    action: 'confirm_it_arrived',
    note: 'confirm_it_arrived_note',
    done: 'order_has_arrived',
    scene: LavkooScene.van,
    strip: LavkooStrip.doorOpen,
  );

  const OrderStep({
    required this.from,
    required this.to,
    required this.icon,
    required this.action,
    required this.note,
    required this.done,
    required this.scene,
    required this.strip,
  });

  /// The state it is taken from and the one it leads to, as the server names them.
  final String from;
  final String to;
  final IconData icon;

  /// The keys of its words: on the button, what follows from it, and what is true afterwards.
  final String action;
  final String note;
  final String done;
  final LavkooScene scene;
  final LavkooStrip strip;

  /// The step that follows where [order] stands. A sale of the till has none, and an order the platform
  /// delivers leaves the shop once it is prepared.
  static OrderStep? after(Order order) {
    if (order.orderType == 'POS') return null;
    for (final OrderStep step in values) {
      if (step.from != order.orderStatus) continue;
      return step.isOfTheRoad && isDeliveredByThePlatform(order) ? null : step;
    }
    return null;
  }

  bool get isOfTheRoad => this == send || this == arrive;

  static bool isDeliveredByThePlatform(Order order) =>
      order.shippingResponsibility == 'inhouse_shipping';
}
