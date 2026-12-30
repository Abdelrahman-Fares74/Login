import 'package:flutter/material.dart';

/// All user-facing text, Arabic (default, RTL) and English (LTR).
class AppStrings {
  final bool isArabic;
  const AppStrings(this.isArabic);

  static AppStrings of(BuildContext context) =>
      AppStrings(Localizations.localeOf(context).languageCode == 'ar');

  String _t(String ar, String en) => isArabic ? ar : en;

  String get slogan => _t('أجمد برجر في بنها', 'Boldest burger in Banha');
  // Stacked display lockup: big line + badge line. Banha sits inside
  // the black badge in both languages, mirroring «في بنها».
  String get sloganLine1 => _t('أجمد برجر', 'BOLDEST BURGER');
  String get sloganLine2 => _t('في بنها', 'IN BANHA');
  String get skip => _t('تخطي', 'Skip');
  String get next => _t('التالي', 'Next');
  String get getStarted => _t('ابدأ دلوقتي', 'Get Started');

  List<(String, String)> get onboarding => [
        (
          _t('أجمد برجر في بنها', 'Boldest burger in Banha'),
          _t('قطمة واحدة… وهتفهم ليه الكل بيتكلم عنه',
              "One bite and you'll get the hype"),
        ),
        (
          _t('برجر على مزاجك', 'Built your way'),
          _t('اختار، زوّد، وخلّي كل قطمة على ذوقك',
              'Pick it, stack it, make every bite yours'),
        ),
        (
          _t('جعان؟ إحنا جاهزين', 'Hungry? We got you'),
          _t('طعم تقيل وصوص يجنّن… تجربة تستاهل تتكرر',
              'Big flavor, killer sauce… a bite worth repeating'),
        ),
      ];

  String get welcomeBack => _t('أهلاً بيك تاني', 'Welcome back');
  String get loginSubtitle =>
      _t('سجل دخولك وكمل طلبك', 'Sign in and continue your order');
  String get createAccount => _t('إنشاء حساب', 'Create account');
  String get registerSubtitle => _t('حسابك في دقيقة، والبرجر علينا',
      'Your account in a minute, the burger is on us');
  String get fullName => _t('الاسم بالكامل', 'Full name');
  String get fullNameHint => _t('اكتب اسمك', 'Enter your name');
  String get email => _t('البريد الإلكتروني', 'Email address');
  String get emailHint => _t('example@mail.com', 'example@mail.com');
  String get password => _t('كلمة المرور', 'Password');
  String get passwordHint => _t('اكتب كلمة المرور', 'Enter your password');
  String get confirmPassword => _t('تأكيد كلمة المرور', 'Confirm password');
  String get confirmPasswordHint =>
      _t('اكتب كلمة المرور تاني', 'Enter your password again');
  String get forgotPassword => _t('نسيت كلمة المرور؟', 'Forgot password?');
  String get signIn => _t('تسجيل الدخول', 'Sign in');
  String get signUp => _t('إنشاء حساب', 'Sign up');
  String get noAccount => _t('معندكش حساب؟ ', "Don't have an account? ");
  String get haveAccount => _t('عندك حساب؟ ', 'Already have an account? ');
  String get termsPrefix => _t('أوافق على ', 'I agree to the ');
  String get terms => _t('الشروط والأحكام', 'Terms & Conditions');
  String get termsAnd => _t(' و', ' and ');
  String get privacy => _t('سياسة الخصوصية', 'Privacy Policy');

  String get forgotTitle => _t('نسيت كلمة المرور؟', 'Forgot password?');
  String get forgotSubtitle => _t(
      'اكتب إيميلك وهنبعتلك لينك تغير بيه كلمة المرور',
      'Enter your email and we will send you a reset link');
  String get sendReset => _t('ابعت لينك التغيير', 'Send reset link');
  String get resetSent => _t(
      'بعتنا لينك تغيير كلمة المرور على إيميلك، بص في الإنبوكس والسبام',
      'We sent a password reset link to your email. Check your inbox and spam.');
  String get backToLogin => _t('رجوع لتسجيل الدخول', 'Back to sign in');

  String get verifyTitle => _t('أكد إيميلك', 'Verify your email');
  String verifySubtitle(String email) => _t(
      'بعتنا لينك تأكيد على $email\nافتح اللينك وبعدين ارجع هنا، بص كمان في السبام',
      'We sent a verification link to $email\nOpen the link, then come back here. Check spam too.');
  String get iVerified => _t('أنا أكدت الإيميل', 'I verified my email');
  String get resend => _t('إعادة إرسال', 'Resend email');
  String resendIn(int seconds) =>
      _t('إعادة الإرسال بعد $seconds ثانية', 'Resend in ${seconds}s');
  String get resendDone => _t('بعتنا لينك تأكيد جديد على إيميلك',
      'We sent a new verification link to your email');
  String get notVerifiedYet => _t(
      'لسه الإيميل مش متأكد، افتح اللينك اللي بعناه الأول',
      'Your email is not verified yet. Open the link we sent first.');
  String get signOut => _t('تسجيل الخروج', 'Sign out');

  String greeting(String name) => _t('أهلاً يا $name', 'Hey, $name');

  String get firebaseNotConfigured => _t(
      'Firebase لسه مش مربوط بالمشروع. شغل flutterfire configure الأول',
      'Firebase is not configured yet. Run flutterfire configure first.');

  // Validation
  String get nameTooShort =>
      _t('اكتب اسمك (حرفين على الأقل)', 'Enter your name (at least 2 characters)');
  String get emailInvalid =>
      _t('اكتب إيميل صحيح', 'Enter a valid email address');
  String get passwordTooShort => _t(
      'كلمة المرور لازم تكون 6 حروف على الأقل',
      'Password must be at least 6 characters');
  String get passwordsDoNotMatch =>
      _t('كلمتا المرور مش زي بعض', 'Passwords do not match');
  String get termsRequired => _t(
      'لازم توافق على الشروط والأحكام الأول',
      'You must agree to the Terms & Conditions first');

  /// Friendly message for a Firebase Auth error code. Never raw exceptions.
  String authError(String code) {
    switch (code) {
      case 'wrong-password':
      case 'invalid-credential':
        return _t('كلمة المرور غلط، جرب تاني',
            'Wrong password. Please try again.');
      case 'user-not-found':
        return _t('مفيش حساب بالإيميل ده، إنشاء حساب الأول',
            'No account with this email. Create an account first.');
      case 'email-already-in-use':
        return _t('الإيميل ده مسجل قبل كده، سجل دخولك',
            'This email is already registered. Sign in instead.');
      case 'weak-password':
        return passwordTooShort;
      case 'invalid-email':
        return emailInvalid;
      case 'too-many-requests':
        return _t('محاولات كتير، استنى شوية وجرب تاني',
            'Too many attempts. Wait a bit and try again.');
      case 'network-request-failed':
        return _t('مفيش نت، اتأكد من الاتصال وجرب تاني',
            'No internet connection. Check your connection and try again.');
      case 'user-disabled':
        return _t('الحساب ده موقوف، كلمنا عشان نساعدك',
            'This account is disabled. Contact us for help.');
      case 'firebase-not-configured':
        return firebaseNotConfigured;
      default:
        return _t('حصلت مشكلة، جرب تاني', 'Something went wrong. Try again.');
    }
  }
}
