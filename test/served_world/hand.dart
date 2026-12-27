import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syriacosmeticsmanger/core/app_context.dart';
import 'package:syriacosmeticsmanger/features/pos/controllers/offline_sales_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/notification/models/notification_body.dart';
import 'package:syriacosmeticsmanger/notification/my_notification.dart';

import 'a_phone_of_the_tests.dart';
import 'a_round_of_the_app.dart';

/// Does with the app what a line says, and answers what became of it. `{a_key}` in a line is that word of the app in its language.
///
/// `tap TEXT`, `tap ~PART`, `tap TEXT @2` (the second one), `touch LINE` (of the source, with `@2`), `type LABEL = VALUE` (or `type #0 = VALUE`),
/// `see TEXT`, `gone TEXT`, `back`, `home`, `tab KEY`, `entry KEY`, `scroll 300`, `shot NAME`, `page`, `asked`, `wait 1000`,
/// `net off`, `net 500`, `net on` (what the app meets when it asks), `older 3` (unsent sales of the till were taken three days before),
/// `sql QUESTION => ANSWER`, `prove WORDS` (writes down what was asked and seen since the last proof), `explore DEPTH`,
/// `shown WORDS` (writes down which values of the server's answers stand on the page, from its top to its end).
class Hand {
  Hand(this.round);

  final ARound round;
  final List<String> _seen = <String>[];
  final List<String> _failed = <String>[];

  /// Posts that change nothing, or belong to every opening of the app.
  static final RegExp _asksOnly =
      RegExp(r'/(orders/list|auth/login|language-change)(\?|$)');

  /// What the database answered to a question that expected nothing.
  final List<String> _read = <String>[];

  String _said(String text) => text.replaceAllMapped(
      RegExp(r'\{(\w+)\}'), (Match key) => round.word(key[1]!));

  (String, int) _which(String text) {
    final Match? at = RegExp(r'^(.*?) @(\d+)$').firstMatch(text);
    return at == null ? (text, 1) : (at[1]!, int.parse(at[2]!));
  }

  Finder _text(String text) => text.startsWith('~')
      ? find.textContaining(text.substring(1), findRichText: true)
      : find.byWidgetPredicate((Widget widget) =>
          widget is RichText &&
          widget.text.toPlainText(includePlaceholders: false).trim() == text);

  /// Whether [text] stands on the page or in one of its fields; one pass over the page.
  Finder _written(String text) =>
      find.byWidgetPredicate((Widget widget) => switch (widget) {
            RichText() => text.startsWith('~')
                ? widget.text
                    .toPlainText(includePlaceholders: false)
                    .contains(text.substring(1))
                : widget.text.toPlainText(includePlaceholders: false).trim() ==
                    text,
            EditableText() => widget.controller.text == text,
            _ => false,
          });

  static String _nameOf(TextField field) => <String?>[
        field.decoration?.labelText,
        field.decoration?.hintText,
        for (final Widget? part in <Widget?>[
          field.decoration?.label,
          field.decoration?.hint
        ])
          part is Text
              ? part.data ?? part.textSpan?.toPlainText()
              : part is RichText
                  ? part.text.toPlainText()
                  : null,
      ].whereType<String>().join(' ');

  Finder _field(String name) {
    if (name.startsWith('#')) {
      return find.byType(TextField).at(int.parse(name.substring(1)));
    }
    final (String text, int which) = _which(name);
    final Finder found = find.byWidgetPredicate((Widget widget) =>
        widget is TextField && _nameOf(widget).contains(text));
    return found.evaluate().length >= which ? found.at(which - 1) : found;
  }

  Future<void> _bring(Finder wanted) async {
    if (wanted.evaluate().isEmpty) {
      await round.explorer.settle(most: 6000);
    }
    if (wanted.evaluate().isEmpty) {
      await round.explorer.scrollTo(wanted);
    }
    if (wanted.evaluate().isEmpty) {
      throw StateError('not on the page');
    }
  }

