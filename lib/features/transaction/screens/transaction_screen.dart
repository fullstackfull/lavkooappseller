import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_days_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_shimmer_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/features/transaction/domain/models/transaction_model.dart';
import 'package:syriacosmeticsmanger/helper/report_export_helper.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/transaction/controllers/transaction_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/transaction/widgets/transaction_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {


  void _loadData(BuildContext context){
    final TransactionController controller = Provider.of<TransactionController>(context, listen: false);
    controller.getTransactionList(context, 'all','','');
    controller.initMonthTypeList();
    controller.initYearList();
  }

  Future<void> _pickDateRange(BuildContext context, TransactionController controller) async {
    final DateTime now = DateTime.now();
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
      initialDateRange: controller.fromDate != null && controller.toDate != null
          ? DateTimeRange(start: controller.fromDate!, end: controller.toDate!)
          : null,
      helpText: getTranslated('select_date_range', context),
    );
    if (picked != null && context.mounted) {
      await controller.applyDateRange(context, picked.start, picked.end);
    }
  }

  Future<void> _export(BuildContext context, TransactionController controller) async {
    final List<TransactionModel> list = controller.transactionList ?? <TransactionModel>[];
    if (list.isEmpty) return;

    await ReportExportHelper.shareCsv(
      context: context,
      fileNamePrefix: 'transactions',
      headers: <String>[
        getTranslated('id', context) ?? 'ID',
        getTranslated('date', context) ?? 'Date',
        getTranslated('amount', context) ?? 'Amount',
        getTranslated('currency', context) ?? 'Currency',
        getTranslated('status', context) ?? 'Status',
        getTranslated('note', context) ?? 'Note',
      ],
      rows: list.map((TransactionModel t) => <Object?>[
        t.id,
        ReportExportHelper.moment(t.createdAt),
        t.amount,
        t.currencyCode,
        getTranslated(t.approved == 1 ? 'approved' : t.approved == 2 ? 'denied' : 'pending', context),
        t.transactionNote,
      ]).toList(),
    );
  }

  static const Map<int, String> _states = <int, String>{
    0: 'all',
    1: 'pending',
    2: 'approved',
    3: 'denied',
  };

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadData(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionController>(
      builder: (BuildContext context, TransactionController transactions, _) {
        final List<TransactionModel>? list = transactions.transactionList;
        final bool isFiltered =
            transactions.hasDateFilter || transactions.transactionTypeIndex != 0;

        return Scaffold(
          appBar: CustomAppBarWidget(
            title: getTranslated('transactions', context),
            isAction: true,
            isFilter: true,
            widget: IconButton(
              tooltip: getTranslated('export_csv', context),
              onPressed: (list?.isEmpty ?? true)
                  ? null
                  : () => _export(context, transactions),
              icon: const Icon(Icons.ios_share_rounded, size: 21),
            ),
          ),
          body: Column(children: <Widget>[
            const SizedBox(height: 6),
            LavkooChoicesWidget<int>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              choices: <int, String>{
                for (final MapEntry<int, String> state in _states.entries)
                  state.key: getTranslated(state.value, context) ?? '',
              },
              chosen: transactions.transactionTypeIndex,
              onChosen: (int index) => transactions.setIndex(context, index),
            ),
            LavkooDaysWidget(
              from: transactions.fromDate,
              to: transactions.toDate,
              onPick: () => _pickDateRange(context, transactions),
              onClear: () => transactions.applyDateRange(context, null, null),
            ),
            Expanded(
              child: list == null
                  ? const SingleChildScrollView(
                      child: TransactionShimmerWidget())
                  : list.isEmpty
                      ? LavkooEmptyWidget(
                          scene: LavkooScene.receipt,
                          title: getTranslated('no_withdrawals_yet', context)!,
                          note: getTranslated(
                              isFiltered
                                  ? 'nothing_for_this_choice'
                                  : 'withdrawals_will_stand_here',
                              context),
                        )
                      : _list(context, list),
            ),
          ]),
        );
      },
    );
  }

  /// By day, the newest on top as the server sends them.
  Widget _list(BuildContext context, List<TransactionModel> list) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: list.length,
      itemBuilder: (BuildContext context, int index) {
        final DateTime? day = DayNames.dateOnly(list[index].createdAt);
        final bool startsADay = day != null &&
            (index == 0 ||
                day != DayNames.dateOnly(list[index - 1].createdAt));

        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (startsADay)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                      20, index == 0 ? 4 : 14, 20, 8),
                  child: Semantics(
                    header: true,
                    child: Text(DayNames.near(context, day),
                        style: robotoMedium.copyWith(
                            fontSize: 13.5,
                            color: LavkooPalette.of(context).mutedText)),
                  ),
                ),
              TransactionWidget(transactionModel: list[index])
                  .animateListEntrance(index),
            ]);
      },
    );
  }
}
