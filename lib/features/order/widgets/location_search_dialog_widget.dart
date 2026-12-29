import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/custom_search_field_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_press_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_sheet_head_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_unread_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/show_lavkoo_sheet.dart';
import 'package:syriacosmeticsmanger/features/order/controllers/location_controller.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/geo_point.dart';
import 'package:syriacosmeticsmanger/features/order/domain/models/prediction_model.dart'
    hide Text;
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/theme/lavkoo_look.dart';

/// Finds a place by its name. Answers its point, to which the map then goes.
class LocationSearchDialogWidget extends StatefulWidget {
  const LocationSearchDialogWidget({super.key});

  static Future<GeoPoint?> show(BuildContext context) =>
      showLavkooSheet<GeoPoint>(
          context, (_) => const LocationSearchDialogWidget());

  @override
  State<LocationSearchDialogWidget> createState() =>
      _LocationSearchDialogWidgetState();
}

class _LocationSearchDialogWidgetState
    extends State<LocationSearchDialogWidget> {
  final TextEditingController _locationController = TextEditingController();
  late final LocationController _places = context.read<LocationController>();
  Timer? _typing;
  int _asked = 0;
  bool _isSearching = false;
  List<Suggestions>? _found;

  /// Which of the places was touched while its point is fetched, and which has none.
  String? _isOpening;
  String? _isUnknown;

  @override
  void dispose() {
    _typing?.cancel();
    _locationController.dispose();
    super.dispose();
  }

  void _searchSoon() {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), _search);
  }

  Future<void> _search() async {
    final String words = _locationController.text.trim();
    final int question = ++_asked;
    setState(() {
      _isSearching = words.isNotEmpty;
      _found = null;
    });
    if (words.isEmpty) return;

    final List<Suggestions>? found = await _places.searchLocation(words);
    if (!mounted || question != _asked) return;
    setState(() {
      _isSearching = false;
      _found = found;
    });
  }

  Future<void> _choose(PlacePrediction place) async {
    setState(() {
      _isOpening = place.placeId;
      _isUnknown = null;
    });
    final GeoPoint? point = await _places.setLocation(place.placeId);
    if (!mounted) return;
    if (point != null) return Navigator.pop(context, point);
    setState(() {
      _isOpening = null;
      _isUnknown = place.placeId;
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .72,
        child: Column(children: <Widget>[
          LavkooSheetHeadWidget(
              title: getTranslated('search_location', context)!),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: CustomSearchFieldWidget(
              controller: _locationController,
              hint: getTranslated('street_or_place', context),
              prefix: '',
              iconPressed: _search,
              onSubmit: (_) => _search(),
              onChanged: (_) => _searchSoon(),
            ),
          ),
          Expanded(child: _results(context)),
        ]),
      );

  Widget _results(BuildContext context) {
    final String? why = context.watch<LocationController>().whyNotRead();
    if (_isSearching) {
      return const LavkooBonesWidget(
          count: 4, height: 58, padding: EdgeInsets.symmetric(horizontal: 16));
    }
    if (why != null) return LavkooUnreadWidget(why: why, again: _search);
    if (_found == null || _found!.isEmpty) {
      return SingleChildScrollView(
        child: LavkooEmptyWidget(
          scene: _found == null ? LavkooScene.pin : LavkooScene.searchNone,
          title: getTranslated(
              _found == null ? 'type_where_it_is' : 'no_results_found',
              context)!,
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.only(bottom: 16 + MediaQuery.paddingOf(context).bottom),
      children: <Widget>[
        for (final Suggestions one in _found!)
          if (one.placePrediction != null)
            _Place(
              place: one.placePrediction!,
              isOpening: _isOpening != null &&
                  _isOpening == one.placePrediction!.placeId,
              isUnknown: _isUnknown != null &&
                  _isUnknown == one.placePrediction!.placeId,
              onTap: _isOpening == null
                  ? () => _choose(one.placePrediction!)
                  : null,
            ),
      ],
    );
  }
}

class _Place extends StatelessWidget {
  const _Place({
    required this.place,
    required this.isOpening,
    required this.isUnknown,
    required this.onTap,
  });

  final PlacePrediction place;
  final bool isOpening;
  final bool isUnknown;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final LavkooPalette palette = LavkooPalette.of(context);

    return LavkooPressWidget(
      onTap: onTap,
      child: Opacity(
        opacity: isOpening ? .45 : 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          child: Row(children: <Widget>[
            Icon(Icons.location_on_outlined, size: 22, color: palette.accent),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(place.text?.text ?? '',
                      style: LavkooType.label
                          .copyWith(height: 1.45, color: palette.text)),
                  if (isUnknown)
                    Text(getTranslated('place_is_not_on_the_map', context)!,
                        style: LavkooType.small
                            .copyWith(color: palette.warning)),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
