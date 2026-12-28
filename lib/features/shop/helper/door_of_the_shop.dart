import 'package:syriacosmeticsmanger/features/shop/domain/models/shop_model.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';

/// How a customer finds the door of the shop.
enum ShopDoor { open, closed, away, awaySoon }

/// Reads from what the server keeps of a shop whether its customers can order in it.
extension DoorOfTheShop on ShopModel {
  /// The model keeps "is not closed for now" under the name the server has for the opposite.
  bool get isOpen => temporaryClose ?? false;

  /// The page of the shop on the website, as customers see it.
  String get pageOnTheWebsite =>
      '${AppConstants.baseUrl}/vendor-shop/${slug ?? ''}';

  bool get isAwayUntilItSays => vacationDurationType == 'until_change';

  ShopDoor doorAt(DateTime now) {
    if (!isOpen) return ShopDoor.closed;
    if (!(vacationStatus ?? false)) return ShopDoor.open;
    if (isAwayUntilItSays) return ShopDoor.away;

    final DateTime? from = DateTime.tryParse(vacationStartDate ?? '');
    final DateTime? to = DateTime.tryParse(vacationEndDate ?? '');
    if (to != null && to.isBefore(now)) return ShopDoor.open;

    return from != null && from.isAfter(now)
        ? ShopDoor.awaySoon
        : ShopDoor.away;
  }
}
