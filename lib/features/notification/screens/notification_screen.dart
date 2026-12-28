import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/features/notification/controllers/notification_controller.dart';
import 'package:syriacosmeticsmanger/features/notification/domain/models/notification_model.dart';
import 'package:syriacosmeticsmanger/features/notification/widgets/notice_widget.dart';
import 'package:syriacosmeticsmanger/features/notification/widgets/notification_dialog.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The post of the marketplace, day by day: what is still sealed lies on its own paper.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationController>().getNotificationList(1);
    });
  }

  @override
  void dispose() {
    scrollController.dispose();
    super.dispose();
  }

  void _open(NotificationItem notice) {
    context.read<NotificationController>().seenNotification(notice.id!);
    showLavkooSheet<void>(
      context,
      (_) => NotificationDialog(
          title: notice.title ?? '',
          subTitle: notice.createdAt ?? '',
          description: notice.description,
          imageUrl: notice.imageUrl),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar:
            CustomAppBarWidget(title: getTranslated('notification', context)),
        body: Consumer<NotificationController>(
          builder: (BuildContext context, NotificationController post, _) =>
              RefreshIndicator(
            onRefresh: () => post.getNotificationList(1),
            child: SingleChildScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: _post(context, post),
            ),
          ),
        ),
      );

  Widget _post(BuildContext context, NotificationController post) {
    final NotificationItemModel? read = post.notificationModel;
    if (read == null) {
      return LavkooUnreadWidget(
        why: post.whyNotRead(),
        again: () => post.getNotificationList(1),
        waiting: const LavkooBonesWidget(
            height: 96, count: 6, padding: EdgeInsets.zero),
      );
    }
    final List<NotificationItem> notices =
        read.notification ?? <NotificationItem>[];
    if (notices.isEmpty) {
      return LavkooEmptyWidget(
          scene: LavkooScene.bell,
          title: getTranslated('no_notifications_yet', context)!,
          note: getTranslated('no_notifications_yet_note', context));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(_howManySealed(context, read.newNotificationItem ?? 0),
            style: LavkooType.note
                .copyWith(color: LavkooPalette.of(context).secondText)),
        PaginatedListViewWidget(
          scrollController: scrollController,
          onPaginate: (int? page) async => post.getNotificationList(page!),
          totalSize: read.totalSize,
          offset: read.offset,
          itemView: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              for (final (int at, NotificationItem notice) in notices.indexed)
                ..._withItsDay(context, notice,
                    before: at == 0 ? null : notices[at - 1], at: at),
            ],
          ),
        ),
      ],
    );
  }

  String _howManySealed(BuildContext context, int count) => count == 0
      ? getTranslated('all_notices_read', context)!
      : getTranslated('new_notices', context)!
          .replaceFirst('{count}', '$count');

  List<Widget> _withItsDay(BuildContext context, NotificationItem notice,
      {required NotificationItem? before, required int at}) {
    final DateTime? day = DayNames.dateOnly(notice.createdAt);

    return <Widget>[
      if (day != null && DayNames.dateOnly(before?.createdAt) != day)
        Padding(
          padding: const EdgeInsets.only(top: 22, bottom: 12),
          child: Text(DayNames.near(context, day),
              style: LavkooType.title.copyWith(
                  fontSize: 18, color: LavkooPalette.of(context).text)),
        ),
      NoticeWidget(
        key: ValueKey<int?>(notice.id),
        notice: notice,
        onOpen: () => _open(notice),
      ).animateListEntrance(at),
    ];
  }
}
