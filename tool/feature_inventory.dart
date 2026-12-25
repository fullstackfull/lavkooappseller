// What the app lets a seller or a platform admin do, read out of its source: for each feature the
// words it shows, the pages it opens, the controller methods it calls, the server addresses it uses
// and the permissions it asks for.
//
// `test/no_feature_is_lost_test.dart` compares it with `test/feature_baseline.json`, taken before the
// screens were redesigned, so a button that disappears with a new layout fails there by name.
//
//   dart run tool/feature_inventory.dart            prints the inventory
//   dart run tool/feature_inventory.dart --matrix   writes docs/FEATURE_PRESERVATION.md
import 'dart:convert';
import 'dart:io';

/// What was moved on purpose, and the feature it is in now.
const Map<String, String> movedTo = <String, String>{
  // The card of a product in the list, its four actions and the question before deleting it: they
  // stood in the shop feature and only the product list ever used them.
  'shop/action/deleteProduct': 'product',
  'shop/action/getSellerProductList': 'product',
  'shop/action/setBarCodeQuantity': 'product',
  'shop/page/BarCodeGenerateScreen': 'product',
  'shop/page/ProductDetailsScreen': 'product',
  'shop/sheet/ConfirmationDialogWidget': 'product',
  'shop/word/approved': 'product',
  'shop/word/are_you_sure_want_to_delete_this_product': 'product',
  'shop/word/denied': 'product',
  'shop/word/new_request': 'product',
  'shop/word/product_type': 'product',
  // Was only in a layout of that card that no page showed; the page of the product has it.
  'shop/word/see_preview': 'product_details',
  // The way to all of them is now the link every section of the home page has.
  'action_center/word/view_all': 'shared',
  // The button that has the assistant write a part of the product form stands beside the assistant.
  'addProduct/word/generating': 'ai',
  // The list of coupons listened to its own scrolling to take the add button off the last coupon. The
  // button has a bar of its own now, and only the shared paged list still has to listen.
  'coupon/action/addListener': 'shared',
  // A product that a search found, or that a sale or an order holds, is written by one head: its picture,
  // its category, its brand and its stock.
  'clearance_sale/word/category': 'product',
  'clearance_sale/word/brand': 'product',
  'clearance_sale/word/stock': 'product',
  'order_edit/word/category': 'product',
  'order_edit/word/brand': 'product',
  'order_edit/word/stock': 'product',
  // The page that changes an order is called that, with the number of the order.
  'order_edit/word/edit_product': 'product',
  'order_edit/word/order': 'order_details',
  // Its buttons speak of the order; a cart is what the till has.
  'order_edit/word/update_cart': 'pos',
  // The labels are shown, not generated; the word stays with the assistant that writes texts.
  'barcode/word/generate': 'ai',
  // The stock of a product and of its choices is written in one sheet, which restock owns.
  'product/action/calculateVariationQuantity': 'restock',
  // The page of a refund kept track of whether it was scrolled to its end and did nothing with it.
  'refund/action/removeListener': 'shared',
  // Under this name a refund showed the date it was asked for. It says so now, and only the page of
  // an order speaks of the date of the order.
  'refund/word/order_date_details': 'order_details',
};

typedef Inventory = Map<String, Map<String, Set<String>>>;

final Map<String, List<RegExp>> _kinds = <String, List<RegExp>>{
  'word': <RegExp>[
    RegExp(r'''getTranslated\(\s*['"]([^'"$]+)['"]'''),
    RegExp(r'''title:\s*['"]([a-z0-9_]+)['"]'''),
  ],
  'page': <RegExp>[
    RegExp(r'\b(?:const\s+)?([A-Z]\w*(?:Screen|Page|TabView))\('),
  ],
  'sheet': <RegExp>[
    RegExp(r'\b([A-Z]\w*(?:Dialog|BottomSheet|Sheet)\w*)\('),
  ],
  'action': <RegExp>[
    RegExp(
        r'\b(?:\w*[cC]ontroller|\w*[pP]rovider|\w*Controller>\([^;{}]{0,60}?\))\s*!?\.\s*([a-z]\w*)\('),
  ],
  'address': <RegExp>[RegExp(r'AppConstants\.(\w*(?:[uU]ri|URI|Url)\w*)')],
  'permission': <RegExp>[
    RegExp(r'SellerPermission\w*\.(\w+)'),
    RegExp(r'PlatformAdmin\w*Permission\w*\.(\w+)'),
  ],
  'field': <RegExp>[
    RegExp(r'\b(_?\w*(?:[cC]ontroller|Ctrl))\s*=\s*TextEditingController\('),
  ],
};

