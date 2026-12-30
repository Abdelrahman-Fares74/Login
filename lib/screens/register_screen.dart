import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../services/validators.dart';
import '../state/locale_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class RegisterScreen extends StatefulWidget {
  final AuthService auth;
  final LocaleController localeController;
  final VoidCallback onGoLogin;
  const RegisterScreen({
    super.key,
    required this.auth,
    required this.localeController,
    required this.onGoLogin,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _terms = false;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final s = AppStrings.of(context);
    if (_loading || !_form.currentState!.validate()) return;
    if (!_terms) {
      showAppSnack(context, s.termsRequired);
      return;
    }
    setState(() => _loading = true);
    try {
      // Creates the account, sets displayName, sends the verification
      // email immediately and writes users/{uid}. The root gate then
      // routes to Verify Email; Home stays locked until verified.
      await widget.auth.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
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
          // Header block raised (trimmed top spacing, mascot 106 -> 88)
          // so the slogan's black badge keeps a clear red gap above the
          // create-account sheet instead of crowding its top edge.
          AuthHeader(
            localeController: widget.localeController,
            mascotHeight: 88,
            wordmarkSize: 21,
            sloganScale: 0.58,
            topSpacing: 2,
            bottomSpacing: 30,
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
                        s.createAccount,
                        style: const TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        s.registerSubtitle,
                        style: const TextStyle(
                          color: AppColors.greyText,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 22),
                      AppField(
                        label: s.fullName,
                        hint: s.fullNameHint,
                        controller: _name,
                        autofillHints: const [AutofillHints.name],
                        validator: (v) =>
                            Validators.name(v) == null ? null : s.nameTooShort,
                      ),
                      const SizedBox(height: 16),
                      AppField(
                        label: s.email,
                        hint: s.emailHint,
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: (v) =>
                            Validators.email(v) == null ? null : s.emailInvalid,
                      ),
                      const SizedBox(height: 16),
                      AppField(
                        label: s.password,
                        hint: s.passwordHint,
                        controller: _password,
                        obscure: true,
                        autofillHints: const [AutofillHints.newPassword],
                        validator: (v) => Validators.password(v) == null
                            ? null
                            : s.passwordTooShort,
                      ),
                      const SizedBox(height: 16),
                      AppField(
                        label: s.confirmPassword,
                        hint: s.confirmPasswordHint,
                        controller: _confirm,
                        obscure: true,
                        autofillHints: const [AutofillHints.newPassword],
                        textInputAction: TextInputAction.done,
                        validator: (v) =>
                            Validators.confirmPassword(v, _password.text) ==
                                    null
                                ? null
                                : s.passwordsDoNotMatch,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Checkbox(
                            value: _terms,
                            activeColor: AppColors.red,
                            onChanged: (v) =>
                                setState(() => _terms = v ?? false),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: RichText(
                                text: TextSpan(
                                  style: const TextStyle(
                                    color: AppColors.greyText,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                  children: [
                                    TextSpan(text: s.termsPrefix),
                                    TextSpan(
                                      text: s.terms,
                                      style: const TextStyle(
                                        color: AppColors.red,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: s.termsAnd),
                                    TextSpan(
                                      text: s.privacy,
                                      style: const TextStyle(
                                        color: AppColors.red,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      PrimaryButton(
                        label: s.signUp,
                        loading: _loading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            s.haveAccount,
                            style: const TextStyle(color: AppColors.greyText),
                          ),
                          GestureDetector(
                            onTap: widget.onGoLogin,
                            child: Text(
                              s.signIn,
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
