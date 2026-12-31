/// What the server said to a member: what was asked for, or why it was refused.
class MemberAnswer {
  const MemberAnswer.taken(this.body)
      : why = null,
        faults = const <String, String>{},
        isOver = false;

  const MemberAnswer.refused(String this.why,
      {this.faults = const <String, String>{}, this.isOver = false})
      : body = const <String, dynamic>{};

  final Map<String, dynamic> body;

  /// A key of the app's words or a sentence of the server; nothing where it was taken.
  final String? why;

  /// What is wrong with a field, under the name the server knows it by.
  final Map<String, String> faults;

  /// The sign-in is no good any more.
  final bool isOver;

  bool get isTaken => why == null;
}
