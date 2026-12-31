import 'package:syriacosmeticsmanger/features/member/domain/models/own_page.dart';
import 'package:syriacosmeticsmanger/helper/number_of.dart';

/// What may stand beside a product. The shop says which of them it allows.
enum BesideKind {
  picture,
  film,
  link;

  static BesideKind? of(Object? wire) => values.asNameMap()['$wire'];
}

/// What the shop allows beside a product, and how large a file may be.
class BesideRules {
  BesideRules.fromJson(Map<String, dynamic> json)
      : allowed = <BesideKind>{
          for (final Object? kind in listOf(json['may_be']))
            if (BesideKind.of(kind) case final BesideKind known) known
        },
        largestKilobytes = intOf(json['largest']);

  final Set<BesideKind> allowed;
  final int? largestKilobytes;

  /// The endings of the files that may be chosen.
  List<String> get endings => <String>[
        if (allowed.contains(BesideKind.picture)) ...pictures,
        if (allowed.contains(BesideKind.film)) ...films,
      ];

  static const List<String> pictures = <String>['jpg', 'jpeg', 'png', 'webp'];
  static const List<String> films = <String>['mp4', 'webm'];

  static BesideKind kindOf(String path) =>
      films.contains(path.split('.').last.toLowerCase())
          ? BesideKind.film
          : BesideKind.picture;
}

/// The picture or film beside a product: what the server has, or what was chosen here and is not kept yet.
class OwnBeside {
  const OwnBeside.ofTheServer(this.kind, String this.address) : path = null;

  OwnBeside.file(String this.path)
      : kind = BesideRules.kindOf(path),
        address = null;

  const OwnBeside.link(String this.address)
      : kind = BesideKind.link,
        path = null;

  final BesideKind kind;
  final String? address;

  /// The file of the phone, until the server has it.
  final String? path;

  static OwnBeside? fromJson(Object? json) {
    final Map<String, dynamic> beside = mapOf(json);
    final BesideKind? kind = BesideKind.of(beside['kind']);
    final String? address = wordsOf(beside['address']);

    return kind == null || address == null
        ? null
        : OwnBeside.ofTheServer(kind, address);
  }
}
