/// Where the app should land. Pure logic, unit-tested.
/// Registration is mandatory: there is no guest route to Home.
enum AuthGate { onboarding, login, verifyEmail, home }

AuthGate decideGate({
  required bool seenOnboarding,
  required bool signedIn,
  required bool emailVerified,
}) {
  if (!signedIn) {
    return seenOnboarding ? AuthGate.login : AuthGate.onboarding;
  }
  if (!emailVerified) return AuthGate.verifyEmail;
  return AuthGate.home;
}
