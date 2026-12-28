import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

/// The shape of a conversation while it is being read: bubbles from both sides.
class ChatShimmerWidget extends StatelessWidget {
  const ChatShimmerWidget({super.key});

  static const List<(bool isMine, double wide, double high)> _bubbles =
      <(bool, double, double)>[
    (true, .5, 46),
    (false, .68, 68),
    (false, .42, 46),
    (true, .74, 90),
    (true, .36, 46),
    (false, .6, 68),
    (true, .52, 46),
  ];

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    return ListView(
      reverse: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        for (final (bool isMine, double wide, double high) in _bubbles)
          Align(
            alignment: isMine
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: SizedBox(
              width: width * wide,
              child: LavkooBonesWidget(
                  height: high,
                  count: 1,
                  padding: const EdgeInsets.only(bottom: 12)),
            ),
          ),
      ],
    );
  }
}