  /// What answers a finger and is written on line [text] of the source, or carries that mark, however far down the page.
  Future<Iterable<({Element element, String line, String label, String kind})>>
      _touchables(String text) async {
    Iterable<({Element element, String line, String label, String kind})>
        found() => round.explorer.touchable.where(
            (one) => one.line.contains(text) || one.label.contains(text));
    if (found().isEmpty) {
      await round.explorer.scrollUntil(() => found().isNotEmpty);
    }
    return found();
  }

  Future<String> obey(String line) async {
    final int space = line.indexOf(' ');
    final String verb = space < 0 ? line : line.substring(0, space);
    final String rest =
        _said(space < 0 ? '' : line.substring(space + 1).trim());
    final AnswersOf now = AnswersOf(round);
    try {
      switch (verb) {
        case 'tap':
          final (String text, int which) = _which(rest);
          final Finder wanted = _text(text);
          await _bring(wanted);
          await round.explorer.hearItOut();
          await round.tapOn(text == rest ? wanted.last : wanted.at(which - 1));
        case 'touch':
          final (String text, int which) = _which(rest);
          final touchables = (await _touchables(text)).toList();
          if (touchables.length < which) {
            throw StateError('not on the page');
          }
          final Element element = touchables[which - 1].element;
          await round.tapOn(
              find.byElementPredicate((Element other) => other == element));
        case 'type':
          final int cut = '$rest '.indexOf(' = ');
          final Finder field = _field(rest.substring(0, cut));
          await _bring(field);
          await round.type(field, '$rest '.substring(cut + 3).trim());
        case 'password':
          final Finder secret = _field(rest);
          await _bring(secret);
          await round.type(secret, told('PASSWORD'));
        case 'proof':
          await round.explorer.pump(600);
          if (find.byType(PlatformAdminStepUpDialog).evaluate().isNotEmpty) {
            await round.type(
                find
                    .descendant(
                        of: find.byType(PlatformAdminStepUpDialog),
                        matching: find.byType(TextField))
                    .first,
                rest);
            await round.tester.tap(find
                .descendant(
                    of: find.byType(PlatformAdminStepUpDialog),
                    matching: find.byType(ElevatedButton))
                .last);
            await round.explorer.settle();
          }
        case 'enter':
          await round.tester.testTextInput.receiveAction(
              TextInputAction.values.byName(rest.isEmpty ? 'done' : rest));
          await round.explorer.settle();
        case 'see':
          await round.explorer.settle(most: 6000);
          final Finder written = _written(rest);
          if (written.evaluate().isEmpty) {
            await round.explorer.scrollTo(written);
          }
          _note(written.evaluate().isNotEmpty, 'see $rest');
        case 'gone':
          _note(_text(rest).evaluate().isEmpty, 'gone $rest');
        case 'back':
          await round.explorer.back();
        case 'home':
          await round.home();
        case 'tab':
          await round.home();
          await round.tab(line.substring(4).trim());
        case 'entry':
          await round.entry(line.substring(6).trim());
        case 'scroll':
          await round.explorer.scrollBy(double.parse(rest));
        case 'pull':
          await round.explorer.pullDown();
        case 'shot':
          return await round.explorer.photograph(rest);
        case 'net':
          round.explorer.network = rest;
        case 'older':
          final SharedPreferences kept = GetIt.instance<SharedPreferences>();
          for (final String key in kept
              .getKeys()
              .where((String key) => key.startsWith('offline_pos_orders'))) {
            final Object? sales = kept.get(key);
            if (sales is List) {
              await kept.setStringList(key, <String>[
                for (final Object? sale in sales)
                  jsonEncode(<String, dynamic>{
                    ...jsonDecode('$sale') as Map<String, dynamic>,
                    'created_at': DateTime.now()
                        .subtract(Duration(days: int.parse(rest)))
                        .toIso8601String()
                  }),
              ]);
            }
          }
          Provider.of<OfflineSalesController>(navigatorKey.currentContext!,
                  listen: false)
              .loadFromStorage();
        case 'pushed':
          await MyNotification.open(NotificationBody.fromJson(
              (jsonDecode(rest) as Map<String, dynamic>)));
          await round.explorer.settle();
        case 'camera':
          ARound.underTheCamera = rest;
        case 'wait':
          await round.explorer.pump(int.parse(rest));
        case 'sql':
          final List<String> parts = rest.split(' => ');
          final String answer = ask(parts.first);
          if (parts.length == 1) {
            _read.add('${parts.first} = $answer');
            return answer;
          }
          _note(answer == parts[1].trim(),
              'database: ${parts.first} = $answer${answer == parts[1].trim() ? '' : ' and not ${parts[1].trim()}'}');
        case 'file':
          final List<String> parts = rest.split(' => ');
          final List<File> kept = filesOfThePhone
              .listSync()
              .whereType<File>()
              .where(
                  (File one) => one.uri.pathSegments.last.contains(parts.first))
              .toList();
          final String text =
              kept.isEmpty ? '' : latin1.decode(kept.last.readAsBytesSync());
          final String wanted = latin1.decode(utf8.encode(parts[1].trim()));
          _note(text.contains(wanted),
              'the file ${parts.first} of the phone (${text.length} bytes) holds ${parts[1].trim()}');
        case 'explore':
          await round.explorer
              .explore(again: () async {}, depth: int.parse(rest));
        case 'signin':
          final List<String> who = rest.split(' ');
          await round.signIn(
              email: who.first, password: who.length > 1 ? who[1] : null);
        case 'forget':
          _seen.clear();
          _read.clear();
          _failed.clear();
          round.explorer.asked.clear();
          round.explorer.thrown.clear();
        case 'prove':
          final bool hasChanged = round.explorer.asked.any(
              (Map<String, Object?> one) =>
                  one['method'] == 'OPENS' ||
                  (one['method'] != 'GET' &&
                      '${one['status']}'.startsWith('2') &&
                      !_asksOnly.hasMatch('${one['path']}')));
          if (!hasChanged && _seen.isEmpty) {
            _failed.add(
                'nothing was changed at the server and nothing was checked');
          }
          final Map<String, Object?> fact = <String, Object?>{
            'round': round.explorer.round,
            'proof': rest,
            'ok': _failed.isEmpty,
            'page': round.explorer.here,
            'seen': _seen.toList(),
            if (_read.isNotEmpty) 'read': _read.toList(),
            'answered': _namedIn(rest),
            if (_failed.isNotEmpty) 'failed': _failed.toList(),
            'asked': round.explorer.asked.toList(),
            if (round.explorer.thrown.isNotEmpty)
              'thrown': round.explorer.thrown.toSet().toList(),
            'picture': await round.explorer.photograph(rest),
          };
          round.explorer.write(fact);
          final bool isGood = _failed.isEmpty;
          _seen.clear();
          _read.clear();
          _failed.clear();
          round.explorer.asked.clear();
          round.explorer.thrown.clear();
          return isGood
              ? 'PROVED $rest'
              : 'NOT PROVED $rest: ${fact['failed']}';
        case 'shown':
        case 'shown+':
          final Set<Object?> askedNow = <Object?>{
            for (final Map<String, Object?> one in round.explorer.asked)
              one['path']
          };
          final Map<String, List<String>> shown = await round.explorer
              .standing()
            ..removeWhere((String path, _) =>
                verb == 'shown' && !askedNow.contains(path));
          round.explorer.write(<String, Object?>{
            'round': round.explorer.round,
            'proof': rest,
            'ok': shown.isNotEmpty,
            'page': round.explorer.here,
            'shown': shown,
            'asked': round.explorer.asked.toList(),
            if (round.explorer.thrown.isNotEmpty)
              'thrown': round.explorer.thrown.toSet().toList(),
            'picture': await round.explorer.photograph(rest),
          });
          round.explorer.asked.clear();
          round.explorer.thrown.clear();
          return 'SHOWN ${shown.map((String path, List<String> values) => MapEntry<String, String>(path.replaceFirst('/api/', ''), '${values.length}: ${values.take(4).join(' / ')}'))}';
        case 'page':
          return round.explorer.describe(rest);
        default:
          return 'unknown: $verb';
      }
    } catch (error) {
      _failed.add('$line: ${'$error'.split('\n').first}');
      return 'FAILED $line: ${'$error'.split('\n').first}${now.said}';
    }
    return 'ok ${_failed.isEmpty ? '' : 'FAILED ${_failed.last}'}${now.said}';
  }

