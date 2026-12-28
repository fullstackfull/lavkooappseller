import 'package:flutter/foundation.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_capability_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_failure.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_level.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_management_models.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/models/platform_admin_market_models.dart';

/// One answer a part of the shell holds: what it is of, what came back, and whether it is being asked for.
class PlatformAdminHeld<T> {
  T? _value;
  PlatformAdminFailure? _failure;
  String? _of;
  int _turn = 0;
  bool _isLoading = false;

  T? get value => _value;
  PlatformAdminFailure? get failure => _failure;
  bool get isLoading => _isLoading;

  /// Whether [question] is what this is the answer to, or will be.
  bool isOf(String question) => _of == question;
}

/// What every part of the daily management has in common: it reads for the market in view, holds one answer of each
/// kind, writes one thing at a time, and leaves the session, the market and the grant to [PlatformAdminController].
///
/// An answer is kept with the market and the grant it was asked under. Once either changes, what was held is dropped
/// before anything else is asked, so no row of one market is ever shown under the name of another.
abstract class PlatformAdminPartController extends ChangeNotifier {
  PlatformAdminPartController({required this.session});

  final PlatformAdminController session;

  bool _isDisposed = false;
  bool _isWriting = false;
  PlatformAdminFailure? _refusal;

  bool get isWriting => _isWriting;

  /// Why the last write came to nothing, until the next one or [forgetRefusal].
  PlatformAdminFailure? get refusal => _refusal;

  bool get needsOneMarket => session.market == PlatformMarketCode.all;

  /// Whether an act of the daily operations is offered: its key is in the grant, and the grant is of the class.
  bool may(PlatformCapability capability) =>
      session.can(capability) &&
      session.isAtLeast(PlatformAdminLevel.dailyOperations);

  /// The question behind an answer: what it is [of], under the grant it is asked with.
  @protected
  String asked(String of) => '${session.accessEpoch}/$of';

  @protected
  Future<void> read<T>(
    PlatformAdminHeld<T> held, {
    required String of,
    required Future<PlatformAdminResult<T>> Function() ask,
    bool force = false,
  }) async {
    final String under = asked(of);
    final bool isAnother = held._of != under;
    if (!isAnother && !force && (held._isLoading || held._value != null)) {
      return;
    }

    if (isAnother) held._value = null;
    held
      .._of = under
      .._failure = null
      .._isLoading = true;
    final int turn = ++held._turn;
    tell();

    final PlatformAdminResult<T> result = await ask();
    if (_isDisposed || turn != held._turn) return;

    held
      .._isLoading = false
      .._failure = result.failure
      .._value = result.value ?? held._value;
    tell();
    await session.hear(result.failure);
  }

  @protected
  Future<void> readMore<T>(
    PlatformAdminHeld<PlatformManagedPage<T>> held,
    Future<PlatformAdminResult<PlatformManagedPage<T>>> Function(int page) ask,
  ) async {
    final PlatformManagedPage<T>? soFar = held._value;
    if (soFar == null || !soFar.hasMore || held._isLoading) return;

    held._isLoading = true;
    final int turn = ++held._turn;
    tell();

    final PlatformAdminResult<PlatformManagedPage<T>> result =
        await ask(soFar.page + 1);
    if (_isDisposed || turn != held._turn) return;

    final PlatformManagedPage<T>? next = result.value;
    held
      .._isLoading = false
      .._failure = result.failure
      .._value = next == null ? soFar : soFar.followedBy(next);
    tell();
    await session.hear(result.failure);
  }

  /// Puts what a write answered in place of what is held, without asking again.
  @protected
  void keep<T>(PlatformAdminHeld<T> held, T value) {
    held._value = value;
    tell();
  }

  @protected
  void drop(PlatformAdminHeld<Object?> held) {
    held
      .._of = null
      .._value = null
      .._failure = null
      .._isLoading = false
      .._turn += 1;
  }

  /// Sends one write, and none while another is on its way. The value it answered, or null with the reason in [refusal].
  @protected
  Future<T?> write<T>(Future<PlatformAdminResult<T>> Function() act) async {
    if (_isWriting) return null;

    _isWriting = true;
    _refusal = null;
    tell();

    final PlatformAdminResult<T> result = await act();
    if (_isDisposed) return null;

    _isWriting = false;
    _refusal = result.failure;
    tell();
    await session.hear(result.failure);
    return result.value;
  }

  void forgetRefusal() {
    if (_refusal == null) return;

    _refusal = null;
    tell();
  }

  /// Drops everything that is held, for a phone that was put away.
  void forget();

  @protected
  void tell() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
