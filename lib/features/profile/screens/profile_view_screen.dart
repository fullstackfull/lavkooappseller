import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/info_item_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/profile_info.dart';
import 'package:syriacosmeticsmanger/helper/version_helper.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/features/profile/screens/profile_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/widgets/theme_changer_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_face_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/core/animations/app_animations.dart';



class ProfileScreenView extends StatefulWidget {
  const ProfileScreenView({super.key});

  @override
  ProfileScreenViewState createState() => ProfileScreenViewState();
}

class ProfileScreenViewState extends State<ProfileScreenView> {



  @override
  void initState() {
    super.initState();
    if(Provider.of<ProfileController>(context, listen: false).userInfoModel == null) {
      Provider.of<ProfileController>(context, listen: false).getSellerInfo();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(isBackButtonExist: true,title: getTranslated('my_profile', context)),
      body: Consumer<ProfileController>(
        builder: (context, profile, child) {
          final ProfileInfoModel? seller = profile.userInfoModel;
          if (seller == null) {
            return const SingleChildScrollView(physics: NeverScrollableScrollPhysics(), child: LavkooBonesWidget(height: 110, count: 4, padding: EdgeInsets.all(16)));
          }

          final LavkooPalette palette = LavkooPalette.of(context);
          final String name = '${seller.fName} ${seller.lName ?? ''}';

          return ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 28), children: [
            LavkooCardWidget(
              margin: const EdgeInsets.only(bottom: 12),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
              child: Row(children: [
                LavkooFaceWidget(size: 66, name: name, address: seller.imageFullUrl?.path),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(name, maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: robotoBold.copyWith(fontSize: 18, height: 1.35, color: palette.text)),
                    const SizedBox(height: 2),
                    if (seller.phone?.isNotEmpty ?? false)
                      Text(seller.phone!, textDirection: TextDirection.ltr,
                        style: robotoRegular.copyWith(fontSize: 13.5, color: palette.mutedText)),
                    if (seller.email?.isNotEmpty ?? false)
                      Text(seller.email!, maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.ltr,
                          style: robotoRegular.copyWith(fontSize: 13.5, color: palette.mutedText)),
                  ]),
                ),
                const SizedBox(width: 8),
                LavkooIconButtonWidget(
                  icon: Icons.edit_outlined,
                  label: getTranslated('edit_profile', context)!,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
                ),
              ]),
            ).animateSectionEntrance(index: 0),
            InfoItemWidget(seller: seller).animateSectionEntrance(index: 1),
            const SizedBox(height: 20),
            const ThemeChangerWidget().animateSectionEntrance(index: 2),
            Text('${getTranslated('app_version', context)!} ${AppVersion.current}',
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(fontSize: 12.5, color: palette.mutedText)),
          ]);
        },
      ),
    );
  }
}