  /// The questions a proof names between its brackets, of those the server answered in this round.
  List<String> _namedIn(String proof) {
    final Iterable<String> named =
        (RegExp(r'\[(.+)\]$').firstMatch(proof)?.group(1) ?? '')
            .split(',')
            .map((String one) =>
                one.trim().split('?').first.replaceAll(RegExp(r'^/|/$'), ''))
            .where((String one) => one.contains(RegExp('[/-]')));

    return <String>[
      for (final String path in round.explorer.answered)
        if (named.any((String one) => path.contains('/$one'))) path
    ];
  }

  void _note(bool isSo, String what) {
    if (isSo) {
      _seen.add(what);
    } else {
      _failed.add(what);
    }
  }

  static String ask(String question) => '${Process.runSync('mariadb', <String>[
            '--default-character-set=utf8mb4',
            told('WORLD_DATABASE_NAME'),
            '-Ne',
            question
          ]).stdout}'
          .trim()
          .replaceAll('\n', ' ; ')
          .replaceAll('\t', ' ');
}

/// What was asked of the server, said by the app and thrown since this was made, in one line.
class AnswersOf {
  AnswersOf(this._round)
      : _asked = _round.explorer.asked.length,
        _thrown = _round.explorer.thrown.length;

  final ARound _round;
  final int _asked;
  final int _thrown;

