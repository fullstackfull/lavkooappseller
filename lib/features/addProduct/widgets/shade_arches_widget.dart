import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_ask_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_grow_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_haptics.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_name_text.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_round_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_select_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/add_product_image_controller.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/product_draft.dart';
import 'package:syriacosmeticsmanger/features/addProduct/domain/models/image_model.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_picture_widget.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/features/product/widgets/product_rack_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The shades of a product, each an arch in its own colour that waits for the picture of this shade.
class ShadeArchesWidget extends StatelessWidget {
  const ShadeArchesWidget({super.key, required this.draft});

  final ProductDraft draft;

  static const double _gap = 12;
  static const double _narrowest = 96;
  static const double _tall = 132;

  @override
  Widget build(BuildContext context) {
    final List<ProductColors> shades = draft.shades;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        LavkooGrowWidget(
          child: shades.isEmpty
              ? const SizedBox(width: double.infinity)
              : LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints room) {
                    final double narrowest =
                        MediaQuery.textScalerOf(context).scale(_narrowest);
                    final int inALine =
                        ((room.maxWidth + _gap) / (narrowest + _gap))
                            .floor()
                            .clamp(1, 4);
                    final double width =
                        (room.maxWidth - _gap * (inALine - 1)) / inALine;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Wrap(
                        spacing: _gap,
                        runSpacing: 16,
                        children: <Widget>[
                          for (final (int place, ProductColors shade)
                              in shades.indexed)
                            SizedBox(
                                width: width,
                                child: _arch(context, place, shade, width)),
                        ],
                      ),
                    );
                  },
                ),
        ),
        _adds(context),
      ],
    );
  }

  ImageModel? _placeOf(int shade) =>
      draft.pictures.imagesWithColor.elementAtOrNull(shade);

  static PictureSource? _pictureIn(ImageModel? place) {
    final String? kept = place?.colorImage?.imageName?.path;

    return place?.image != null
        ? (path: place!.image!.path, address: null)
        : kept == null || kept.isEmpty
            ? null
            : (path: null, address: kept);
  }

  Widget _arch(
      BuildContext context, int place, ProductColors shade, double width) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final PictureSource? picture = _pictureIn(_placeOf(place));
    final String name = ServedWords.ofShade(shade.name ?? '', context);
    final BorderRadius corners = BorderRadius.vertical(
        top: Radius.circular(width / 2), bottom: const Radius.circular(14));

    return Column(children: <Widget>[
      Stack(children: <Widget>[
        LavkooPressWidget(
          onTap: () =>
              draft.pictures.pickImage(ProductPicture.ofAShade, shade: place),
          label: '${getTranslated('picture_of', context)}: $name',
          child: picture == null
              ? _bare(context, shade, width, corners)
              : ProductPictureWidget(picture,
                  width: width, height: _tall, corners: corners),
        ),
        PositionedDirectional(
          bottom: 4,
          end: 4,
          child: LavkooRoundButtonWidget(
            icon: Icons.close_rounded,
            label: '${getTranslated('delete', context)}: $name',
            look: LavkooRoundLook.dark,
            size: 44,
            onTap: () => _takeAway(context, place, picture),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
        ShadeDotWidget(shade: shade, size: 14),
        const SizedBox(width: 7),
        Flexible(
          child: LavkooNameText(name,
              maxLines: 2,
              style: LavkooType.small.copyWith(color: palette.text)),
        ),
      ]),
    ]);
  }

  /// The arch in the colour itself, with the words on a ground on which they can be read over any colour.
  Widget _bare(BuildContext context, ProductColors shade, double width,
          BorderRadius corners) =>
      Container(
        width: width,
        height: _tall,
        decoration: BoxDecoration(
          color: ShadeDotWidget.colourOf(shade),
          borderRadius: corners,
          border: Border.all(color: LavkooPalette.of(context).strongBorder),
        ),
        alignment: const Alignment(0, -.25),
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: LavkooPalette.dark.surface, shape: BoxShape.circle),
          child: Padding(
            padding: const EdgeInsets.all(11),
            child: Icon(Icons.photo_camera_outlined,
                size: 22, color: LavkooPalette.dark.text),
          ),
        ),
      );

  /// First its picture, then the shade itself. A picture the server has is gone there with the touch, so that is asked.
  Future<void> _takeAway(
      BuildContext context, int place, PictureSource? picture) async {
    if (picture == null) {
      LavkooHaptics.selection();
      draft.kinds
        ..removeVariant(context, 0, place, draft.original)
        ..removeColorCode(place);
    } else if (picture.path != null) {
      draft.pictures.removeImage(place, true);
    } else if (draft.isNew) {
      _deleteAtTheServer(place);
    } else {
      await LavkooAskWidget.show(
        context,
        title: getTranslated('delete_this_picture', context)!,
        note: getTranslated('delete_this_picture_note', context)!,
        action: getTranslated('delete', context)!,
        onYes: () => _deleteAtTheServer(place),
      );
    }
  }

  void _deleteAtTheServer(int place) {
    final ImageModel shade = _placeOf(place)!;
    draft.pictures.deleteProductImage(
        '${draft.original!.id}',
        shade.colorImage?.imageName?.key ?? '',
        shade.color?.replaceFirst('#', ''));
  }

  Widget _adds(BuildContext context) {
    final List<ColorList> colours =
        context.read<SplashController>().colorList ?? <ColorList>[];

    return LavkooSelectWidget<ColorList>(
      label: getTranslated('add_a_shade', context)!,
      placeholder: getTranslated('type_color_name', context),
      options: <ColorList, String>{
        for (final ColorList colour in colours)
          colour: ServedWords.ofShade(colour.name ?? '', context),
      },
      chosen: null,
      leadingOf: (ColorList colour) => ShadeDotWidget(
          shade: ProductColors(name: colour.name, code: colour.code), size: 24),
      isTaken: (ColorList colour) =>
          draft.kinds.colorCodeList.contains(colour.code),
      onChosen: (ColorList colour) => draft.kinds
        ..addVariant(context, 0, colour.name, draft.original, true)
        ..addColorCode(colour.code),
    );
  }
}
