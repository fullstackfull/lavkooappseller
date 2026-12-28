import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_apart.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_deed_sheet_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_figure_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_receipt_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_name_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stage_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_stamp_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/bank_info/widgets/bank_info_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_detail_model.dart'
    show DeliveryMan;
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/delivery_man_withdraw_model.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/helper/rider_words.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/rider_money.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_card.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/withdraw/withdraw_who_and_how_much_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The slip of one request to be paid: how much, who asks and what he wrote, the account it goes to, and
/// the two answers.
class WithdrawDetailsScreen extends StatefulWidget {
  const WithdrawDetailsScreen({super.key, this.withdraw, this.index});

  final Withdraws? withdraw;
  final int? index;

  @override
  State<WithdrawDetailsScreen> createState() => _WithdrawDetailsScreenState();
}

class _WithdrawDetailsScreenState extends State<WithdrawDetailsScreen> {
  final TextEditingController noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _read());
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    if (!mounted) return;
    await context
        .read<DeliveryManController>()
        .getDeliveryManWithdrawDetails(context, widget.withdraw!.id);
  }

  void _answer(Widget about, {required bool isApprove}) => askAboutWithdraw(
        context,
        withdraw: widget.withdraw!,
        index: widget.index,
        isApprove: isApprove,
        note: noteController,
        about: about,
      );

  @override
  Widget build(BuildContext context) {
    final DeliveryManController riders = context.watch<DeliveryManController>();
    final DeliveryMan? rider = riders.details?.deliveryMen;
    final Withdraws withdraw = widget.withdraw!;
    final Widget about = WithdrawWhoAndHowMuchWidget(
      name: rider == null
          ? withdraw.rider?.fullName ?? ''
          : riderName(rider.fName, rider.lName),
      address: withdraw.rider?.imageFullUrl?.path,
      withdraw: withdraw,
    );

    return Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('withdraw_details', context)),
      body: RefreshIndicator(
        onRefresh: _read,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: <Widget>[
            _Slip(withdraw: withdraw).animateSectionEntrance(index: 0),
            if (rider == null)
              _unknown(context, riders)
            else ...<Widget>[
              LavkooSectionTitleWidget(
                  title: getTranslated('delivery_man_info', context)!,
                  padding: const EdgeInsets.fromLTRB(4, 22, 4, 12)),
              _WhoAsks(rider: rider, address: withdraw.rider?.imageFullUrl?.path)
                  .animateSectionEntrance(index: 1),
              LavkooSectionTitleWidget(
                  title: getTranslated('where_the_money_goes', context)!,
                  padding: const EdgeInsets.fromLTRB(4, 26, 4, 12)),
              BankInfoWidget(
                name: rider.holderName,
                bank: rider.bankName,
                branch: rider.branch,
                accountNo: rider.accountNo,
              ).animateSectionEntrance(index: 2),
            ],
          ],
        ),
      ),
      bottomNavigationBar: rider == null || withdraw.approved != 0
          ? null
          : LavkooBottomBarWidget(children: <Widget>[
              LavkooGraveButtonWidget(
                  text: getTranslated('deny', context)!,
                  onPressed: () => _answer(about, isApprove: false)),
              FilledButton(
                  onPressed: () => _answer(about, isApprove: true),
                  child: Text(getTranslated('approve', context)!)),
            ]),
    );
  }

  Widget _unknown(BuildContext context, DeliveryManController riders) =>
      riders.isLoading
          ? const LavkooBonesWidget(
              height: 150, count: 2, padding: EdgeInsets.only(top: 22))
          : LavkooUnreadWidget(
              why: getTranslated('something_went_wrong', context),
              again: _read,
              waiting: const SizedBox.shrink());
}

class _Slip extends StatelessWidget {
  const _Slip({required this.withdraw});

  final Withdraws withdraw;

  @override
  Widget build(BuildContext context) => LavkooStageWidget(
        margin: EdgeInsets.zero,
        litBy: withdraw.approved,
        child: Builder(builder: (BuildContext context) {
          final LavkooPalette palette = LavkooPalette.of(context);
          final String said = withdraw.transactionNote?.trim() ?? '';

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooStageNameWidget(
                  '${getTranslated('withdraw_details', context)} '
                  '\u2066#${withdraw.id}\u2069',
                  note: getTranslated('asked_on', context)!.replaceFirst('{day}',
                      DayNames.dayAndHour(context, withdraw.createdAt)),
                  buttons: 0),
              const SizedBox(height: 8),
              LavkooFigureText(
                  RiderMoney.ofRow(
                      context, withdraw.amount, withdraw.currencyCode),
                  size: 46),
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: switch (withdraw.approved) {
                  1 => LavkooStampWidget(
                      words: getTranslated('approved', context)!,
                      icon: Icons.check_rounded),
                  2 => LavkooStampWidget(
                      words: getTranslated('denied', context)!,
                      icon: Icons.close_rounded,
                      color: palette.errorMark),
                  _ => WithdrawAnswerWidget(withdraw: withdraw),
                },
              ),
              if (said.isNotEmpty) ...<Widget>[
                const LavkooDottedLineWidget(height: 30),
                Text(lavkooQuotesApart(said),
                    style: LavkooType.note.copyWith(
                        fontSize: 15, height: 1.5, color: palette.text)),
              ],
            ],
          );
        }),
      );
}

class _WhoAsks extends StatelessWidget {
  const _WhoAsks({required this.rider, required this.address});

  final DeliveryMan rider;

  /// The picture of him.
  final String? address;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String name = riderName(rider.fName, rider.lName);
    final String phone = riderPhone(rider.countryCode, rider.phone);
    final String email = rider.email?.trim() ?? '';
    final TextStyle quiet = LavkooType.note.copyWith(color: palette.secondText);

    return Row(children: <Widget>[
      LavkooFaceWidget(name: name, address: address, size: 58),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: <Widget>[
            LavkooNameText(name,
                maxLines: 2,
                style: LavkooType.title
                    .copyWith(fontSize: 17, color: palette.text)),
            Text(
                phone.isEmpty
                    ? getTranslated('not_given_yet', context)!
                    : lavkooApart(phone),
                style: quiet),
            if (email.isNotEmpty) Text(lavkooApart(email), style: quiet),
          ],
        ),
      ),
      if (email.isNotEmpty)
        LavkooRoundButtonWidget(
          icon: Icons.mail_outline_rounded,
          label: '${getTranslated('email_address', context)} $name',
          onTap: () => openOutside(context, 'mailto:$email'),
        ),
      if (phone.isNotEmpty) ...<Widget>[
        const SizedBox(width: 8),
        LavkooRoundButtonWidget(
          icon: Icons.call_rounded,
          look: LavkooRoundLook.lamp,
          label: '${getTranslated('call', context)} $name',
          onTap: () => openOutside(context, 'tel:$phone'),
        ),
      ],
    ]);
  }
}
