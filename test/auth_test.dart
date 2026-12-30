import 'package:flutter_test/flutter_test.dart';
import 'package:wiki_burger/services/auth_gate.dart';
import 'package:wiki_burger/services/validators.dart';

void main() {
  group('Validators', () {
    test('name needs at least 2 characters', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('A'), isNotNull);
      expect(Validators.name('Ahmed'), isNull);
    });

    test('email format', () {
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
      expect(Validators.email('ahmed@mail.com'), isNull);
    });


    test('password and confirmation', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
      expect(Validators.confirmPassword('123457', '123456'), isNotNull);
    });
  });

  group('Auth gate - registration is mandatory, no guest bypass', () {
    test('signed out, first launch -> onboarding', () {
      expect(
        decideGate(seenOnboarding: false, signedIn: false, emailVerified: false),
        AuthGate.onboarding,
      );
    });

    test('signed out, seen onboarding -> login', () {
      expect(
        decideGate(seenOnboarding: true, signedIn: false, emailVerified: false),
        AuthGate.login,
      );
    });

    test('signed in but unverified -> verify email, never home', () {
      expect(
        decideGate(seenOnboarding: true, signedIn: true, emailVerified: false),
        AuthGate.verifyEmail,
      );
      expect(
        decideGate(seenOnboarding: false, signedIn: true, emailVerified: false),
        AuthGate.verifyEmail,
      );
    });

    test('signed in and verified -> home', () {
      expect(
        decideGate(seenOnboarding: true, signedIn: true, emailVerified: true),
        AuthGate.home,
      );
    });
  });
}
