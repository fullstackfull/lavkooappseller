import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/media_fits/media_specification.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// What fits a picture or a file, in words: its best size, its shape, the formats and the weight the server takes.
class MediaFitsTextWidget extends StatelessWidget {
  const MediaFitsTextWidget(MediaSpecification this.fits,
      {super.key, this.style, this.textAlign})
      : text = null;

  /// Words of the field's own, in the same dress.
  const MediaFitsTextWidget.plain(String this.text,
      {super.key, this.style, this.textAlign})
      : fits = null;

  final MediaSpecification? fits;
  final String? text;
  final TextStyle? style;
  final TextAlign? textAlign;

  static const Map<String, String> _written = <String, String>{
    'targz': 'TAR.GZ'
  };
  static const int _formatsNamed = 6;

  static String _words(BuildContext context, MediaSpecification fits) {
    final List<String> formats = <String>[
      for (final String format in fits.formats)
        if (!(format == 'jpeg' && fits.formats.contains('jpg')))
          _written[format] ?? format.toUpperCase(),
    ];
    final int? kb = fits.largestKb;

    return <String>[
      if (fits.width != null && fits.height != null)
        '${getTranslated('best_size', context)}: \u2066${fits.width} × ${fits.height}\u2069 ${getTranslated('pixels', context)}'
            '${fits.ratio == null ? '' : ' (\u2066${fits.ratio}\u2069)'}',
      if (formats.isNotEmpty)
        '${getTranslated('file_types', context)}: \u2066${formats.take(_formatsNamed).join(', ')}${formats.length > _formatsNamed ? '…' : ''}\u2069',
      if (kb != null)
        '${getTranslated('at_most', context)} ${kb < 1024 ? '\u2066$kb KB\u2069' : '${(kb / 1024).toStringAsFixed(kb % 1024 == 0 ? 0 : 1)} ${getTranslated('mb', context)}'}',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final String words = text ?? _words(context, fits!);

    return words.isEmpty
        ? const SizedBox.shrink()
        : Text(
            words,
            textAlign: textAlign,
            style: style ??
                robotoRegular.copyWith(
                    fontSize: 12.5,
                    height: 1.5,
                    color: LavkooPalette.of(context).mutedText),
          );
  }
}
