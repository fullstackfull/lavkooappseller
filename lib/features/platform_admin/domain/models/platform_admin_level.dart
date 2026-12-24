/// The CLASS of act a platform admin grant belongs to (GCC-20), named the way the
/// server names it.
///
/// The server keeps two questions apart and so does the app. A CAPABILITY says
/// which part of the API a grant includes; a LEVEL says which class of act it may
/// make in that part. An operator may hold the key to a part and still not be of
/// the class that acts on it -- `platform_admin_level` answers that with a 403
/// `level_not_allowed` -- so a screen whose action belongs to a class is offered
/// only when BOTH are true.
///
/// **A level this build has never heard of reaches nothing**, which is exactly
/// what the server does with a grant row carrying one: the gate asks membership
/// of the levels that may be granted before it asks whether the level is high
/// enough, so a row at level 3 is refused rather than read as "higher than 2".
/// [parse] answering null is the app saying the same thing, and it is the safe
/// reading -- a class the app cannot show is a class it must not offer.
enum PlatformAdminLevel {
  /// Read-only monitoring: every grant is at least this.
  monitor(1),

  /// Daily operations, authorised by the owner on 2026-12-20. The acts of this
  /// class change business data and each one asks for its own capability, this
  /// level and a second factor proved minutes ago.
  dailyOperations(2);

  const PlatformAdminLevel(this.value);

  /// The number the server stores and `GET /me` reports.
  final int value;

  /// The class this number names, or null for a number this build has never heard of.
  static PlatformAdminLevel? parse(int value) {
    for (final PlatformAdminLevel level in PlatformAdminLevel.values) {
      if (level.value == value) return level;
    }
    return null;
  }
}
