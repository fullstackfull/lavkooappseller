import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_json.dart';

/// The two platforms the server pushes to.
///
/// The server takes `android` or `ios` and answers `422 invalid_device_platform`
/// for anything else, so this enum is the app's half of that: a build that is
/// neither is not offered the button at all, rather than sent to a refusal the
/// app could have predicted. It is the rule the orders list already follows for
/// `market=all`.
///
/// The names are the server's words exactly, so [wire] is the enum's own name and
/// there is no table to keep in step.
enum PlatformDevicePlatform {
  android,
  ios;

  /// What goes in the body.
  String get wire => name;

  /// The platform this build runs on, or null where the server would not take it.
  ///
  /// `TargetPlatform.fuchsia`, the three desktops and anything added later are
  /// null on purpose: the shell runs on a phone, and a desktop build that asked
  /// to be pushed to would be asking for a refusal.
  static PlatformDevicePlatform? ofBuild(TargetPlatform platform) =>
      switch (platform) {
        TargetPlatform.android => PlatformDevicePlatform.android,
        TargetPlatform.iOS => PlatformDevicePlatform.ios,
        _ => null,
      };
}

/// One phone of THIS session that alerts are pushed to.
///
/// [platform] is a plain string and not [PlatformDevicePlatform]: it is the
/// server's word about a row it holds, and a row must still draw where that word
/// is one this build has never heard of. The enum is for what the app SENDS,
/// where a wrong word is a refusal; this is what it was told, where a wrong word
/// is only a word.
///
/// There is no push token here, in any shape. The API never answers one back --
/// a device is identified by an id of its own -- and nothing in this app holds
/// one for longer than the call that sends it.
class PlatformDeviceModel {
  final int id;
  final String platform;

  /// The topics the SERVER subscribed it to. A device cannot ask for one, so this
  /// is a report and never a request.
  final List<String> topics;

  final DateTime? registeredAt;

  const PlatformDeviceModel({
    required this.id,
    required this.platform,
    required this.topics,
    this.registeredAt,
  });

  factory PlatformDeviceModel.fromJson(Map<String, dynamic> json) =>
      PlatformDeviceModel(
        id: PlatformJson.count(json['id']),
        platform: PlatformJson.string(json['platform']) ?? '',
        topics: PlatformJson.strings(json['topics']),
        registeredAt: PlatformJson.moment(json['registered_at']),
      );
}

/// What `GET /devices` answered: the phones of this session, newest first.
class PlatformDeviceList {
  final DateTime? generatedAt;
  final List<PlatformDeviceModel> devices;

  const PlatformDeviceList({required this.devices, this.generatedAt});

  factory PlatformDeviceList.fromJson(Map<String, dynamic> json) =>
      PlatformDeviceList(
        generatedAt: PlatformJson.moment(json['generated_at']),
        devices: PlatformJson.maps(json['devices'])
            .map(PlatformDeviceModel.fromJson)
            .toList(),
      );
}

/// What `POST /devices` answered: the id this phone was given and the topics it
/// was subscribed to.
///
/// Registering the same phone again in the same session REPLACES its topics, so
/// this answer is the current list and not an addition to one.
class PlatformDeviceRegistration {
  final int id;
  final String platform;
  final List<String> topics;

  const PlatformDeviceRegistration({
    required this.id,
    required this.platform,
    required this.topics,
  });

  factory PlatformDeviceRegistration.fromJson(Map<String, dynamic> json) =>
      PlatformDeviceRegistration(
        id: PlatformJson.count(json['id']),
        platform: PlatformJson.string(json['platform']) ?? '',
        topics: PlatformJson.strings(json['topics']),
      );
}

/// Why this phone cannot be registered, where it cannot.
///
/// Neither of these is a failure of a call: nothing was sent. They are said as
/// what they are, because "alerts are not being pushed to this phone" with no
/// reason reads as a fault of the platform's.
enum PlatformDeviceObstacle {
  /// The build is neither Android nor iOS, which are the two the server takes.
  notAPhone,

  /// This build was given no way to read a push token, or the push service had
  /// none to give. There is nothing to send and nothing to retry here.
  noPushToken,
}
