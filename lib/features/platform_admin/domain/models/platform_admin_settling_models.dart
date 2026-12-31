import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// The two ends an order can be brought to from the phone, each behind a key of its own.
enum PlatformOrderEnd {
  delivered('delivered', 'delivery', PlatformCapability.orderDelivery),
  cancelled('canceled', 'cancellation', PlatformCapability.orderCancellation);

  const PlatformOrderEnd(this.status, this.path, this.capability);

  /// The status the order has then, in the server's word.
  final String status;

  /// The last part of the address it is read and done at.
  final String path;
  final PlatformCapability capability;
}

/// What the server says of one act on one order: where the order stands, and whether the act can be done now or why not.
///
/// The app decides none of this. An act the server calls impossible is shown with its reason and without a button.
abstract class PlatformOrderAct {
  const PlatformOrderAct(
      {required this.id,
      required this.market,
      required this.status,
      required this.isPossible,
      required this.whyNot});

  final int id;
  final String market;
  final String status;
  final bool isPossible;
  final String? whyNot;
}

/// An order before it is delivered or cancelled, with the money that hangs on it. The amount is the server's own words.
class PlatformOrderEnding extends PlatformOrderAct {
  const PlatformOrderEnding(
      {required super.id,
      required super.market,
      required super.status,
      required super.isPossible,
      required super.whyNot,
      required this.paymentMethod,
      required this.isPaid,
      required this.total});

  factory PlatformOrderEnding.fromJson(Map<String, dynamic> json) =>
      PlatformOrderEnding(
        id: PlatformJson.count(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        status: PlatformJson.string(json['status']) ?? '',
        isPossible: PlatformJson.flag(json['is_possible']),
        whyNot: PlatformJson.string(json['why_not']),
        paymentMethod: PlatformJson.string(json['payment_method']) ?? '',
        isPaid: PlatformJson.flag(json['is_paid']),
        total: PlatformJson.string(json['total']) ?? '',
      );

  final String paymentMethod;
  final bool isPaid;
  final String total;
}

/// Who carries an order, and who of its market could. The names are those the panel offers for the same order.
class PlatformOrderRider extends PlatformOrderAct {
  const PlatformOrderRider(
      {required super.id,
      required super.market,
      required super.status,
      required super.isPossible,
      required super.whyNot,
      required this.riderId,
      required this.riders});

  factory PlatformOrderRider.fromJson(Map<String, dynamic> json) =>
      PlatformOrderRider(
        id: PlatformJson.count(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        status: PlatformJson.string(json['status']) ?? '',
        isPossible: PlatformJson.flag(json['is_possible']),
        whyNot: PlatformJson.string(json['why_not']),
        riderId: PlatformJson.integer(json['rider_id']),
        riders: <int, String>{
          for (final Map<String, dynamic> rider
              in PlatformJson.maps(json['riders']))
            PlatformJson.count(rider['id']):
                PlatformJson.string(rider['name']) ?? '',
        },
      );

  final int? riderId;
  final Map<int, String> riders;
}

/// What a customer wrote about a transfer, for whoever compares it with the account it was sent to.
class PlatformOfflinePayment extends PlatformOrderAct {
  const PlatformOfflinePayment(
      {required super.id,
      required super.market,
      required super.status,
      required super.isPossible,
      required super.whyNot,
      required this.isPaid,
      required this.total,
      required this.said,
      required this.note,
      required this.stamp});

  factory PlatformOfflinePayment.fromJson(Map<String, dynamic> json) =>
      PlatformOfflinePayment(
        id: PlatformJson.count(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        status: PlatformJson.string(json['status']) ?? '',
        isPossible: PlatformJson.flag(json['is_possible']),
        whyNot: PlatformJson.string(json['why_not']),
        isPaid: PlatformJson.flag(json['is_paid']),
        total: PlatformJson.string(json['total']) ?? '',
        said: <(String, String)>[
          for (final Map<String, dynamic> line
              in PlatformJson.maps(json['said']))
            (
              PlatformJson.string(line['name']) ?? '',
              PlatformJson.string(line['value']) ?? ''
            ),
        ],
        note: PlatformJson.string(json['note']),
        stamp: PlatformJson.string(json['stamp']) ?? '',
      );

  final bool isPaid;
  final String total;

  /// The name of each field the customer filled in, and what they wrote there.
  final List<(String, String)> said;
  final String? note;

  /// What was read, for the server to refuse a confirmation of something else.
  final String stamp;
}

/// One thing that was written about a support issue.
class PlatformIssueLine {
  const PlatformIssueLine(
      {required this.id,
      required this.isOfTheDesk,
      required this.text,
      required this.pictures,
      required this.at});

  factory PlatformIssueLine.fromJson(Map<String, dynamic> json) =>
      PlatformIssueLine(
        id: PlatformJson.count(json['id']),
        isOfTheDesk: json['by'] == 'desk',
        text: PlatformJson.string(json['text']) ?? '',
        pictures: PlatformJson.count(json['pictures']),
        at: PlatformJson.moment(json['at']),
      );

  final int id;
  final bool isOfTheDesk;
  final String text;
  final int pictures;
  final DateTime? at;
}

/// What was written about one support issue, the oldest first. Who the customer is, the server does not say.
class PlatformConversation {
  const PlatformConversation(
      {required this.id,
      required this.market,
      required this.subject,
      required this.lastId,
      required this.longest,
      required this.lines});

  factory PlatformConversation.fromJson(Map<String, dynamic> json) =>
      PlatformConversation(
        id: PlatformJson.count(json['id']),
        market: PlatformJson.string(json['market']) ?? '',
        subject: PlatformJson.string(json['subject']),
        lastId: PlatformJson.count(json['last_id']),
        longest: PlatformJson.count(json['longest']),
        lines: PlatformJson.maps(json['lines'])
            .map(PlatformIssueLine.fromJson)
            .toList(),
      );

  final int id;
  final String market;
  final String? subject;

  /// The last thing that was read, which the server compares with the last thing there is before it takes an answer.
  final int lastId;

  /// How many letters an answer may have.
  final int longest;
  final List<PlatformIssueLine> lines;
}
