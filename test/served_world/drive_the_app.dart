import 'a_round_of_the_app.dart';
import 'hand.dart';

/// The app in the hand of whoever asks: `curl --data-binary 'tap {wallet}' http://127.0.0.1:8599`, or a file of such lines (`LINES`).
void main() => ARound.run('the app does what it is told', obeyWhoAsks,
    isSignedIn: told('SIGNED_OUT') != '1', minutes: 600);
