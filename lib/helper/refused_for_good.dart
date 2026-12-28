import 'package:flutter/widgets.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// A refusal because of who asks, and not because of the moment: asking again brings the same answer, so a page that is
/// told so offers no second try. The server names each by a code; the words are the app's own, in the reader's language.
abstract final class RefusedForGood {
  static const String _marketsAreMissing =
      'refused_your_account_does_not_reach_every_market';

  static const Map<String, String> _words = <String, String>{
    'permission': 'refused_your_role_does_not_allow_this',
    'owner_only': 'refused_only_the_owner_may_do_this',
    'market_scope': _marketsAreMissing,
  };

  /// The words for the refusal in [body], the answer of the server, or null where it is another one.
  static String? wordsIn(Object? body) {
    final Object? errors = body is Map ? body['errors'] : null;
    final Object? first =
        errors is List && errors.isNotEmpty ? errors.first : null;

    return first is Map ? _words[first['code']] : null;
  }

  static bool isSaidIn(String why, BuildContext context) =>
      _words.values.any((String words) => getTranslated(words, context) == why);

  /// Who can change that, which for the markets is not the shop: its owner may be the one who is refused.
  static String? whoCanChange(String why, BuildContext context) =>
      getTranslated(
          why == getTranslated(_marketsAreMissing, context)
              ? 'the_platform_decides_the_markets'
              : 'the_owner_can_change_this',
          context);
}
