/// "03:07": how long a sound or a film is, or how far it has come.
String playingTime(Duration time) {
  String two(int number) => number.toString().padLeft(2, '0');
  final String minutes =
      '${two(time.inMinutes.remainder(60))}:${two(time.inSeconds.remainder(60))}';

  return time.inHours == 0 ? minutes : '${time.inHours}:$minutes';
}
