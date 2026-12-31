import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// The account on one social network, as an address, or nothing.
class OwnNetwork {
  OwnNetwork.fromJson(Map<String, dynamic> json)
      : network = '${json['network'] ?? ''}',
        name = '${json['name'] ?? ''}',
        address = wordsOf(json['address']);

  /// The word the server keeps it under.
  final String network;
  final String name;
  final String? address;
}

/// The accounts a member may write, and whether the shop looks at them first.
class OwnNetworks {
  OwnNetworks.fromJson(Map<String, dynamic> json)
      : waits = flagOf(json['waits']) ?? true,
        fields = <OwnNetwork>[
          for (final Object? field in listOf(json['fields']))
            OwnNetwork.fromJson(mapOf(field))
        ];

  final bool waits;
  final List<OwnNetwork> fields;
}
