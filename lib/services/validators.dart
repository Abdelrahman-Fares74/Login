/// Pure validation logic (no Flutter/Firebase imports) so it is unit-testable.
/// Each validator returns an error KEY, or null when valid.
/// The UI maps keys to localized text via AppStrings.
class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');

  static String? name(String? value) =>
      (value == null || value.trim().length < 2) ? 'name-too-short' : null;

  static String? email(String? value) =>
      (value == null || !_email.hasMatch(value.trim()))
          ? 'email-invalid'
          : null;

  static String? password(String? value) =>
      (value == null || value.length < 6) ? 'password-too-short' : null;

  static String? confirmPassword(String? value, String password) =>
      value != password ? 'passwords-do-not-match' : null;
}
