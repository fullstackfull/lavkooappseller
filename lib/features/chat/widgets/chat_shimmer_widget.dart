import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bones_widget.dart';

class ChatShimmerWidget extends StatelessWidget {
  const ChatShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;

    return ListView(
      reverse: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        for (int index = 0; index < 8; index++)
          Align(
            alignment: index.isEven ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
            child: SizedBox(
              width: width * (index % 3 == 0 ? .62 : .44),
              child: const LavkooBonesWidget(height: 46, count: 1, padding: EdgeInsets.only(bottom: 10)),
            ),
          ),
      ],
    );
  }
}
