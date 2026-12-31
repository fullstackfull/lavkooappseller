import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/features/refund/enums/refund_stand_enum.dart';

/// What a card, a sheet and a page say of one request, so that all of them say it alike.
extension RefundFacts on RefundModel {
  RefundStand get stand => RefundStand.of(status);

  /// Who asks, or null where their account was deleted.
  String? get customerName {
    final String name =
        '${customer?.fName ?? ''} ${customer?.lName ?? ''}'.trim();

    return name.isEmpty ? null : name;
  }

  /// The customer of the till who gave no name has no number of their own.
  bool get canBeReached => !isOfAGuest && customer != null && customer!.id != 0;

  /// What was written with the request, without the spaces around it.
  String get reasonGiven => refundReason?.trim() ?? '';

  String get goodsPhoto => product?.thumbnailFullUrl?.path ?? '';

  List<String> get photos => <String>[
        for (final ImageFullUrl photo
            in imagesFullUrl ?? const <ImageFullUrl>[])
          if (photo.path?.isNotEmpty ?? false) photo.path!,
      ];
}
