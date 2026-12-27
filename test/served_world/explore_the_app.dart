import 'a_round_of_the_app.dart';

/// Every page of the app and everything on it, one entry of the menu after the other (`ENTRIES`, or `tab:<word>` for a tab of the foot):
///
/// `SERVED_WORLD_ADDRESS=… OUT=… ROUND=… EMAIL=… PASSWORD=… PICTURE=… ENTRIES=wallet,coupons flutter test --dart-define=SHOP_ADDRESS=…
/// --dart-define=GCC_STOREFRONTS_ENABLED=true --dart-define=GCC_ROLE_SCREENS_ENABLED=true test/served_world/explore_the_app.dart`
void main() =>
    ARound.run('every page is opened and everything on it is touched',
        (ARound round) async {
      for (final String entry in told('ENTRIES').split(',')) {
        Future<void> go() async {
          if (entry.startsWith('tab:')) {
            await round.home();
            await round.tab(entry.substring(4));
          } else {
            await round.entry(entry);
          }
        }

        try {
          await go();
          await round.explorer.explore(
              again: go,
              leave: entry == 'tab:home' ? null : RegExp('nav_bar'),
              depth: int.parse(told('DEPTH', '4')));
        } catch (error) {
          round.explorer.write(<String, Object?>{
            'round': round.explorer.round,
            'entry': entry,
            'stopped': '$error'.split('\n').take(3).join(' ')
          });
        }
      }
    });
