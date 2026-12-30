import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../state/locale_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final AuthService auth;
  final LocaleController localeController;
  const ForgotPasswordScreen({
    super.key,
    required this.auth,
    required this.localeController,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final s = AppStrings.of(context);
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await widget.auth.sendPasswordReset(_email.text);
      if (mounted) setState(() => _sent = true);
    } on AuthFailure catch (e) {
      if (mounted) showAppSnack(context, s.authError(e.code));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      backgroundColor: AppColors.red,
      resizeToAvoidBottomInset: true,
      body: Column(
        children: [
          AuthHeader(
            localeController: widget.localeController,
            mascotHeight: 132,
          ),
          Expanded(
            child: AuthSheet(
              child: SingleChildScrollView(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.forgotTitle,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.forgotSubtitle,
                        style: const TextStyle(
                          color: AppColors.greyText,
                          fontSize: 15,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppField(
                        label: s.email,
                        hint: s.emailHint,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        textInputAction: TextInputAction.done,
                        validator: (v) =>
                            Validators.email(v) == null ? null : s.emailInvalid,
                      ),
                      if (_sent) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.cream,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.fieldBorder),
                          ),
                          child: Text(
                            s.resetSent,
                            style: const TextStyle(height: 1.45),
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      PrimaryButton(
                        label: s.sendReset,
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 14),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          s.backToLogin,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
