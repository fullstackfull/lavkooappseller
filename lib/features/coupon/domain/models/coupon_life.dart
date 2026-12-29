import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/coupon/domain/models/coupon_model.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';

/// Whether a coupon can be used today, by its days alone.
enum CouponLife {
  notBegun('not_begun_yet'),
  running('works_now'),
  over('its_time_is_over');

  const CouponLife(this.word);

  final String word;

  static CouponLife of(Coupons coupon, {DateTime? today}) {
    final DateTime now = DateUtils.dateOnly(today ?? DateTime.now());
    final DateTime? from = DayNames.dateOnly(coupon.startDate);
    final DateTime? to = DayNames.dateOnly(coupon.expireDate);

    if (from != null && from.isAfter(now)) return CouponLife.notBegun;
    if (to != null && to.isBefore(now)) return CouponLife.over;
    return CouponLife.running;
  }
}
