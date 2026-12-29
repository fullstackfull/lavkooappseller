import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/features/chat/domain/models/chat_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Who is at the other end of a conversation, as the pages call them.
class ChatPerson {
  const ChatPerson._({
    required this.id,
    required this.name,
    required this.address,
    required this.canBeAnswered,
  });

  factory ChatPerson.of(BuildContext context, Chat chat,
          {required bool isCustomer}) =>
      isCustomer
          ? ChatPerson._(
              id: chat.customer?.id ?? -1,
              name: _named(context, chat.customer?.fName, chat.customer?.lName),
              address: chat.customer?.imageFullUrl?.path,
              canBeAnswered: chat.customer != null)
          : ChatPerson._(
              id: chat.deliveryManId,
              name: _named(
                  context, chat.deliveryMan?.fName, chat.deliveryMan?.lName),
              address: chat.deliveryMan?.imageFullUrl?.path,
              canBeAnswered: true);

  final int? id;
  final String name;
  final String? address;

  /// A customer who deleted the account is still named here, and cannot be written to.
  final bool canBeAnswered;

  String get firstName => name.split(' ').first;

  static String _named(BuildContext context, String? first, String? last) {
    final String whole = '${first ?? ''} ${last ?? ''}'.trim();
    return whole.isEmpty ? getTranslated('deleted_account', context)! : whole;
  }
}
