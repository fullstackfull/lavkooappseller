import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/member_answer.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_figures.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// What the pages of a member share. They stand outside the seller's providers, so whatever is opened over the shell is given
/// the controller of the shell.
Future<T?> openForMember<T>(BuildContext context, Widget page) {
  final MemberController desk = context.read<MemberController>();

  return Navigator.of(context).push(MaterialPageRoute<T>(
      builder: (_) => ChangeNotifierProvider<MemberController>.value(
          value: desk, child: page)));
}

Future<T?> askMember<T>(BuildContext context, Widget sheet) {
  final MemberController desk = context.read<MemberController>();

  return showLavkooSheet<T>(
      context,
      (_) => ChangeNotifierProvider<MemberController>.value(
          value: desk, child: sheet));
}

/// Says what became of it. A sign-in that is over is told by the page of the sign-in.
void tellMember(BuildContext context, MemberAnswer answer) {
  if (answer.isOver || !context.mounted) return;
  final String words = answer.isTaken
      ? '${answer.body['message'] ?? ''}'
      : answer.faults.values.firstOrNull ?? answer.why!;
  if (words.isEmpty) return;
  showCustomSnackBarWidget(getTranslated(words, context), context,
      isError: !answer.isTaken,
      sanckBarType: answer.isTaken ? SnackBarType.success : SnackBarType.error);
}

/// An amount with the mark of the currency the server names it in, whatever currency the app works in elsewhere.
String amountForMember(BuildContext context, OwnAmount amount) =>
    PriceConverter.amountOfBalance(
        context, amount.amount, <String>[amount.currency]);

/// A figure as it may be told, or the word for why it is not.
String figureForMember(BuildContext context, OwnFigure figure, int least) =>
    switch (figure.state) {
      OwnFigureIs.counted => (figure.count ?? 0).grouped,
      OwnFigureIs.few => getTranslated('member_fewer_than', context)!
          .replaceFirst('{count}', '$least'),
      OwnFigureIs.kept => getTranslated('member_not_told', context)!,
      OwnFigureIs.uncounted => getTranslated('member_not_counted', context)!,
    };
