import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_photo_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_photos.dart';
import 'package:syriacosmeticsmanger/features/order_details/domain/models/order_details_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// The photographs the courier took at the door, large enough to see what is on them. One is pressed to
/// look at it closely and to go through the others.
class ProofsOfDeliveryWidget extends StatelessWidget {
  const ProofsOfDeliveryWidget({super.key, required this.images});

  final List<VerificationImages> images;

  @override
  Widget build(BuildContext context) {
    final List<String> photos = <String>[
      for (final VerificationImages image in images)
        if (image.imageFullUrl?.path?.isNotEmpty ?? false)
          image.imageFullUrl!.path!,
    ];
    if (photos.isEmpty) return const SizedBox.shrink();
    final String name = getTranslated('completed_service_picture', context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooSectionTitleWidget(
            title: name, padding: const EdgeInsets.fromLTRB(4, 12, 4, 10)),
        SizedBox(
          height: 176,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: photos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) => GestureDetector(
              onTap: () {
                LavkooHaptics.light();
                showLavkooPhotos(context, photos, at: index);
              },
              child: Semantics(
                button: true,
                child: LavkooPhotoWidget(
                  url: photos[index],
                  width: photos.length == 1 ? 280 : 132,
                  height: 176,
                  corners: BorderRadius.circular(20),
                  label: '$name ${index + 1}',
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
