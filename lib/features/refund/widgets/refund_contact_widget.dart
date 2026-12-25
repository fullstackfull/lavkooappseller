import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_image_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_group_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_icon_button_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';
import 'package:syriacosmeticsmanger/utill/styles.dart';

/// Someone a refund is about, one touch away from being called or written to.
class RefundContactWidget extends StatelessWidget {
  const RefundContactWidget({
    super.key,
    required this.title,
    required this.name,
    required this.image,
    this.phone,
    this.email,
    this.isReachable = true,
  });

  final String title;
  final String name;
  final String image;
  final String? phone;
  final String? email;

  /// A buyer without an account has no number of their own to show.
  final bool isReachable;

  Future<void> _open(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);
    final TextStyle quiet =
        robotoRegular.copyWith(fontSize: 13, color: palette.mutedText);
    final bool hasPhone = phone?.isNotEmpty ?? false;
    final bool hasEmail = email?.isNotEmpty ?? false;

    return LavkooGroupWidget(
      title: title,
      child: Row(children: <Widget>[
        ClipOval(
            child: CustomImageWidget(
                image: image, width: 48, height: 48, fit: BoxFit.cover)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name,
                    style:
                        robotoBold.copyWith(fontSize: 15, color: palette.text)),
                if (isReachable && hasPhone)
                  Text(phone!, textDirection: TextDirection.ltr, style: quiet),
                if (isReachable && hasEmail)
                  Text(email!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: quiet),
              ]),
        ),
        if (isReachable) ...<Widget>[
          const SizedBox(width: 8),
          LavkooIconButtonWidget(
            icon: Icons.mail_outline_rounded,
            label: getTranslated('email', context) ?? '',
            isDimmed: !hasEmail,
            onTap: hasEmail
                ? () => _open(Uri(scheme: 'mailto', path: email))
                : null,
          ),
          const SizedBox(width: 8),
          LavkooIconButtonWidget(
            icon: Icons.call_outlined,
            label: getTranslated('call', context) ?? '',
            isDimmed: !hasPhone,
            onTap:
                hasPhone ? () => _open(Uri(scheme: 'tel', path: phone)) : null,
          ),
        ],
      ]),
    );
  }
}
