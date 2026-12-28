import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_app_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_choices_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/connections_of_the_shop_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/fresh_credential_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/key_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/log_of_the_shop_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/people_of_the_shop_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/person_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/role_sheet.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/roles_of_the_shop_widget.dart';
import 'package:syriacosmeticsmanger/features/security/widgets/system_sheet.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Who can act as this shop, and what they have done with it: the people, the rings of rights they hold,
/// the keys of other systems, and the record of what all of them did.
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key, this.part = 'people'});

  /// The part it opens on: people, roles, keys or log.
  final String part;

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  late String _part = widget.part;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => context.read<SecurityController>().load());
  }

  @override
  Widget build(BuildContext context) {
    final SecurityController security = context.watch<SecurityController>();
    final bool isWaiting = security.isLoading && security.access.isEmpty;
    final String? refusal = security.refusalOf(_part);
    // Shown the moment it is made and never again: nothing can read it a second time.
    final String? credential = security.freshKey ?? security.freshSecret;

    return Scaffold(
      appBar:
          CustomAppBarWidget(title: getTranslated('security_centre', context)),
      bottomNavigationBar:
          isWaiting || refusal != null ? null : _foot(context, security),
      body: Column(children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: LavkooChoicesWidget<String>(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            choices: <String, String>{
              'people': getTranslated('people', context)!,
              'roles': getTranslated('roles', context)!,
              'keys': getTranslated('keys_and_webhooks', context)!,
              'log': getTranslated('activity_log', context)!,
            },
            chosen: _part,
            onChosen: (String part) => setState(() => _part = part),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: security.load,
            child: SingleChildScrollView(
              key: ValueKey<String>(_part),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (credential != null)
                    FreshCredentialWidget(
                      credential: credential,
                      isKey: security.freshKey != null,
                      onSaved: security.clearFreshCredentials,
                    ),
                  if (isWaiting)
                    const _Waiting()
                  else if (refusal != null)
                    LavkooUnreadWidget(why: refusal, again: security.load)
                  else
                    switch (_part) {
                      'people' => PeopleOfTheShopWidget(security: security),
                      'roles' => RolesOfTheShopWidget(security: security),
                      'keys' => ConnectionsOfTheShopWidget(security: security),
                      _ => LogOfTheShopWidget(security: security),
                    },
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget? _foot(BuildContext context, SecurityController security) =>
      switch (_part) {
        'people' => LavkooBottomBarWidget(children: <Widget>[
            LavkooBusyButtonWidget(
              text: getTranslated('add_person', context)!,
              icon: Icons.person_add_alt_rounded,
              onPressed: () => showStaffSheet(context, security),
            ),
          ]),
        'roles' => LavkooBottomBarWidget(children: <Widget>[
            LavkooBusyButtonWidget(
              text: getTranslated('add_role', context)!,
              icon: Icons.add_rounded,
              onPressed: () => showRoleSheet(context, security),
            ),
          ]),
        'keys' => LavkooBottomBarWidget(isShareEven: true, children: <Widget>[
            OutlinedButton(
              onPressed: () => showWebhookSheet(context, security),
              child: Text(getTranslated('add_endpoint', context)!,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            LavkooBusyButtonWidget(
              text: getTranslated('issue_key', context)!,
              icon: Icons.key_rounded,
              onPressed: () => showKeySheet(context, security),
            ),
          ]),
        _ => null,
      };
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => const Column(
        spacing: 18,
        children: <Widget>[
          LavkooBonesWidget(
              of: LavkooBones.stage, height: 250, padding: EdgeInsets.zero),
          LavkooBonesWidget(height: 96, count: 3, padding: EdgeInsets.zero),
        ],
      );
}
