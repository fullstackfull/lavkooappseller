/// 10 for 10.0, and 12.5 as it is.
String plainNumber(double? number) =>
    '${number ?? 0}'.replaceFirst(RegExp(r'\.0$'), '');
