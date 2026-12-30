import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/verify_email_screen.dart';
import 'services/auth_gate.dart';
import 'services/auth_service.dart';
import 'state/locale_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Placeholder firebase_options.dart throws until Mohamed runs
  // `flutterfire configure`. We catch that and keep the UI usable,
  // while auth actions fail honestly instead of faking success.
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (_) {
    firebaseReady = false;
  }

  final localeController = LocaleController();
  await localeController.load();

  runApp(
    WikiBurgerApp(
      auth: AuthService(firebaseReady: firebaseReady),
      localeController: localeController,
    ),
  );
}

class WikiBurgerApp extends StatelessWidget {
  final AuthService auth;
  final LocaleController localeController;
  const WikiBurgerApp({
    super.key,
    required this.auth,
    required this.localeController,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: localeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Wiki Burger',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          locale: localeController.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: RootGate(auth: auth, localeController: localeController),
        );
      },
    );
  }
}

/// Splash -> gate. Registration is mandatory: no guest route to Home.
class RootGate extends StatefulWidget {
  final AuthService auth;
  final LocaleController localeController;
  const RootGate({
    super.key,
    required this.auth,
    required this.localeController,
  });

  @override
  State<RootGate> createState() => _RootGateState();
}

class _RootGateState extends State<RootGate> {
  static const _seenKey = 'wiki_burger_seen_onboarding';
  bool _splashDone = false;
  bool? _seenOnboarding;
  int _refresh = 0; // bumped after verification so the gate re-evaluates

  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _splashDone = true);
    });
    SharedPreferences.getInstance().then((prefs) {
      if (mounted) {
        setState(() => _seenOnboarding = prefs.getBool(_seenKey) ?? false);
      }
    });
  }

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenKey, true);
    if (mounted) setState(() => _seenOnboarding = true);
  }

  void _pushRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(
          auth: widget.auth,
          localeController: widget.localeController,
          onGoLogin: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _pushForgot() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ForgotPasswordScreen(
          auth: widget.auth,
          localeController: widget.localeController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone || _seenOnboarding == null) {
      return const SplashScreen();
    }
    return StreamBuilder<User?>(
      key: ValueKey(_refresh),
      stream: widget.auth.authStateChanges(),
      initialData: widget.auth.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final gate = decideGate(
          seenOnboarding: _seenOnboarding!,
          signedIn: user != null,
          emailVerified: user?.emailVerified ?? false,
        );
        switch (gate) {
          case AuthGate.onboarding:
            return OnboardingScreen(
              localeController: widget.localeController,
              onFinish: _finishOnboarding,
            );
          case AuthGate.login:
            return LoginScreen(
              auth: widget.auth,
              localeController: widget.localeController,
              onGoRegister: _pushRegister,
              onForgot: _pushForgot,
            );
          case AuthGate.verifyEmail:
            return VerifyEmailScreen(
              auth: widget.auth,
              localeController: widget.localeController,
              email: user?.email ?? '',
              onVerified: () => setState(() => _refresh++),
            );
          case AuthGate.home:
            return HomeScreen(
              auth: widget.auth,
              localeController: widget.localeController,
              user: user!,
            );
        }
      },
    );
  }
}
