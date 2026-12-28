/// The days a list of requests is read for. The server knows them by [name] in its own spelling.
enum RefundPeriod {
  all('all', 'all_time'),
  today('today', 'today'),
  thisWeek('this_week', 'this_week'),
  thisMonth('this_month', 'this_month'),
  chosenDays('custom_date', 'custom_date');

  const RefundPeriod(this.asked, this.word);

  /// What the server is asked with.
  final String asked;
  final String word;

  static RefundPeriod of(String asked) =>
      values.firstWhere((RefundPeriod period) => period.asked == asked,
          orElse: () => all);
}
