import 'package:flutter/material.dart';

/// Holds the messages of the app above every page, sheet and dialog. Held by the page, as they are by default, a message about a sheet is
/// drawn under that sheet, where nobody sees it.
class MessagesAboveAllWidget extends StatelessWidget {
  final Widget child;

  const MessagesAboveAllWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          resizeToAvoidBottomInset: false,
          body: SizedBox.expand(child: child),
        ),
      );
}
