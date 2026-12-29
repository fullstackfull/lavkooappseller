/// Whether what was typed can be an address of e-mail: something, one @, and a domain with an ending. The domain may hold a hyphen and
/// more than one dot.
class EmailChecker {
  static final RegExp _address = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@.]{2,}$');

  static bool isNotValid(String email) => !_address.hasMatch(email);
}
