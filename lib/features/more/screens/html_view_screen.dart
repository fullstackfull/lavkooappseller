import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/utill/dimensions.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';

class HtmlViewScreen extends StatelessWidget {
  final BusinessPageModel? page;
  const HtmlViewScreen({super.key, required this.page});
  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final String banner = page?.bannerFullUrl?.path ?? '';

    return Scaffold(
      appBar: CustomAppBarWidget(title: page?.title ?? ''),
      body: ListView(padding: const EdgeInsets.all(Dimensions.paddingSizeDefault), children: [
        if (banner.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(LavkooShape.card),
              child: AspectRatio(aspectRatio: 3, child: CustomImageWidget(fit: BoxFit.cover, image: banner)),
            ),
          ),
        LavkooCardWidget(
          child: Html(
            style: {
              'body': Style(margin: Margins.zero, color: palette.text, fontSize: FontSize(15), lineHeight: const LineHeight(1.7)),
              'a': Style(color: palette.primary),
            },
            data: page?.description ?? '',
          ),
        ),
      ]),
    );
  }
}
