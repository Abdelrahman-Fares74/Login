import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../services/auth_service.dart';
import '../state/locale_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

/// Verified-only home: clean welcome, no coming-soon, no fake menu.
class HomeScreen extends StatelessWidget {
  final AuthService auth;
  final LocaleController localeController;
  final User user;
  const HomeScreen({
    super.key,
    required this.auth,
    required this.localeController,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final name = (user.displayName == null || user.displayName!.trim().isEmpty)
        ? 'Wiki Burger'
        : user.displayName!.trim();
    return Scaffold(
      backgroundColor: AppColors.red,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.red,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        LanguageToggle(
                          controller: localeController,
                          onRed: true,
                        ),
                      ],
                    ),
                  ),
                  const Mascot(height: 215),
                  const SizedBox(height: 2),
                  const BrandWordmark(fontSize: 22),
                  const SizedBox(height: 9),
                  const SloganLockup(scale: 0.8),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        s.greeting(name),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.email ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.greyText),
                      ),
                      const Spacer(),
                      OutlinedButton.icon(
                        onPressed: () => auth.signOut(),
                        icon: const Icon(Icons.logout),
                        label: Text(s.signOut),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          foregroundColor: AppColors.black,
                          side: const BorderSide(
                              color: AppColors.black, width: 1.4),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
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
