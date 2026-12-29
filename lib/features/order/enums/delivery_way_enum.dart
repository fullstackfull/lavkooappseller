import 'package:syriacosmeticsmanger/features/order/domain/models/order_model.dart';

/// Who brings an order to the door, with the words the server stores for it and the ones it takes.
enum DeliveryWay {
  notDecided(name: 'not_decided_yet'),
  ownCourier(
      name: 'your_delivery_man',
      stored: 'self_delivery',
      sent: 'by_self_delivery_man'),
  company(
      name: 'delivery_company',
      stored: 'third_party_delivery',
      sent: 'third_party_delivery');

  const DeliveryWay({required this.name, this.stored, this.sent});

  final String name;
  final String? stored;
  final String? sent;

  static DeliveryWay of(Order order) {
    for (final DeliveryWay way in values) {
      if (way.stored != null && way.stored == order.deliveryType) return way;
    }
    return order.deliveryManId == null ? notDecided : ownCourier;
  }
}
