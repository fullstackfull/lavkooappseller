import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/data/model/response/base/api_response.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/helper/email_checker.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/shop_image_rules.dart';

/// What the application for a shop asks for, in the order its two sheets ask it, with the name the server gives each.
enum AskedOfAShop {
  email('email'),
  phone('phone'),
  password('password'),
  confirmPassword('confirm_password'),
  banner('banner'),
  logo('logo'),
  shopName('shop_name'),
  shopAddress('shop_address'),
  secondaryBanner('bottom_banner'),
  picture('image'),
  firstName('f_name'),
  lastName('l_name'),
  taxNumber('tax_identification_number', canFollow: true),
  taxExpiry('tin_expire_date', canFollow: true),
  certificate('tin_certificate', canFollow: true);

  const AskedOfAShop(this.atTheServer, {this.canFollow = false});

  final String atTheServer;

  /// The tax papers may be left out and added to the shop later.
  final bool canFollow;

  bool get isOfTheAccount => index < banner.index;
}

/// The file of somebody who wants to open a shop: how full it is, and what is still wrong with it.
class FileOfANewShop {
  const FileOfANewShop(this.typed, {required this.lacksTheSecondBanner});

  final AuthController typed;

  /// Only some platforms ask for a second banner.
  final bool lacksTheSecondBanner;

  static bool _isAsked(AskedOfAShop asked) =>
      !asked.canFollow &&
      (asked != AskedOfAShop.secondaryBanner ||
          ShopImageRules.inRegistration(ShopImageSlot.secondaryBanner).isAsked);

  static List<AskedOfAShop> get all =>
      AskedOfAShop.values.where(_isAsked).toList();

  int get filled =>
      all.where((AskedOfAShop asked) => _faultOf(asked) == null).length;

  bool isFull({required bool isOfTheAccount}) => all
      .where((AskedOfAShop asked) => asked.isOfTheAccount == isOfTheAccount)
      .every((AskedOfAShop asked) => _faultOf(asked) == null);

  /// What is wrong with one sheet of the file, each fault under what it is wrong with.
  Map<AskedOfAShop, String> faults(BuildContext context,
          {required bool isOfTheAccount}) =>
      <AskedOfAShop, String>{
        for (final AskedOfAShop asked in all)
          if (asked.isOfTheAccount == isOfTheAccount)
            if (_faultOf(asked) case final String fault)
              asked: getTranslated(fault, context)!,
      };

  String? _faultOf(AskedOfAShop asked) => switch (asked) {
        AskedOfAShop.email => _wrongWithTheEmail(_of(typed.emailController)),
        AskedOfAShop.phone => _wrongWithThePhone(_of(typed.phoneController)),
        AskedOfAShop.password =>
          _wrongWithThePassword(_of(typed.passwordController)),
        AskedOfAShop.confirmPassword => _wrongWithTheSecond(
            _of(typed.passwordController),
            _of(typed.confirmPasswordController)),
        AskedOfAShop.banner =>
          typed.shopBanner == null ? 'shop_banner_is_required' : null,
        AskedOfAShop.logo =>
          typed.shopLogo == null ? 'shop_logo_is_required' : null,
        AskedOfAShop.shopName =>
          _missing(typed.shopNameController, 'shop_name_is_required'),
        AskedOfAShop.shopAddress =>
          _missing(typed.shopAddressController, 'shop_address_is_required'),
        AskedOfAShop.secondaryBanner =>
          lacksTheSecondBanner ? 'secondary_banner_is_required' : null,
        AskedOfAShop.picture =>
          typed.sellerProfileImage == null ? 'profile_image_is_required' : null,
        AskedOfAShop.firstName =>
          _missing(typed.firstNameController, 'first_name_is_required'),
        AskedOfAShop.lastName =>
          _missing(typed.lastNameController, 'last_name_is_required'),
        AskedOfAShop.taxNumber ||
        AskedOfAShop.taxExpiry ||
        AskedOfAShop.certificate =>
          null,
      };

  static String _of(TextEditingController words) => words.text.trim();

  static String? _missing(TextEditingController words, String fault) =>
      _of(words).isEmpty ? fault : null;

  static String? _wrongWithTheEmail(String email) => email.isEmpty
      ? 'email_is_required'
      : EmailChecker.isNotValid(email)
          ? 'email_is_ot_valid'
          : null;

  static String? _wrongWithThePhone(String phone) => phone.isEmpty
      ? 'phone_is_required'
      : phone.length < 8
          ? 'phone_number_is_not_valid'
          : null;

  String? _wrongWithThePassword(String password) => password.isEmpty
      ? 'password_is_required'
      : password.length < 8
          ? 'password_minimum_length_is_6'
          : typed.isPasswordValid()
              ? null
              : 'enter_valid_password';

  static String? _wrongWithTheSecond(String password, String second) =>
      second.isEmpty
          ? 'confirm_password_is_required'
          : password == second
              ? null
              : 'password_is_mismatch';
}

/// Why the platform did not take a file: what it says about single fields, and the reason where it is about none of them. The body
/// may be a list of faults, one sentence, or the page of a proxy.
class RefusedFile {
  const RefusedFile(this.faults, this.reason);

  factory RefusedFile.of(ApiResponse answer) {
    final Object? said = _read(answer.response?.data);
    final Object? message = said is Map ? said['message'] : null;
    final Object? list = message is List
        ? message
        : said is Map
            ? said['errors']
            : null;
    final Map<String, String> byName = <String, String>{
      if (list is List)
        for (final Object? fault in list)
          if (fault is Map && fault['message'] != null)
            '${fault['code']}': '${fault['message']}',
    };
    final Object? otherwise = answer.error;

    return RefusedFile(
      <AskedOfAShop, String>{
        for (final AskedOfAShop asked in AskedOfAShop.values)
          if (byName[asked.atTheServer] case final String fault) asked: fault,
      },
      message is String && message.isNotEmpty
          ? message
          : byName.isNotEmpty
              ? byName.values.first
              : otherwise is String && otherwise.isNotEmpty
                  ? otherwise
                  : null,
    );
  }

  final Map<AskedOfAShop, String> faults;
  final String? reason;

  static Object? _read(Object? body) {
    if (body is! String) return body;
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }
}
