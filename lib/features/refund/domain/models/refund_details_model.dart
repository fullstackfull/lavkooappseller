import 'package:syriacosmeticsmanger/data/model/image_full_url.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

class RefundDetailsModel {
  double? productPrice;
  int? quntity;
  double? productTotalDiscount;

  /// What the order took off one piece.
  double get discountOfAPiece =>
      (productTotalDiscount ?? 0) / ((quntity ?? 1) < 1 ? 1 : quntity ?? 1);

  /// What one piece cost in the order, whatever the product costs today.
  double get priceOfAPiece => (productPrice ?? 0) - discountOfAPiece;
  double? productTotalTax;
  double? subtotal;
  double? couponDiscount;
  double? refundAmount;
  List<RefundRequest>? refundRequest;
  List<SecondLook> secondLooks = const <SecondLook>[];

  /// A line may be sent back in parts, each with a request of its own.
  RefundRequest? requestOf(int? refundId) =>
      refundRequest
          ?.where((RefundRequest request) => request.id == refundId)
          .firstOrNull ??
      refundRequest?.firstOrNull;

  SecondLook? secondLookAt(int? refundId) => secondLooks
      .where((SecondLook look) => look.refundId == refundId)
      .firstOrNull;
  DeliverymanDetails? deliverymanDetails;
  double? referralDiscount;

  /// What the shop took off at its till, as a share of this line.
  double? cashierDiscount;

  RefundDetailsModel({
    this.productPrice,
    this.quntity,
    this.productTotalDiscount,
    this.productTotalTax,
    this.subtotal,
    this.couponDiscount,
    this.refundAmount,
    this.refundRequest,
    this.deliverymanDetails,
    this.referralDiscount,
    this.cashierDiscount,
  });

  RefundDetailsModel.fromJson(Map<String, dynamic> json) {
    productPrice = doubleOf(json['product_price']);
    quntity = json['quntity'];
    productTotalDiscount = doubleOf(json['product_total_discount']);
    productTotalTax = doubleOf(json['product_total_tax']);
    subtotal = doubleOf(json['subtotal']);
    couponDiscount = doubleOf(json['coupon_discount']);
    refundAmount = doubleOf(json['refund_amount']);
    if (json['refund_request'] != null) {
      refundRequest = <RefundRequest>[];
      json['refund_request'].forEach((v) {
        refundRequest!.add(RefundRequest.fromJson(v));
      });
    }
    secondLooks = <SecondLook>[
      for (final Object? look
          in json['second_looks'] as List<dynamic>? ?? const <Object?>[])
        SecondLook.fromJson(look as Map<String, dynamic>),
    ];
    deliverymanDetails = json['deliveryman_details'] != null
        ? DeliverymanDetails.fromJson(json['deliveryman_details'])
        : null;

    referralDiscount = (json['referral_discount'] != null)
        ? double.tryParse(json['referral_discount'].toString()) ?? 0.0
        : null;
    cashierDiscount = double.tryParse('${json['cashier_discount']}');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['product_price'] = productPrice;
    data['quntity'] = quntity;
    data['product_total_discount'] = productTotalDiscount;
    data['product_total_tax'] = productTotalTax;
    data['subtotal'] = subtotal;
    data['coupon_discount'] = couponDiscount;
    data['refund_amount'] = refundAmount;
    if (refundRequest != null) {
      data['refund_request'] = refundRequest!.map((v) => v.toJson()).toList();
    }
    if (deliverymanDetails != null) {
      data['deliveryman_details'] = deliverymanDetails!.toJson();
    }
    return data;
  }
}

/// The customer asked the platform to look again at what this shop refused or did not answer.
class SecondLook {
  const SecondLook({
    required this.refundId,
    required this.mayAnswer,
    this.answerUntil,
    this.message,
    this.photos = const <String>[],
    this.shopAnswer,
    this.isOpen = false,
  });

  final int? refundId;
  final bool mayAnswer;
  final String? answerUntil;
  final String? message;
  final List<String> photos;
  final String? shopAnswer;
  final bool isOpen;

  factory SecondLook.fromJson(Map<String, dynamic> json) => SecondLook(
        refundId: json['refund_request_id'],
        mayAnswer: json['may_answer'] == true,
        answerUntil: json['answer_until'],
        message: json['message'],
        photos: <String>[
          for (final Object? photo
              in json['images'] as List<dynamic>? ?? const <Object?>[])
            if (photo is Map<String, dynamic>)
              if (ImageFullUrl.fromJson(photo).path case final String path)
                path,
        ],
        shopAnswer: json['shop_answer'],
        isOpen: json['is_open'] == true,
      );
}