  String get said {
    final List<Map<String, Object?>> asked =
        _round.explorer.asked.skip(_asked).toList();
    final List<String> thrown =
        _round.explorer.thrown.skip(_thrown).toSet().toList();
    return <String>[
      ' [${_round.explorer.here.lastOrNull ?? '?'}]',
      for (final Map<String, Object?> one in asked)
        '${one['status']} ${one['method']} ${one['path']}${one['said'] == null ? '' : ' ${one['said']}'}',
      if (_round.explorer.snack.isNotEmpty) 'says ${_round.explorer.snack}',
      if (thrown.isNotEmpty) 'THROWN $thrown',
    ].join(' · ');
  }
}

/// Lines from a file (`LINES`), or, one after the other, from whoever asks at `HAND` (a port of this computer).
Future<void> obeyWhoAsks(ARound round) async {
  final Hand hand = Hand(round);
  if (told('LINES').isNotEmpty) {
    for (final String line in File(told('LINES'))
        .readAsLinesSync()
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty && !line.startsWith('//'))) {
      final String answer = await hand.obey(line);
      File('${round.explorer.out.path}/answers.txt')
          .writeAsStringSync('$line\n    $answer\n', mode: FileMode.append);
    }
    return;
  }
  final HttpServer door = await HttpServer.bind(
      InternetAddress.loopbackIPv4, int.parse(told('HAND', '8599')));
  final List<HttpRequest> waiting = <HttpRequest>[];
  door.listen(waiting.add);
  for (;;) {
    if (waiting.isEmpty) {
      await round.explorer.pump();
      continue;
    }
    final HttpRequest request = waiting.removeAt(0);
    final List<String> lines = (await utf8.decodeStream(request))
        .split('\n')
        .map((String line) => line.trim())
        .where((String line) => line.isNotEmpty)
        .toList();
    for (final String line in lines) {
      if (line == 'end') {
        await request.response.close();
        await door.close(force: true);
        return;
      }
      request.response.writeln('$line -> ${await hand.obey(line)}');
      if (!line.startsWith('page') && !line.startsWith('sql')) {
        File('${round.explorer.out.path}/lines.txt')
            .writeAsStringSync('$line\n', mode: FileMode.append);
      }
    }
    await request.response.close();
  }
}
