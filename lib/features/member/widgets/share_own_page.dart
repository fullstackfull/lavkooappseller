import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/widgets/member_ways.dart';

/// Sends one of the own pages to somebody. The shop is asked for its address first: where it lets its people have links, that is
/// the link that credits this person.
Future<void> shareOwnPage(BuildContext context, String page) async {
  final MemberAnswer answer =
      await context.read<MemberController>().addressToSend(page);
  if (!context.mounted) return;
  final String? address = wordsOf(answer.body['address']);
  if (address == null) return tellMember(context, answer);
  await shareAnAddress(context, address);
}

Future<void> shareAnAddress(BuildContext context, String address) async {
  // An iPad hangs the sheet of the system on what was touched.
  final RenderBox? box = context.findRenderObject() as RenderBox?;
  await SharePlus.instance.share(ShareParams(
      text: address,
      sharePositionOrigin: box == null || !box.hasSize
          ? null
          : box.localToGlobal(Offset.zero) & box.size));
}
