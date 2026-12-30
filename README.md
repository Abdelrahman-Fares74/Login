# Wiki Burger

Burger restaurant app for **Wiki Burger** (Banha, Egypt — Facebook @WikiBurger.eg,
slogan «أجمد برجر في بنها»).

This phase is ONLY: splash, onboarding (3 slides), login, register,
forgot password, email verification, and a verified-only home welcome.
No menu, cart, ordering, or payments yet.

- Arabic (RTL) by default, English (LTR) with a عربي | EN toggle on every
  auth screen. The choice is persisted.
- Email/password only. No social login buttons.
- Registration is mandatory: there is no guest route to Home.
- Identity: red `#F02908` (sampled from the mascot artwork), black, white,
  warm cream; the exact client mascot; slogan as a heavy stacked
  display lockup with a black sticker badge. No checker strip.

## Run it on Windows

```bat
cd wiki-burger
flutter create . --project-name wiki_burger --org com.wikiburger
flutter pub get
```

`flutter create .` only generates the missing platform folders
(android/ios/etc.); it does not overwrite `lib/`, `pubspec.yaml` assets,
or `test/`. After it runs, set the Android app label to **Wiki Burger**
in `android/app/src/main/AndroidManifest.xml` (`android:label="Wiki Burger"`),
and use `assets/images/wiki_mascot.jpg` as the launcher icon source.

## Connect Firebase (Mohamed's manual steps)

1. Create/select the Firebase project in the Firebase Console.
2. Authentication -> Sign-in method -> enable **Email/Password**.
3. Create a Cloud Firestore database, then deploy `firestore.rules`
   from this folder (a user can access only `users/{their own uid}`).
4. In this folder run:

```bat
dart pub global activate flutterfire_cli
flutterfire configure
```

   This replaces the placeholder `lib/firebase_options.dart` and writes
   `android/app/google-services.json`. Never paste Firebase tokens or
   service-account keys in chat or commit them to a repo.
5. `flutter run`

Until step 4 is done, the app still opens (splash/onboarding/login UI),
but every auth action fails honestly with "Firebase is not configured yet"
instead of faking success.

## What is verified / PARTIAL

- Verified here: full Dart source written and reviewed, HTML preview
  screenshots of every screen in Arabic and English at phone width
  (`screenshots/`), mascot asset copied at original quality.
- PARTIAL until Mohamed runs it: `flutter analyze`, `flutter test`
  (validation + auth-gate tests are in `test/auth_test.dart`),
  live Firebase registration, verification email arriving in a real inbox,
  resend cooldown on device, APK install on his phone.
  No Flutter SDK was available on the build machine, so none of those
  are claimed as passed.

## File map

```
lib/
  main.dart                     splash + mandatory-auth gate + routing
  firebase_options.dart         PLACEHOLDER, replaced by flutterfire configure
  theme/app_theme.dart          Wiki Burger colors, pill fields/buttons
  l10n/app_strings.dart         every Arabic + English string, error mapping
  state/locale_controller.dart  عربي/EN toggle, persisted
  services/auth_service.dart    Firebase Auth + Firestore users/{uid}
  services/auth_gate.dart       pure gate logic (onboarding/login/verify/home)
  services/validators.dart      pure validation (name/email/password)
  screens/                      splash, onboarding, login, register,
                                forgot password, verify email, home
  widgets/common.dart           mascot, slogan lockup, header, fields, buttons
assets/images/
  wiki_mascot.jpg               original client artwork, full quality
  wiki_mascot_cropped.jpg       same artwork, red margin trimmed
firestore.rules                 own-profile-only access, deny the rest
preview/                        HTML mirror of the screens (for screenshots)
screenshots/                    phone-width PNGs, Arabic + English
test/auth_test.dart             validation + auth-gate unit tests
```

## Auth rules implemented

- Register: creates account, sets displayName, sends verification email
  immediately, writes `users/{uid}` = {name, email, createdAt,
  emailVerified: false}. Password is never stored.
- Login with unverified email -> Verify Email screen, never Home.
- Verify Email: resend with 60s cooldown, "I verified" reload check,
  auto-check every 4s and on app resume, sign out.
- Verified user -> Home on app start. Signed out -> onboarding on first
  launch, otherwise Login.
- Friendly Arabic/English errors for wrong password, user not found,
  email in use, weak password, invalid email, too many requests, offline.
