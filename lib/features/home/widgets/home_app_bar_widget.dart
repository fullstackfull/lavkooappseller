import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_glass.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo_logo_widget.dart';
import 'package:syriacosmeticsmanger/features/notification/controllers/notification_controller.dart';
import 'package:syriacosmeticsmanger/features/notification/screens/notification_screen.dart';
import 'package:syriacosmeticsmanger/features/storefront/storefront_config.dart';
import 'package:syriacosmeticsmanger/features/storefront/widgets/market_labeled_action.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';

/// The title area of the dashboard: the logo, and the bell of the notifications with the market in front of it while storefronts are on.
class HomeAppBarWidget extends StatelessWidget {
  const HomeAppBarWidget({super.key, this.storefrontsEnabled = StorefrontConfig.enabled});

  /// Whether the market label is part of the title area: only in a build with storefronts on.
  final bool storefrontsEnabled;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return SliverAppBar(
      pinned: true,
      floating: true,
      snap: true,
      centerTitle: false,
      automaticallyImplyLeading: false,
      toolbarHeight: 68,
      titleSpacing: 26,
      flexibleSpace: const SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(10, 6, 10, 6),
          child: LavkooGlass(child: SizedBox.expand()),
        ),
      ),
      title: const LavkooLogoWidget(height: 24),
      actions: [
        MarketLabeledAction(
          enabled: storefrontsEnabled,
          action: Consumer<NotificationController>(
            builder: (context, notificationController, _) {
              final int unread = notificationController.notificationModel?.newNotificationItem ?? 0;

              return Padding(
                padding: const EdgeInsetsDirectional.only(end: Dimensions.paddingSizeSmall),
                child: IconButton(
                  constraints: const BoxConstraints(minWidth: LavkooShape.touch, minHeight: LavkooShape.touch),
                  onPressed: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> const NotificationScreen())),
                  icon: Badge(
                    isLabelVisible: unread > 0,
                    backgroundColor: palette.error,
                    textColor: palette.onPrimary,
                    label: Text('$unread'),
                    child: Icon(CupertinoIcons.bell, color: palette.text),
                  ),
                ),
              );
            }
          ),
        ),
      ],
    );
  }
}
