import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/utill/app_constants.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// A version that is too old stands before the door with a parcel on the counter: the new one, which has to be fetched first.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  /// Where the new version may be fetched, in the order it is tried: the page the shop published and, on Android, the app's own page in
  /// Google Play, which needs no one to publish it. Apple gives a page a number, and nobody has written down the one of this app.
  static List<String> storesOf(SellerAppVersionControl? versions,
      {required bool isIos, required bool isAndroid}) {
    final String published =
        ((isIos ? versions?.forIos : versions?.forAndroid)?.link ?? '').trim();

    return <String>[
      if (published.isNotEmpty) published,
      if (isAndroid)
        'https://play.google.com/store/apps/details?id=${AppConstants.androidApplicationId}',
    ];
  }

  Future<void> _fetch(BuildContext context) async {
    final List<String> stores = storesOf(
        Provider.of<SplashController>(context, listen: false)
            .configModel
            ?.sellerAppVersionControl,
        isIos: Platform.isIOS,
        isAndroid: Platform.isAndroid);
    for (final String store in stores) {
      if (await _opens(store)) return;
    }
    if (!context.mounted) return;
    showCustomSnackBarWidget(
        getTranslated('can_not_launch', context), context);
  }

  /// An address that is none, or that nothing on the phone opens, is an error of the launcher and not an answer of it.
  Future<bool> _opens(String store) async {
    try {
      return await launchUrlString(store, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) => LavkooGateWidget(
        title: getTranslated('update_to_go_on', context)!,
        note: getTranslated('your_app_is_deprecated', context),
        standing: const LavkooSceneWidget(LavkooScene.parcelOpen,
            size: LavkooGateWidget.height),
        child: FilledButton.icon(
          onPressed: () => _fetch(context),
          icon: const Icon(Icons.open_in_new_rounded, size: 20),
          label: Text(getTranslated('update_now', context)!),
        ),
      );
}
