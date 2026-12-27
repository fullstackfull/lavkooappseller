import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/domain/model/top_delivery_man.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/controllers/delivery_man_controller.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/no_data_screen.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/screens/top_delivery_man_screen.dart';
import 'package:syriacosmeticsmanger/features/delivery_man/widgets/top_delivery_man_widget.dart';



class TopDeliveryManViewWidget extends StatelessWidget {
  final bool isMain;
  const TopDeliveryManViewWidget({super.key, this.isMain = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<DeliveryManController>(
      builder: (context, deliveryProvider, child) {
        List<DeliveryMan>? deliveryManList;
        deliveryManList = deliveryProvider.topDeliveryManList;


        return Column(mainAxisSize: MainAxisSize.min, children: [

          if (isMain)
            LavkooSectionTitleWidget(
              title: getTranslated('top_delivery_man', context)!,
              onViewAll: (deliveryManList != null && deliveryManList.length > 4)
                  ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TopDeliveryMAnScreen()))
                  : null,
            ),

          !deliveryProvider.isLoading && deliveryManList != null ? deliveryManList.isNotEmpty ?
          Padding(
            padding: EdgeInsets.fromLTRB(16, isMain ? 0 : 16, 16, 0),
            child: ListView.builder(
              padding: const EdgeInsets.all(0),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: isMain && deliveryManList.length > 4 ? 4: deliveryManList.length,
              itemBuilder: (context, index) {
                return TopDeliveryManWidget(deliveryMan : deliveryManList![index]);
              },
            ),
          ): Padding(padding: EdgeInsets.only(top: isMain ? 0.0 :MediaQuery.of(context).size.height/3),
            child: const NoDataScreen(title: 'no_deliveryman_found', scene: LavkooScene.van),
          ) :const SizedBox.shrink(),

          deliveryProvider.isLoading ? Center(child: Padding(padding: const EdgeInsets.all(Dimensions.iconSizeExtraSmall),
            child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor)),
          )) : const SizedBox.shrink(),

        ]);
      },
    );
  }
}
