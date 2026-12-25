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
    _kinds.forEach((String kind, List<RegExp> patterns) {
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
          if (!(now[feature]?[kind.key]?.contains(name) ?? false)) '$name',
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
