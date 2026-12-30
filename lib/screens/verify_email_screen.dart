import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../state/locale_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class VerifyEmailScreen extends StatefulWidget {
  final AuthService auth;
  final LocaleController localeController;
  final String email;

  /// Called once verification is confirmed; the root gate opens Home.
  final VoidCallback onVerified;
  const VerifyEmailScreen({
    super.key,
    required this.auth,
    required this.localeController,
    required this.email,
    required this.onVerified,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  Timer? _autoCheck;
  Timer? _cooldownTimer;
  int _cooldown = 0;
  bool _checking = false;
  bool _resending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Auto-check every 4 seconds while this screen is open.
    _autoCheck = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _check(silent: true),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoCheck?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // User returns from the mail app -> check immediately.
    if (state == AppLifecycleState.resumed) _check(silent: true);
  }

  Future<void> _check({required bool silent}) async {
    if (_checking) return;
    _checking = true;
    try {
      final verified = await widget.auth.refreshVerified();
      if (!mounted) return;
      if (verified) {
        widget.onVerified();
      } else if (!silent) {
        showAppSnack(context, AppStrings.of(context).notVerifiedYet);
      }
    } on AuthFailure catch (e) {
      if (mounted && !silent) {
        showAppSnack(context, AppStrings.of(context).authError(e.code));
      }
    } finally {
      _checking = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _resend() async {
    final s = AppStrings.of(context);
    if (_resending || _cooldown > 0) return;
    setState(() => _resending = true);
    try {
      await widget.auth.resendVerification();
      if (!mounted) return;
      showAppSnack(context, s.resendDone);
      setState(() => _cooldown = 60);
      _cooldownTimer?.cancel();
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) {
          t.cancel();
          return;
        }
        setState(() => _cooldown--);
        if (_cooldown <= 0) t.cancel();
      });
    } on AuthFailure catch (e) {
      if (mounted) showAppSnack(context, s.authError(e.code));
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: AppColors.red,
      body: Column(
        children: [
          AuthHeader(
            localeController: widget.localeController,
            mascotHeight: 138,
          ),
          Expanded(
            child: AuthSheet(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.mark_email_unread_outlined,
                      size: 52,
                      color: AppColors.red,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      s.verifyTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      s.verifySubtitle(widget.email),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.greyText,
                        fontSize: 15,
                        height: 1.55,
                      ),
                    ),
                    const SizedBox(height: 26),
                    PrimaryButton(
                      label: s.iVerified,
                      loading: _checking,
                      onPressed: () => _check(silent: false),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: (_cooldown > 0 || _resending) ? null : _resend,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.red, width: 1.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      child: Text(
                        _cooldown > 0 ? s.resendIn(_cooldown) : s.resend,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => widget.auth.signOut(),
                      child: Text(
                        s.signOut,
                        style: const TextStyle(
                          color: AppColors.greyText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
