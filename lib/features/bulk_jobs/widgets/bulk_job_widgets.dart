import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/features/bulk_jobs/domain/models/bulk_job_models.dart';
import 'package:syriacosmeticsmanger/features/product/domain/models/product_model.dart';
import 'package:syriacosmeticsmanger/helper/price_converter.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pill_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_card_widget.dart';

/// The pieces the bulk screens are built from.

/// What became of a job, in one word and one colour.
///
/// `partial` gets its own colour rather than being folded into success or
/// failure, because it is neither: the run finished, most of it landed, and the
/// seller has a short list to deal with.
class BulkJobStatusChip extends StatelessWidget {
  final String status;
  const BulkJobStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) => LavkooPillWidget(
    text: getTranslated('bulk_status_$status', context) ?? status,
    color: colorFor(context, status),
  );

  static Color colorFor(BuildContext context, String status) => switch (status) {
        'completed' => LavkooPalette.of(context).success,
        'partial' => LavkooPalette.of(context).warning,
        'failed' => LavkooPalette.of(context).error,
        _ => LavkooPalette.of(context).primary,
      };
}

/// How far a job got, as a bar and as counts.
///
/// The counts are shown next to the bar rather than instead of it, because
/// "380 of 400" is the number a seller acts on and a percentage is not.
class BulkJobProgressWidget extends StatelessWidget {
  final BulkJobModel job;

  /// For the page that writes the counts itself.
  final bool isBarAlone;
  const BulkJobProgressWidget({super.key, required this.job, this.isBarAlone = false});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(LavkooShape.button),
        child: LinearProgressIndicator(
          value: job.total < 1 ? 1 : job.progress / 100,
          minHeight: 6,
          backgroundColor: palette.surfaceAlt,
          valueColor: AlwaysStoppedAnimation<Color>(BulkJobStatusChip.colorFor(context, job.status)),
        ),
      ),
      if (!isBarAlone) ...[
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: Wrap(spacing: 14, children: [
              Text('${job.succeeded} ${getTranslated('bulk_changed', context) ?? ''}',
                  style: robotoMedium.copyWith(fontSize: 13, color: palette.success)),
              if (job.failed > 0)
                Text('${job.failed} ${getTranslated('bulk_not_changed', context) ?? ''}',
                    style: robotoMedium.copyWith(fontSize: 13, color: palette.error)),
            ]),
          ),
          Text('${job.processed}/${job.total}',
              style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
        ]),
      ],
    ]);
  }
}

/// One product in the picker, with its current price and stock.
///
/// Both numbers are shown because both operations act on this one list: a
/// seller choosing products for a price change still wants to see the stock
/// they are about to leave alone.
class BulkProductTileWidget extends StatelessWidget {
  final Product product;
  final bool isSelected;
  final VoidCallback onTap;
  const BulkProductTileWidget({super.key, required this.product, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooCardWidget(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsetsDirectional.fromSTEB(4, 10, 14, 10),
      corner: LavkooShape.inner,
      borderColor: isSelected ? palette.primary : null,
      child: Row(children: [
        Checkbox(value: isSelected, onChanged: (_) => onTap()),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: CustomImageWidget(image: product.thumbnailFullUrl?.path ?? '', height: 48, width: 48),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(product.name ?? '',
                maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: 14, color: palette.text)),
            const SizedBox(height: 4),
            Row(children: [
              Expanded(
                child: Text(PriceConverter.convertPrice(context, product.unitPrice ?? 0),
                    maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: 14, color: palette.text)),
              ),
              Text('${getTranslated('stock', context) ?? ''}: ${product.currentStock ?? 0}',
                  style: robotoRegular.copyWith(fontSize: 13, color: palette.mutedText)),
            ]),
          ]),
        ),
      ]),
    );
  }
}
