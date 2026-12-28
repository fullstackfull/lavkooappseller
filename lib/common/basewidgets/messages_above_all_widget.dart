import 'package:flutter/material.dart';

/// Holds the messages of the app above every page, sheet and dialog. Held by the page, as they are by default, a message about a sheet is
/// drawn under that sheet, where nobody sees it. The layer of its own above the pages is where a message hangs from the top of the screen.
class MessagesAboveAllWidget extends StatelessWidget {
  final Widget child;

  const MessagesAboveAllWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
        child: Overlay.wrap(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            resizeToAvoidBottomInset: false,
            body: SizedBox.expand(child: child),
          ),
        ),
      );
}
