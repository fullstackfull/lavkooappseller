/// A number of a kept copy of a product: the server hands the copy out as it was written down, and an older one may hold its numbers as text.
double? doubleOf(Object? written) =>
    written is num ? written.toDouble() : double.tryParse('$written');

/// [number] as a hand would type it: without decimals that say nothing.
String typed(num number) =>
    number == number.roundToDouble() ? '${number.toInt()}' : '$number';

int? intOf(Object? written) => doubleOf(written)?.toInt();

/// Yes or no, whichever way it was written down: a flag of the database comes as 1 or 0.
bool? flagOf(Object? written) => switch ('$written') {
      'true' || '1' => true,
      'false' || '0' => false,
      _ => null
    };
