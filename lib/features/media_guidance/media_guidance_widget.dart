import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_fits_text_widget.dart';
import 'package:syriacosmeticsmanger/features/media_guidance/media_specifications.dart';

/// The line under an upload field: its best size, its shape, the formats and the weight it takes. [otherwise] stands there until the server has said.
class MediaGuidanceWidget extends StatefulWidget {
  const MediaGuidanceWidget(
      {super.key,
      required this.of,
      this.otherwise,
      this.style,
      this.textAlign});

  final String of;
  final String? otherwise;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  State<MediaGuidanceWidget> createState() => _MediaGuidanceWidgetState();
}

class _MediaGuidanceWidgetState extends State<MediaGuidanceWidget> {
  @override
  void initState() {
    super.initState();
    MediaSpecifications.ask();
  }

  @override
  Widget build(BuildContext context) =>
      ValueListenableBuilder<Map<String, MediaSpecification>>(
        valueListenable: MediaSpecifications.table,
        builder:
            (BuildContext context, Map<String, MediaSpecification> table, _) {
          final MediaSpecification? fits = table[widget.of];

          return fits == null
              ? MediaFitsTextWidget.plain(widget.otherwise ?? '',
                  style: widget.style, textAlign: widget.textAlign)
              : MediaFitsTextWidget(fits,
                  style: widget.style, textAlign: widget.textAlign);
        },
      );
}
