import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_segments_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_empty_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_history_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_section_widget.dart';
import 'package:syriacosmeticsmanger/features/security/controllers/security_controller.dart';
import 'package:syriacosmeticsmanger/features/security/domain/acts_of_the_shop.dart';
import 'package:syriacosmeticsmanger/features/security/domain/models/security_models.dart';
import 'package:syriacosmeticsmanger/helper/day_names.dart';
import 'package:syriacosmeticsmanger/helper/listed.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';
import 'package:syriacosmeticsmanger/localization/served_words.dart';

/// What was done in the shop, day by day, and who did it.
class LogOfTheShopWidget extends StatelessWidget {
  const LogOfTheShopWidget({super.key, required this.security});

  final SecurityController security;

  /// What a seller comes here asking about: who changed the team, what the rules did, what the keys opened.
  static const Map<String, String> _filters = <String, String>{
    '': 'audit_filter_all',
    'seller.staff': 'audit_filter_team',
    'seller.automation': 'audit_filter_rules',
    'seller.api_key': 'audit_filter_keys',
  };

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LavkooSegmentsWidget<String>(
            isWide: true,
            segments: <String, String>{
              for (final MapEntry<String, String> filter in _filters.entries)
                filter.key: getTranslated(filter.value, context)!,
            },
            chosen: security.auditFilter ?? '',
            onChosen: (String action) =>
                security.filterAudit(action.isEmpty ? null : action),
          ),
          const SizedBox(height: 18),
          if (security.isReadingLog)
            const LavkooBonesWidget(
                height: 58, count: 6, padding: EdgeInsets.zero)
          else if (security.audit.isEmpty)
            LavkooEmptyWidget(
              scene: LavkooScene.hourglass,
              title: getTranslated('nothing_recorded_yet', context)!,
              note: getTranslated('nothing_recorded_yet_note', context),
            )
          else
            for (final MapEntry<String, List<AuditEntryModel>> day
                in _byDay(context).entries) ...<Widget>[
              LavkooSectionTitleWidget(
                title: day.key,
                padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
              ),
              LavkooHistoryWidget(happenings: <LavkooHappening>[
                for (final AuditEntryModel entry in day.value)
                  LavkooHappening(
                    name: ActsOfTheShop.nameOf(context, entry.action),
                    icon: ActsOfTheShop.iconOf(entry.action),
                    when: listed(context, <String?>[
                      ServedWords.ofActor(entry.actorName, context),
                      DayNames.hour(context, entry.createdAt),
                    ]),
                  ),
              ]),
              const SizedBox(height: 14),
            ],
        ],
      );

  Map<String, List<AuditEntryModel>> _byDay(BuildContext context) {
    final Map<String, List<AuditEntryModel>> days =
        <String, List<AuditEntryModel>>{};
    for (final AuditEntryModel entry in security.audit) {
      final DateTime? day = DateTime.tryParse(entry.createdAt ?? '')?.toLocal();
      days
          .putIfAbsent(day == null ? '' : DayNames.near(context, day),
              () => <AuditEntryModel>[])
          .add(entry);
    }

    return days;
  }
}
