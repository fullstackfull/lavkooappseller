import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_notice_widget.dart';
import 'package:syriacosmeticsmanger/features/more/screens/html_view_screen.dart';
import 'package:syriacosmeticsmanger/features/profile/controllers/profile_controller.dart';
import 'package:syriacosmeticsmanger/features/profile/domain/models/waiting_agreement.dart';
import 'package:syriacosmeticsmanger/features/splash/domain/models/business_pages_model.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Leads the owner of the shop to the words it sells under, while these wait to be agreed to.
class AgreementWaitsWidget extends StatelessWidget {
  const AgreementWaitsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final WaitingAgreement? waits =
        context.select<ProfileController, WaitingAgreement?>(
            (ProfileController profile) =>
                profile.userInfoModel?.agreementWaits);
    if (waits == null) return const SizedBox.shrink();

    return LavkooNoticeWidget(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      icon: Icons.description_outlined,
      title: getTranslated('the_terms_changed', context),
      action: TextButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (BuildContext page) => _words(page, waits))),
        child: Text(getTranslated('read_and_agree', context)!),
      ),
      child: Text(getTranslated('the_terms_changed_note', context)!),
    );
  }

  Widget _words(BuildContext context, WaitingAgreement waits) => HtmlViewScreen(
        page: BusinessPageModel(title: waits.title, description: waits.words),
        under: LavkooBottomBarWidget(children: <Widget>[
          FilledButton(
            onPressed: () async {
              final NavigatorState pages = Navigator.of(context);
              await context.read<ProfileController>().agree(waits.version);
              if (pages.mounted) pages.pop();
            },
            child: Text(getTranslated('i_read_them_and_agree', context)!),
          ),
        ]),
      );
}
