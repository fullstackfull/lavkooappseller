/// A number of a kept copy of a product: the server hands the copy out as it was written down, and an older one may hold its numbers as text.
double? doubleOf(Object? written) =>
    written is num ? written.toDouble() : double.tryParse('$written');

int? intOf(Object? written) => doubleOf(written)?.toInt();
