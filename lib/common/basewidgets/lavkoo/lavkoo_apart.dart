/// Sets a piece of another direction apart inside a sentence, such as a Latin name, an amount or an
/// hour in Arabic, so that neither turns the other round.
String lavkooApart(String piece) => '\u2068$piece\u2069';

/// Keeps an amount and its currency on one line inside a sentence.
String lavkooTogether(String piece) => piece.replaceAll(' ', '\u00A0');

final RegExp _numberAtTheEnd = RegExp(r'\s+(\d+(?:\.\d+)?\s?[A-Za-z%]*)$');

final RegExp _quoted = RegExp('«([^»]*)»');

/// A sentence of the server that names something between «these marks»: the name is set apart, so that
/// the marks stay around it whichever way it is written.
String lavkooQuotesApart(String sentence) => sentence.replaceAllMapped(
    _quoted, (Match name) => '«${lavkooApart(name[1]!)}»');

/// The name of a product as it is written on a card: a number at its end keeps to the word before it
/// and never stands alone on the next line.
String lavkooProductName(String? name) =>
    (name ?? '').trim().replaceFirstMapped(_numberAtTheEnd,
        (Match number) => '\u00A0${number[1]!.replaceAll(' ', '\u00A0')}');
