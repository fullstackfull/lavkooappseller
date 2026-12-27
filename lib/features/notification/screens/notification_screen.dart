import 'package:flutter/cupertino.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/helper/open_outside.dart';
import 'package:syriacosmeticsmanger/features/notification/controllers/notification_controller.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/paginated_list_view_widget.dart';
import 'package:syriacosmeticsmanger/features/notification/domain/models/notification_model.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_widget.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<NotificationController>().getNotificationList(1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(title: getTranslated('notification', context),),
      body: Consumer<NotificationController>(
        builder: (context, notificationController, _) {
          final List<NotificationItem>? notices = notificationController.notificationModel?.notification;

          if (notificationController.notificationModel == null) {
            return RefreshIndicator(
              onRefresh: () => notificationController.getNotificationList(1),
              child: const SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: LavkooBonesWidget(height: 78, count: 7, padding: EdgeInsets.all(16)),
              ),
            );
          }
          if (notices?.isEmpty ?? true) {
            return LavkooEmptyWidget(
              scene: LavkooScene.bell,
              title: getTranslated('no_notifications_yet', context)!,
              note: getTranslated('no_notifications_yet_note', context),
            );
          }

          return RefreshIndicator(
            onRefresh: () => notificationController.getNotificationList(1),
            child: SingleChildScrollView(
              controller: scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: PaginatedListViewWidget(
                scrollController: scrollController,
                onPaginate: (int? offset) async{
                  await notificationController.getNotificationList(offset!);
                },
                totalSize: notificationController.notificationModel?.totalSize,
                offset: notificationController.notificationModel?.offset,
                itemView: ListView.builder(
                  shrinkWrap: true,
                  itemCount: notices!.length,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemBuilder: (context, index) {
                    final DateTime? day = DayNames.dateOnly(notices[index].createdAt);
                    final bool opensADay = day != null &&
                        (index == 0 || DayNames.dateOnly(notices[index - 1].createdAt) != day);

                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (opensADay)
                        Padding(
                          padding: EdgeInsetsDirectional.only(start: 4, top: index == 0 ? 0 : 12, bottom: 8),
                          child: Text(DayNames.near(context, day),
                              style: robotoMedium.copyWith(
                                  fontSize: 13, color: LavkooPalette.of(context).mutedText)),
                        ),
                      NotificationCard(notificationItem: notices[index]).animateListEntrance(index),
                    ]);
                  },
                ),
              ),
            ),
          );
        }
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final NotificationItem notificationItem;
  const NotificationCard({super.key, required this.notificationItem});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final bool isNew = notificationItem.notificationSeenStatus == 0;

    return LavkooCardWidget(
      margin: const EdgeInsets.only(bottom: 8),
      borderColor: isNew ? palette.primary.withValues(alpha: .35) : null,
      onTap: () {
        Provider.of<NotificationController>(context, listen: false).seenNotification(notificationItem.id!);
        showLavkooSheet(context, (_) => NotificationDialog(
            title: notificationItem.title ?? '',
            subTitle: notificationItem.createdAt ?? '',
            description: notificationItem.description,
          ));
      },
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(isNew ? Icons.notifications_active_outlined : Icons.notifications_none_rounded,
            size: 22, color: isNew ? palette.primary : palette.mutedText),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(notificationItem.title ?? '',
                style: (isNew ? robotoBold : robotoMedium).copyWith(fontSize: 15, height: 1.4, color: palette.text)),
            if (notificationItem.description?.isNotEmpty ?? false)
              Text(notificationItem.description!, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: 13, height: 1.5, color: palette.mutedText)),
          ]),
        ),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(DayNames.hour(context, notificationItem.createdAt),
              style: robotoRegular.copyWith(fontSize: 12.5, height: 1.7, color: palette.mutedText)),
          if (isNew) ...[
            const SizedBox(height: 4),
            LavkooPillWidget(text: getTranslated('unread', context)!, color: palette.primary),
          ],
        ]),
      ]),
    );
  }
}


class NotificationDialog extends StatelessWidget {
  final String title;
  final String subTitle;
  final String? description;
  const NotificationDialog({super.key, required this.title, required this.subTitle, this.description});

  Future<void> _visitTheShop(BuildContext context) async {
    final ShopController shops = Provider.of<ShopController>(context, listen: false);
    if (shops.shopModel == null) {
      await shops.getShopInfo();
    }
    if (context.mounted) {
      await openOutside(context, '${AppConstants.baseUrl}/vendor-shop/${shops.shopModel?.slug ?? ''}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle words = robotoRegular.copyWith(fontSize: 14.5, height: 1.65, color: palette.text);

    return LavkooSheetWidget(
      title: '${AppConstants.companyName} $title',
      actions: [
        CustomButtonWidget(btnTxt: '${getTranslated('visit', context)}', onTap: () => _visitTheShop(context)),
      ],
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(DayNames.dayAndHour(context, subTitle),
            style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
        const SizedBox(height: 14),
        if (description?.isNotEmpty ?? false) ...[
          Text(description!, style: robotoMedium.copyWith(fontSize: 14.5, height: 1.65, color: palette.text)),
          const SizedBox(height: 10),
        ],
        Text(getTranslated('notification_message', context)??'', style: words),
        const SizedBox(height: 14),
        LavkooNoticeWidget(
          icon: Icons.info_outline_rounded,
          title: getTranslated('note', context),
          color: palette.primary,
          margin: EdgeInsets.zero,
          child: Text('${getTranslated('notification_note', context)}'),
        ),
      ]),
    );
  }
}
