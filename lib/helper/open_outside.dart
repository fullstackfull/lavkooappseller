import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:url_launcher/url_launcher.dart';

/// Hands an address, a number or a mailbox to the app of the phone that opens it, and says so where the phone has none.
Future<void> openOutside(BuildContext context, String address) async {
  final Uri? url = Uri.tryParse(address);
  final bool isOpen = url != null &&
      await launchUrl(url, mode: LaunchMode.externalApplication)
          .catchError((Object _) => false);

  if (!isOpen && context.mounted) {
    showCustomSnackBarWidget(getTranslated('can_not_launch', context), context);
  }
}
