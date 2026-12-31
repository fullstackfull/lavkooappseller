import 'dart:async';

import 'package:flutter/material.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_bottom_bar_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_gate_widget.dart';
import 'package:syriacosmeticsmanger/common/basewidgets/lavkoo/lavkoo_scene_widget.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/controllers/platform_admin_controller.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/domain/repositories/platform_admin_token_store.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/platform_admin_screen_guard.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_sign_out.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_state_widgets.dart';
import 'package:syriacosmeticsmanger/features/platform_admin/widgets/platform_admin_step_up_dialog.dart';
import 'package:syriacosmeticsmanger/localization/language_constrants.dart';

/// Stands around the shell. Once the shell was out of sight for [PlatformAdminController.backgroundGrace], because
/// another app was in front, the shell was left or the phone closed the app, the second factor is asked for before
/// anything is shown again.
///
/// What was open stays open under the lock, so a form half filled in is still there after it. While the shell is open no
/// screenshot can be taken of it, where the phone allows that to be said ([PlatformAdminScreenGuard]).
class PlatformAdminLock extends StatefulWidget {
  const PlatformAdminLock({
    super.key,
    required this.controller,
    required this.child,
    this.leftAt = const SecurePlatformAdminLeftAt(),
  });

  final PlatformAdminController controller;
  final Widget child;
  final SecurePlatformAdminLeftAt leftAt;

  @override
  State<PlatformAdminLock> createState() => _PlatformAdminLockState();
}

enum _Door {
  /// Whether the shell was away for long is still being looked up.
  unknown,
  open,

  /// Closed before anything of this opening was shown.
  closed,

  /// Closed over the pages that were open.
  closedOver,
}

class _PlatformAdminLockState extends State<PlatformAdminLock>
    with WidgetsBindingObserver {
  _Door _door = _Door.unknown;
  DateTime? _leftAt;
  Route<void>? _cover;

  bool get _isSignedIn =>
      widget.controller.stage == PlatformAdminStage.signedIn;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.controller.addListener(_onStage);
    PlatformAdminScreenGuard.shellOpened();
    unawaited(_lookUp());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_onStage);
    PlatformAdminScreenGuard.shellClosed();
    if (_isSignedIn && _door == _Door.open) {
      unawaited(widget.leftAt.write(widget.controller.now));
    }
    super.dispose();
  }

  Future<void> _lookUp() async {
    final DateTime? leftAt = await widget.leftAt.read();
    if (!mounted || _door != _Door.unknown) return;

    setState(() => _door = _wasAwayTooLong(leftAt) ? _Door.closed : _Door.open);
    _onStage();
  }

  /// A clock that was set back proves nothing, so it does not open the door.
  bool _wasAwayTooLong(DateTime? leftAt) {
    if (leftAt == null) return false;

    final Duration away = widget.controller.now.difference(leftAt);
    return away.isNegative || away >= widget.controller.backgroundGrace;
  }

  /// Who is about to sign in proves who they are by that, and a session that ended has nothing left to lock.
  void _onStage() {
    final PlatformAdminStage stage = widget.controller.stage;
    if (stage == PlatformAdminStage.signedIn ||
        stage == PlatformAdminStage.restoring ||
        stage == PlatformAdminStage.restoreFailed) {
      return;
    }

    _open();
  }

  void _open() {
    _leftAt = null;
    unawaited(widget.leftAt.clear());

    final Route<void>? cover = _cover;
    _cover = null;
    if (cover != null && cover.isActive) cover.navigator?.removeRoute(cover);
    if (mounted && _door != _Door.open) setState(() => _door = _Door.open);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isSignedIn || _door != _Door.open) return;

    if (state == AppLifecycleState.paused) {
      _leftAt = widget.controller.now;
      unawaited(widget.leftAt.write(_leftAt!));
    } else if (state == AppLifecycleState.resumed && _leftAt != null) {
      final bool isTooLong = _wasAwayTooLong(_leftAt);
      _leftAt = null;
      isTooLong ? _close() : unawaited(widget.leftAt.clear());
    }
  }

  /// Covers every page and every sheet the shell has opened, each of which is a route over it.
  void _close() {
    FocusManager.instance.primaryFocus?.unfocus();
    final Route<void> cover = PageRouteBuilder<void>(
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (_, __, ___) => PopScope<void>(
        canPop: false,
        onPopInvokedWithResult: (bool isGone, _) {
          if (!isGone) _leave();
        },
        child: _page(),
      ),
    );
    _cover = cover;
    setState(() => _door = _Door.closedOver);
    Navigator.of(context).push(cover);
  }

  Widget _page() => _TheLock(
      controller: widget.controller,
      onProved: _open,
      onSignOut: _signOut,
      onLeave: _leave);

  /// Takes away whatever was opened over the shell, the lock among it. The shell itself is closed first, so that nothing
  /// of it is seen on the way out.
  NavigatorState _backToTheShell() {
    setState(() => _door = _Door.closed);
    final NavigatorState navigator = Navigator.of(context);
    final ModalRoute<Object?>? shell = ModalRoute.of(context);
    _cover = null;
    navigator
        .popUntil((Route<dynamic> route) => route == shell || route.isFirst);

    return navigator;
  }

  /// Back to where the shell was opened from. It is still locked the next time.
  void _leave() => _backToTheShell().pop();

  Future<void> _signOut() async {
    _backToTheShell();
    await signOutOfPlatformAdmin(context, widget.controller);
  }

  @override
  Widget build(BuildContext context) => !_isSignedIn || _door == _Door.open
      ? widget.child
      : switch (_door) {
          _Door.unknown => const Scaffold(body: PlatformAdminLoader()),
          _Door.closed => _page(),
          _ => widget.child,
        };
}

/// The page before the locked shell. It says nothing of what lies behind it, not even whose it is.
class _TheLock extends StatelessWidget {
  const _TheLock(
      {required this.controller,
      required this.onProved,
      required this.onSignOut,
      required this.onLeave});

  final PlatformAdminController controller;
  final VoidCallback onProved;
  final VoidCallback onSignOut;
  final VoidCallback onLeave;

  Future<void> _prove(BuildContext context) async {
    final bool isProved = await showPlatformStepUpDialog(context, controller,
            act: getTranslated('platform_admin_unlock', context)) ??
        false;
    if (isProved) onProved();
  }

  @override
  Widget build(BuildContext context) => LavkooGateWidget(
        plate: getTranslated('platform_admin_title', context),
        title: getTranslated('platform_admin_is_locked', context)!,
        note: getTranslated('platform_admin_is_locked_note', context),
        standing: const LavkooSceneWidget(LavkooScene.lock,
            size: LavkooGateWidget.height),
        onBack: onLeave,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              LavkooBusyButtonWidget(
                icon: Icons.lock_open_rounded,
                text: getTranslated('platform_admin_unlock', context)!,
                isBusy: false,
                onPressed: () => _prove(context),
              ),
              const SizedBox(height: 8),
              TextButton(
                  onPressed: onSignOut,
                  child:
                      Text(getTranslated('logout', context)!)),
            ]),
      );
}
