import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/features/addProduct/controllers/digital_product_controller.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:image_picker/image_picker.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/add_product_section_widget.dart';
import 'package:syriacosmeticsmanger/features/addProduct/widgets/product_file_tile_widget.dart';


/// What a buyer of a digital product may look at before paying for it.
class UploadPreviewFileWidget extends StatefulWidget {
  final Product? product;
  const UploadPreviewFileWidget({super.key, this.product});

  @override
  State<UploadPreviewFileWidget> createState() =>
      _UploadPreviewFileWidgetState();
}

class _UploadPreviewFileWidgetState extends State<UploadPreviewFileWidget> {
  @override
  void initState() {
    final String? path = widget.product?.previewFileFullUrl?.path;
    Provider.of<DigitalProductController>(context, listen: false)
        .setPreviewData(path == null || path == '');
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DigitalProductController>(
      builder: (BuildContext context,
          DigitalProductController digitalProductController, _) {
        final bool isKept = !digitalProductController.isPreviewNull;
        final XFile? picked =
            digitalProductController.digitalProductPreview;
        final bool isThere = isKept || picked != null;

        return AddProductSectionWidget(
          title: getTranslated('upload_preview_file', context)!,
          media: 'digital_preview',
          subTitle: getTranslated('file_type_jpg_jpeg', context),
          childrens: <Widget>[
            ProductFileTileWidget(
              label: getTranslated('click_to_add', context)!,
              fileName: !isThere
                  ? null
                  : picked?.name ?? widget.product?.previewFileFullUrl?.key ?? '',
              onPick: isThere
                  ? null
                  : () => digitalProductController.pickFileDigitalProductPreview(),
              isBusy: digitalProductController.isPreviewLoading,
              onRemove: () => digitalProductController.deleteDigitalPreviewFile(
                  isKept ? widget.product?.id : null),
            ),
          ],
        );
      },
    );
  }
}