class RefundRequest {
  int? id;
  int? orderDetailsId;
  int? customerId;
  String? status;
  double? amount;
  int? productId;
  int? orderId;
  String? refundReason;
  List<String>? images;
  String? createdAt;
  String? updatedAt;
  String? approvedNote;
  String? rejectedNote;
  String? paymentInfo;
  String? changeBy;
  List<RefundStatus>? refundStatus;

  /// How many go back, or null for all of the line.
  int? quantity;
  bool isExchange = false;
  String? wantedVariant;

  /// The order the other one of an exchange was sent with.
  int? exchangeOrderId;

  RefundRequest(
      {this.id,
      this.orderDetailsId,
      this.customerId,
      this.status,
      this.amount,
      this.productId,
      this.orderId,
      this.refundReason,
      this.images,
      this.createdAt,
      this.updatedAt,
      this.approvedNote,
      this.rejectedNote,
      this.paymentInfo,
      this.changeBy,
      this.refundStatus});

  RefundRequest.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    orderDetailsId = json['order_details_id'];
    customerId = json['customer_id'];
    status = json['status'];
    amount = doubleOf(json['amount']);
    productId = json['product_id'];
    orderId = json['order_id'];
    refundReason = json['refund_reason'];
    if (json['images'] != null) {
      images = json['images'].cast<String>();
    }

    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    approvedNote = json['approved_note'];
    rejectedNote = json['rejected_note'];
    paymentInfo = json['payment_info'];
    changeBy = json['change_by'];
    quantity = json['quantity'];
    isExchange = json['wanted'] == 'exchange';
    wantedVariant = json['wanted_variant'];
    exchangeOrderId = json['exchange_order_id'];
    if (json['refund_status'] != null) {
      refundStatus = <RefundStatus>[];
      json['refund_status'].forEach((v) {
        refundStatus!.add(RefundStatus.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['order_details_id'] = orderDetailsId;
    data['customer_id'] = customerId;
    data['status'] = status;
    data['amount'] = amount;
    data['product_id'] = productId;
    data['order_id'] = orderId;
    data['refund_reason'] = refundReason;
    data['images'] = images;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['approved_note'] = approvedNote;
    data['rejected_note'] = rejectedNote;
    data['payment_info'] = paymentInfo;
    data['change_by'] = changeBy;
    if (refundStatus != null) {
      data['refund_status'] = refundStatus!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class RefundStatus {
  int? id;
  int? refundRequestId;
  String? changeBy;
  int? changeById;
  String? status;
  String? message;
  String? createdAt;
  String? updatedAt;

  RefundStatus(
      {this.id,
      this.refundRequestId,
      this.changeBy,
      this.changeById,
      this.status,
      this.message,
      this.createdAt,
      this.updatedAt});

  RefundStatus.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    refundRequestId = json['refund_request_id'];
    changeBy = json['change_by'];
    if (json['change_by_id'] != null) {
      try {
        changeById = json['change_by_id'];
      } catch (e) {
        changeById = int.parse(json['change_by_id']);
      }
    }

    status = json['status'];
    message = json['message'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['refund_request_id'] = refundRequestId;
    data['change_by'] = changeBy;
    data['change_by_id'] = changeById;
    data['status'] = status;
    data['message'] = message;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class DeliverymanDetails {
  int? id;
  int? sellerId;
  String? fName;
  String? lName;
  String? phone;
  String? email;
  String? identityNumber;
  String? identityType;
  String? identityImage;
  String? image;
  int? isActive;
  String? createdAt;
  String? updatedAt;
  String? fcmToken;
  List<ImageFullUrl>? identityImagesFullUrl;

  DeliverymanDetails(
      {this.id,
      this.sellerId,
      this.fName,
      this.lName,
      this.phone,
      this.email,
      this.identityNumber,
      this.identityType,
      this.identityImage,
      this.image,
      this.isActive,
      this.createdAt,
      this.updatedAt,
      this.fcmToken,
      this.identityImagesFullUrl});

  DeliverymanDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    sellerId = json['seller_id'];
    fName = json['f_name'];
    lName = json['l_name'];
    phone = json['phone'];
    email = json['email'];
    identityNumber = json['identity_number'];
    identityType = json['identity_type'];
    //identityImage = json['identity_image'];
    image = json['image'];
    isActive = json['is_active'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    fcmToken = json['fcm_token'];
    if (json['identity_images_full_url'] != null) {
      identityImagesFullUrl = <ImageFullUrl>[];
      json['identity_images_full_url'].forEach((v) {
        identityImagesFullUrl!.add(ImageFullUrl.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['seller_id'] = sellerId;
    data['f_name'] = fName;
    data['l_name'] = lName;
    data['phone'] = phone;
    data['email'] = email;
    data['identity_number'] = identityNumber;
    data['identity_type'] = identityType;
    data['identity_image'] = identityImage;
    data['image'] = image;
    data['is_active'] = isActive;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['fcm_token'] = fcmToken;
    return data;
  }
}
