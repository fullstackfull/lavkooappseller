import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_paper_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pick_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/textfeild/custom_text_feild_widget.dart';
import 'package:syriacosmeticsmanger/features/product_details/widgets/product_details_widget.dart';
import 'package:syriacosmeticsmanger/features/shop/controllers/shop_controller.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// The tax number of the shop as the paper it stands on: the number, how long it holds, and the
/// certificate pinned to it.
class TaxPaperWidget extends StatelessWidget {
  const TaxPaperWidget({super.key, required this.shops, required this.number});

  final ShopController shops;
  final TextEditingController number;

  static const Duration _soon = Duration(days: 30);

  @override
  Widget build(BuildContext context) {
    return LavkooPaperWidget(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(children: <Widget>[
        LavkooFieldWidget(
          name: getTranslated('taxpayer_identification_number', context)!,
          child: CustomTextFieldWidget(
            border: true,
            textInputType: TextInputType.name,
            controller: number,
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('expire_date', context)!,
          fault: _isOver ? getTranslated('this_day_is_over', context) : null,
          note: _isSoonOver
              ? getTranslated('ends_within_a_month', context)
              : null,
          child: LavkooPickWidget(
            hint: getTranslated('select_date', context)!,
            value: DayNames.day(context, shops.tinExpireDate),
            onTap: () => shops.pickTinExpireDate(context),
          ),
        ),
        LavkooFieldWidget(
          name: getTranslated('tin_certificate', context)!,
          media: 'vendor_document',
          note: getTranslated('tin_file_size', context),
          margin: EdgeInsets.zero,
          child: _certificate(context),
        ),
      ]),
    );
  }

  bool get _isOver =>
      shops.tinExpireDate?.isBefore(DateUtils.dateOnly(DateTime.now())) ??
      false;

  bool get _isSoonOver =>
      shops.tinExpireDate?.isBefore(DateTime.now().add(_soon)) ?? false;

  /// The file just picked, else the one the server keeps, which can be looked at and downloaded.
  Widget _certificate(BuildContext context) {
    final String kept = shops.shopModel?.tinCertificateFullUrl?.path ?? '';
    final String keptName = shops.shopModel?.tinCertificateFullUrl?.key ?? '';
    final String? picked = shops.tinCertificateFile?.name;

    return LavkooPickWidget(
      icon: picked == null && kept.isEmpty
          ? Icons.upload_file_rounded
          : Icons.description_outlined,
      hint: getTranslated('upload_file', context)!,
      value: picked ?? keptName,
      onTap: shops.pickTinCertificateFile,
      trailing: picked != null
          ? LavkooIconButtonWidget(
              icon: Icons.close_rounded,
              label: getTranslated('delete', context)!,
              color: LavkooPalette.of(context).error,
              isBusy: shops.isLoading,
              onTap: shops.removeTinCertificateFile,
            )
          : kept.isEmpty
              ? null
              : Row(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  LavkooIconButtonWidget(
                    icon: Icons.visibility_outlined,
                    label: getTranslated('view', context)!,
                    onTap: () => showPreview(kept, '', keptName, context),
                  ),
                  LavkooIconButtonWidget(
                    icon: Icons.download_rounded,
                    label: getTranslated('download', context)!,
                    isBusy: shops.isDownloadLoading,
                    onTap: () =>
                        shops.previewDownload(url: kept, fileName: keptName),
                  ),
                ]),
    );
  }
}
