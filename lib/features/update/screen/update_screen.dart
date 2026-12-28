import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_snackbar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/splash/controllers/splash_controller.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/config_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:url_launcher/url_launcher_string.dart';

/// A version that is too old stands before the door with a parcel on the counter: the new one, which has to be fetched first.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key});

  static String? _addressOfTheStore(BuildContext context) {
    final SellerAppVersionControl? versions =
        Provider.of<SplashController>(context, listen: false)
            .configModel
            ?.sellerAppVersionControl;

    return Platform.isIOS ? versions?.forIos?.link : versions?.forAndroid?.link;
  }

  Future<void> _fetch(BuildContext context) async {
    final String address = _addressOfTheStore(context) ?? '';
    final bool isOpened = address.isNotEmpty &&
        await launchUrlString(address, mode: LaunchMode.externalApplication);
    if (isOpened || !context.mounted) return;
    showCustomSnackBarWidget(
        getTranslated('can_not_launch', context), context);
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
