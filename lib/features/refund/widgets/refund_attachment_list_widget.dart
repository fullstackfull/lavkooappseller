import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/features/refund/domain/models/refund_model.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';

import 'image_diaglog_widget.dart';

class RefundAttachmentListWidget extends StatelessWidget {
  final RefundModel? refundModel;
  const RefundAttachmentListWidget({super.key, this.refundModel});

  @override
  Widget build(BuildContext context) {
    return Wrap(spacing: 8, runSpacing: 8, children: [
      for (int index = 0; index < refundModel!.images!.length; index++)
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => showDialog(context: context, builder: (ctx)  => ImageDialogWidget(imageUrl: '${refundModel!.imagesFullUrl![index].path}')),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CustomImageWidget(image: '${refundModel!.imagesFullUrl![index].path}', fit: BoxFit.cover, width: 64, height: 64),
          ),
        ),
    ]);
  }
}
