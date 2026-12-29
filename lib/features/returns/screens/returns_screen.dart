import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_fair_line_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lazy_paginated_list_view.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/returns/controllers/return_controller.dart';
import 'package:syriacosmeticsmanger/features/returns/enums/return_stand_enum.dart';
import 'package:syriacosmeticsmanger/features/returns/widgets/return_widgets.dart';
import 'package:syriacosmeticsmanger/helper/counted.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Everything that is on its way back to the shelf, the newest first.
class ReturnsScreen extends StatefulWidget {
  const ReturnsScreen({super.key});

  @override
  State<ReturnsScreen> createState() => _ReturnsScreenState();
}

class _ReturnsScreenState extends State<ReturnsScreen> {
  static const int _pageSize = 25;

  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ReturnController>().getReturns(clearStatus: true);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: CustomAppBarWidget(title: getTranslated('returns', context)),
        body: Consumer<ReturnController>(
          builder: (BuildContext context, ReturnController returns, _) {
            if (returns.list == null) {
              return LavkooUnreadWidget(
                why: returns.whyNotRead(),
                again: returns.getReturns,
                waiting: const LavkooBonesWidget(
                    height: 176,
                    count: 4,
                    padding: EdgeInsets.fromLTRB(16, 12, 16, 0)),
              );
            }

            return Column(children: <Widget>[
              _Stands(returns: returns),
              const SizedBox(height: 4),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: returns.getReturns,
                  child: returns.returns.isEmpty
                      ? const _NothingComes()
                      : _list(returns),
                ),
              ),
            ]);
          },
        ),
      );

  Widget _list(ReturnController returns) => LazyPaginatedListView(
        scrollController: _scroll,
        totalSize: returns.list!.totalSize,
        offset: returns.page,
        pageSize: _pageSize,
        itemCount: returns.returns.length,
        padding: const EdgeInsets.only(bottom: 28),
        onPaginate: (int page) => returns.getReturns(page: page),
        header: _Head(count: returns.list!.totalSize),
        itemBuilder: (BuildContext context, int index) => ReturnCardWidget(
          key: ValueKey<int>(returns.returns[index].id),
          shipment: returns.returns[index],
        ).animateListEntrance(index),
      );
}

class _Stands extends StatelessWidget {
  const _Stands({required this.returns});

  final ReturnController returns;

  /// Stands for no state at all.
  static const String _all = '';

  @override
  Widget build(BuildContext context) => LavkooChoicesWidget<String>(
        choices: <String, String>{
          _all: getTranslated('all', context)!,
          for (final String status in returns.statuses)
            status: ReturnStand.inWords(context, status),
        },
        chosen: returns.status ?? _all,
        onChosen: (String status) => status == _all
            ? returns.getReturns(clearStatus: true)
            : returns.getReturns(status: status),
      );
}

class _Head extends StatelessWidget {
  const _Head({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: LavkooFairLineWidget(
        words: Text(Counted.returns.inWords(context, count),
            style: LavkooType.title.copyWith(color: palette.text)),
        figure: Text(getTranslated('latest_first', context)!,
            style: LavkooType.small.copyWith(color: palette.mutedText)),
      ),
    );
  }
}

/// It can still be pulled down: something may have been sent back meanwhile.
class _NothingComes extends StatelessWidget {
  const _NothingComes();

  @override
  Widget build(BuildContext context) => const CustomScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        slivers: <Widget>[
          SliverFillRemaining(
            hasScrollBody: false,
            child:
                NoDataScreen(title: 'no_returns_yet', scene: LavkooScene.shelf),
          ),
        ],
      );
}
