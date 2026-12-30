import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../state/locale_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class LoginScreen extends StatefulWidget {
  final AuthService auth;
  final LocaleController localeController;
  final VoidCallback onGoRegister;
  final VoidCallback onForgot;
  const LoginScreen({
    super.key,
    required this.auth,
    required this.localeController,
    required this.onGoRegister,
    required this.onForgot,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      // On success the root gate routes by verification state:
      // verified -> Home, unverified -> Verify Email. No guest bypass.
      await widget.auth.login(email: _email.text, password: _password.text);
    } on AuthFailure catch (e) {
      if (mounted) {
        showAppSnack(context, AppStrings.of(context).authError(e.code));
      }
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
          AuthHeader(localeController: widget.localeController),
          Expanded(
            child: AuthSheet(
              child: SingleChildScrollView(
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.welcomeBack,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.loginSubtitle,
                        style: const TextStyle(
                          color: AppColors.greyText,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 24),
                      AppField(
                        label: s.email,
                        hint: s.emailHint,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: (v) =>
                            Validators.email(v) == null ? null : s.emailInvalid,
                      ),
                      const SizedBox(height: 18),
                      AppField(
                        label: s.password,
                        hint: s.passwordHint,
                        controller: _password,
                        obscure: true,
                        autofillHints: const [AutofillHints.password],
                        textInputAction: TextInputAction.done,
                        validator: (v) => Validators.password(v) == null
                            ? null
                            : s.passwordTooShort,
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton(
                          onPressed: widget.onForgot,
                          child: Text(
                            s.forgotPassword,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      PrimaryButton(
                        label: s.signIn,
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            s.noAccount,
                            style: const TextStyle(color: AppColors.greyText),
                          ),
                          GestureDetector(
                            onTap: widget.onGoRegister,
                            child: Text(
                              s.createAccount,
                              style: const TextStyle(
                                color: AppColors.red,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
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