/// Every method a feature reaches for, whatever the variable in front of it is called.
final RegExp _member = RegExp(r'\.([a-z]\w*)\b');

/// Every quoted name. A word that used to be translated where it is written may now be handed over by a
/// list or a function; it is still said as long as the feature names it.
final RegExp _literal = RegExp('''['"]([A-Za-z0-9_-]+)['"]''');

/// The start of an animation is not something a seller does.
bool isStillThere(Inventory now, String feature, String kind, String name) =>
    (kind == 'action' && name == 'forward') ||
    (now[feature]?[kind]?.contains(name) ?? false) ||
    (kind == 'word' && (now[feature]?['literal']?.contains(name) ?? false)) ||
    (kind == 'action' && (now[feature]?['member']?.contains(name) ?? false));

final RegExp _comment = RegExp(r'(?<!:)//.*$|/\*[\s\S]*?\*/', multiLine: true);

Inventory readTheApp({String root = 'lib'}) {
  final Inventory found = <String, Map<String, Set<String>>>{};
  for (final FileSystemEntity entity
      in Directory(root).listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final List<String> path = entity.uri.pathSegments;
    final int at = path.lastIndexOf('features');
    final String feature = at < 0 ? 'shared' : path[at + 1];
    final String source = entity.readAsStringSync().replaceAll(_comment, '');
    <String, List<RegExp>>{
      ..._kinds,
      'literal': <RegExp>[_literal],
      'member': <RegExp>[_member],
    }.forEach((String kind, List<RegExp> patterns) {
      for (final RegExp pattern in patterns) {
        for (final RegExpMatch match in pattern.allMatches(source)) {
          found
              .putIfAbsent(feature, () => <String, Set<String>>{})
              .putIfAbsent(kind, () => <String>{})
              .add(match[1]!);
        }
      }
    });
  }
  return found;
}

Map<String, Object> toJson(Inventory inventory) => <String, Object>{
      for (final String feature in inventory.keys.toList()..sort())
        feature: <String, Object>{
          for (final String kind in _kinds.keys)
            if (inventory[feature]![kind] != null)
              kind: inventory[feature]![kind]!.toList()..sort(),
        },
    };

void main(List<String> arguments) {
  final Inventory now = readTheApp();
  if (!arguments.contains('--matrix')) {
    stdout.writeln(const JsonEncoder.withIndent(' ').convert(toJson(now)));
    return;
  }

  final Map<String, dynamic> before =
      jsonDecode(File('test/feature_baseline.json').readAsStringSync())
          as Map<String, dynamic>;
  final StringBuffer page = StringBuffer('''
# Every function of the seller app, before and after the redesign

Written by `dart run tool/feature_inventory.dart --matrix` from the source. "Before" is
`test/feature_baseline.json`, taken at the baseline commit; `test/no_feature_is_lost_test.dart` fails
when anything of it is no longer reached, and names it.

| Feature | Pages | Dialogs and sheets | Actions | Fields | Server addresses | Permissions | Words | Lost |
|---|---:|---:|---:|---:|---:|---:|---:|---|
''');
  before.forEach((String feature, dynamic kinds) {
    int count(String kind) =>
        ((kinds as Map<String, dynamic>)[kind] as List<dynamic>?)?.length ?? 0;
    final List<String> lost = <String>[
      for (final MapEntry<String, dynamic> kind
          in (kinds as Map<String, dynamic>).entries)
        for (final dynamic name in kind.value as List<dynamic>)
          if (!isStillThere(
              now,
              movedTo['$feature/${kind.key}/$name'] ?? feature,
              kind.key,
              name as String))
            name,
    ];
    page.writeln(
        '| $feature | ${count('page')} | ${count('sheet')} | ${count('action')} | '
        '${count('field')} | ${count('address')} | ${count('permission')} | ${count('word')} | '
        '${lost.isEmpty ? 'none' : lost.join(', ')} |');
  });
  page.writeln('\n## By name\n');
  before.forEach((String feature, dynamic kinds) {
    page.writeln('### $feature\n');
    (kinds as Map<String, dynamic>).forEach((String kind, dynamic names) {
      page.writeln('* $kind: ${(names as List<dynamic>).join(', ')}');
    });
    page.writeln();
  });
  Directory('docs').createSync();
  File('docs/FEATURE_PRESERVATION.md').writeAsStringSync(page.toString());
}
