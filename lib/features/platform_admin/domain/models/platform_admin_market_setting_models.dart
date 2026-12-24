import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// One OPERATIONAL setting of one market, as the server answers it (GCC-20 level 2, L2-5).
///
/// `means` is the server's own sentence about what the setting is for, and `limit`
/// is the longest value it will take: the app shows both rather than hard-coding
/// either, so a scope that changes on the server changes on the screen too.
///
/// **[set] and [value] are two different questions.** `set: false` with a null value
/// means nobody has ever set it; `set: true` with a null value means an operator
/// CLEARED it. A screen that showed them alike would be lying about one.
class PlatformMarketSettingModel {
  final String setting;
  final String means;
  final int limit;
  final bool set;
  final String? value;
  final int? changedBy;
  final DateTime? changedAt;

  const PlatformMarketSettingModel({
    required this.setting,
    required this.means,
    required this.limit,
    required this.set,
    this.value,
    this.changedBy,
    this.changedAt,
  });

  factory PlatformMarketSettingModel.fromJson(Map<String, dynamic> json) =>
      PlatformMarketSettingModel(
        setting: PlatformJson.string(json['setting']) ?? '',
        means: PlatformJson.string(json['means']) ?? '',
        limit: PlatformJson.integer(json['limit']) ?? 0,
        set: PlatformJson.flag(json['set']),
        value: PlatformJson.string(json['value']),
        changedBy: PlatformJson.integer(json['changed_by']),
        changedAt: PlatformJson.moment(json['changed_at']),
      );

  /// Whether an operator decided there is no value, as against nobody having decided.
  bool get cleared => set && value == null;
}

/// One market's operational settings, and the scope the server says they are in.
///
/// [notInScope] is the server's own list of what this action deliberately cannot
/// change, and why. The app shows it, because the useful thing to tell an operator
/// about a screen like this is what it will NOT do.
class PlatformMarketSettingsPage {
  final List<PlatformMarketSettingModel> settings;
  final String market;
  final List<String> settingsInScope;
  final Map<String, String> notInScope;
  final DateTime? generatedAt;

  const PlatformMarketSettingsPage({
    required this.settings,
    required this.market,
    required this.settingsInScope,
    required this.notInScope,
    this.generatedAt,
  });

  factory PlatformMarketSettingsPage.fromJson(
          List<Map<String, dynamic>> data, Map<String, dynamic> meta) =>
      PlatformMarketSettingsPage(
        settings: data.map(PlatformMarketSettingModel.fromJson).toList(),
        market: PlatformJson.string(meta['market']) ?? '',
        settingsInScope: meta['settings_in_scope'] is List
            ? (meta['settings_in_scope'] as List<dynamic>)
                .map((dynamic one) => PlatformJson.string(one) ?? '')
                .where((String one) => one.isNotEmpty)
                .toList()
            : const <String>[],
        notInScope: meta['not_in_scope'] is Map
            ? PlatformJson.map(meta['not_in_scope']).map<String, String>(
                (String key, dynamic why) => MapEntry<String, String>(
                    key, PlatformJson.string(why) ?? ''))
            : const <String, String>{},
        generatedAt: PlatformJson.moment(meta['generated_at']),
      );
}

/// The answer to changing one: what it was and what it became.
class PlatformMarketSettingChanged {
  final int id;
  final String market;
  final String setting;
  final String? from;
  final String? to;

  const PlatformMarketSettingChanged({
    required this.id,
    required this.market,
    required this.setting,
    this.from,
    this.to,
  });

  factory PlatformMarketSettingChanged.fromJson(Map<String, dynamic> json) =>
      PlatformMarketSettingChanged(
        id: PlatformJson.integer(json['id']) ?? 0,
        market: PlatformJson.string(json['market']) ?? '',
        setting: PlatformJson.string(json['setting']) ?? '',
        from: PlatformJson.string(json['from']),
        to: PlatformJson.string(json['to']),
      );
}
