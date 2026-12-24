/// What a delivery man holds in ONE currency, as the server lists it beside the
/// figures it always answered.
///
/// The cash of a delivery man and what he earned are in the currencies of the
/// orders they came from, and riyals and dinars are never one figure. The list
/// is answered only where the platform keeps them apart; without it, or with
/// nothing in it but the platform's own money, every screen reads the figures
/// it always read.
class RiderBalance {
  const RiderBalance({
    required this.currencyCode,
    required this.decimals,
    required this.isPlatformMoney,
    this.currentBalance = 0,
    this.cashInHand = 0,
    this.pendingWithdraw = 0,
    this.totalWithdraw = 0,
    this.withdrawableBalance = 0,
    this.totalEarn = 0,
  });

  factory RiderBalance.fromJson(Map<String, dynamic> json) {
    double figure(String name) => double.tryParse('${json[name]}') ?? 0;

    return RiderBalance(
      currencyCode: '${json['currency_code'] ?? ''}',
      decimals: int.tryParse('${json['decimals']}') ?? 2,
      isPlatformMoney: json['is_platform_money'] == true,
      currentBalance: figure('current_balance'),
      cashInHand: figure('cash_in_hand'),
      pendingWithdraw: figure('pending_withdraw'),
      totalWithdraw: figure('total_withdraw'),
      withdrawableBalance: figure('withdrawable_balance'),
      totalEarn: figure('total_earn'),
    );
  }

  final String currencyCode;
  final int decimals;

  /// Whether this is the money the platform keeps its own accounts in, which is
  /// what the figures outside the list are.
  final bool isPlatformMoney;

  final double currentBalance;
  final double cashInHand;
  final double pendingWithdraw;
  final double totalWithdraw;
  final double withdrawableBalance;
  final double totalEarn;

  /// The balances of an answer that say more than the figures beside them, or
  /// none: an older server answers no list, and a list of the platform's own
  /// money alone repeats those figures.
  static List<RiderBalance> listOf(Map<String, dynamic> answer) {
    final Object? listed = answer['balances_by_currency'];
    final List<RiderBalance> balances = listed is List
        ? listed
            .whereType<Map<String, dynamic>>()
            .map(RiderBalance.fromJson)
            .toList()
        : <RiderBalance>[];

    return balances.every((RiderBalance balance) => balance.isPlatformMoney)
        ? <RiderBalance>[]
        : balances;
  }
}
