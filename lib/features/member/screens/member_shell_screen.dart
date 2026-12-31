import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_nav_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_page_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_pages_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_rings_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/features/auth/controllers/auth_controller.dart';
import 'package:syriacosmeticsmanger/features/auth/screens/auth_screen.dart';
import 'package:syriacosmeticsmanger/features/member/controllers/member_controller.dart';
import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/features/member/domain/repositories/member_session.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_earnings_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_goods_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_links_screen.dart';
import 'package:syriacosmeticsmanger/features/member/screens/own_page_screen.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

enum _Place {
  page(Icons.person_outline_rounded, 'member_my_page'),
  goods(Icons.inventory_2_outlined, 'member_my_products'),
  links(Icons.link_rounded, 'member_my_links'),
  earnings(Icons.payments_outlined, 'member_my_earnings');

  const _Place(this.icon, this.word);

  final IconData icon;
  final String word;

  bool isOffered(OwnParts parts) => switch (this) {
        _Place.page => true,
        _Place.goods => parts.goods,
        _Place.links => parts.links,
        _Place.earnings => parts.earnings,
      };

  Widget get screen => switch (this) {
        _Place.page => const OwnPageScreen(),
        _Place.goods => const OwnGoodsScreen(),
        _Place.links => const OwnLinksScreen(),
        _Place.earnings => const OwnEarningsScreen(),
      };
}

/// Everything a person sees who looks after a page of the shop and sells nothing: no part of the seller's app is in it. It is
/// left for the sign-in the moment the session is over, whoever ended it.
class MemberShellScreen extends StatefulWidget {
  const MemberShellScreen({super.key, this.session});

  /// Else the one of the app.
  final MemberSession? session;

  @override
  State<MemberShellScreen> createState() => _MemberShellScreenState();
}

class _MemberShellScreenState extends State<MemberShellScreen> {
  late final MemberSession _session = widget.session ?? MemberSession.ofTheApp!;
  late final MemberController _desk = MemberController(_session);
  final Set<_Place> _visited = <_Place>{_Place.page};

  _Place _place = _Place.page;
  String? _language;

  @override
  void initState() {
    super.initState();
    _session.addListener(_leaveWhenOver);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    final bool isFirst = _language == null;
    _language = language;
    // The words of the page come from the server, in the language of the reader. The request reads the language only once the
    // choice has been kept.
    scheduleMicrotask(() => isFirst ? _desk.readPage() : _desk.readAgain());
  }

  @override
  void dispose() {
    _session.removeListener(_leaveWhenOver);
    _desk.dispose();
    super.dispose();
  }

  void _leaveWhenOver() {
    if (_session.isOpen || !mounted) return;
    // The sign-in may offer the e-mail again that was kept with "remember me".
    context.read<AuthController>().setUnAuthorize(false, update: false);
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
            builder: (_) => AuthScreen(why: _session.whyOver)),
        (Route<dynamic> route) => false);
  }

  void _show(_Place place) => setState(() {
        _place = place;
        _visited.add(place);
      });

  @override
  Widget build(BuildContext context) =>
      ChangeNotifierProvider<MemberController>.value(
        value: _desk,
        child: Consumer<MemberController>(
          builder: (BuildContext context, MemberController desk, _) {
            final OwnPage? page = desk.page;

            return page == null ? _waiting(context, desk) : _places(page.parts);
          },
        ),
      );

  Widget _waiting(BuildContext context, MemberController desk) => Scaffold(
        appBar: LavkooPageBarWidget(
            name: getTranslated('member_my_page', context)!),
        body: LavkooUnreadWidget(
          why: desk.whyNotRead(MemberPart.page),
          again: desk.readPage,
          waiting: const Center(child: LavkooRingsWidget()),
        ),
      );

  Widget _places(OwnParts parts) {
    final List<_Place> places = <_Place>[
      for (final _Place place in _Place.values)
        if (place.isOffered(parts)) place
    ];
    // A part the shop switched off while it was open leads back to the page.
    final _Place shown = places.contains(_place) ? _place : _Place.page;

    return PopScope(
      canPop: shown == _Place.page,
      onPopInvokedWithResult: (bool hasLeft, _) {
        if (!hasLeft) _show(_Place.page);
      },
      child: Scaffold(
        extendBody: true,
        bottomNavigationBar: places.length < 2
            ? null
            : LavkooNavBarWidget(
                places: <LavkooNavPlace>[
                  for (final _Place place in places)
                    LavkooNavPlace(
                        icon: place.icon,
                        label: getTranslated(place.word, context)!)
                ],
                currentIndex: places.indexOf(shown),
                onTap: (int at) => _show(places[at]),
              ),
        body: LavkooPagesWidget(
          shown: places.indexOf(shown),
          pages: <Widget>[
            for (final _Place place in places)
              _visited.contains(place) ? place.screen : const SizedBox()
          ],
        ),
      ),
    );
  }
}
