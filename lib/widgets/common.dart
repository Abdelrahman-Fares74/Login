import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../state/locale_controller.dart';
import '../theme/app_theme.dart';

/// The exact client mascot artwork. The cropped asset keeps its red
/// background, which matches AppColors.red, so it sits on red surfaces
/// with no visible edge. Never redrawn.
class Mascot extends StatelessWidget {
  final double height;
  const Mascot({super.key, this.height = 190});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/wiki_mascot_cropped.jpg',
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'Wiki Burger mascot',
    );
  }
}


/// Modest Wiki Burger wordmark, centered under the mascot.
/// Deliberately NOT enlarged (Mohamed's correction).
class BrandWordmark extends StatelessWidget {
  final double fontSize;
  const BrandWordmark({super.key, this.fontSize = 22});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Wiki Burger',
      textDirection: TextDirection.ltr,
      style: TextStyle(
        color: AppColors.white,
        fontSize: fontSize,
        fontWeight: FontWeight.w900,
        letterSpacing: 0.2,
        height: 1.1,
        shadows: const [
          Shadow(color: AppColors.black, offset: Offset(2, 2)),
        ],
      ),
    );
  }
}

/// Slogan as a designed display lockup, not a plain label:
/// a heavy stacked line with a hard black offset shadow, over a
/// rotated black sticker badge with a white outline.
/// AR: «أجمد برجر» / badge «في بنها». EN: "BOLDEST BURGER" / badge
/// "IN BANHA" — Banha inside the black badge in both languages.
class SloganLockup extends StatelessWidget {
  /// 1.0 = splash/onboarding size; smaller in auth headers.
  final double scale;
  const SloganLockup({super.key, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -0.03,
          child: Text(
            s.sloganLine1,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.white,
              fontSize: 36 * scale,
              fontWeight: FontWeight.w900,
              fontFamilyFallback: const ['Noto Kufi Arabic', 'Cairo'],
              height: 1.15,
              shadows: [
                Shadow(
                  color: AppColors.black,
                  offset: Offset(3 * scale, 3 * scale),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 5 * scale),
        Transform.rotate(
          angle: -0.03,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 16 * scale,
              vertical: 2 * scale,
            ),
            decoration: BoxDecoration(
              color: AppColors.black,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.white, width: 2.5 * scale),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.35),
                  offset: Offset(3 * scale, 3 * scale),
                ),
              ],
            ),
            child: Text(
              s.sloganLine2,
              style: TextStyle(
                color: AppColors.white,
                fontSize: 19 * scale,
                fontWeight: FontWeight.w900,
                fontFamilyFallback: const ['Noto Kufi Arabic', 'Cairo'],
                height: 1.25,
                letterSpacing: s.isArabic ? 0 : 2,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// عربي | EN toggle pill, persisted by LocaleController.
class LanguageToggle extends StatelessWidget {
  final LocaleController controller;
  final bool onRed;
  const LanguageToggle({
    super.key,
    required this.controller,
    this.onRed = false,
  });

  @override
  Widget build(BuildContext context) {
    final isAr = controller.isArabic;
    Widget option(String label, String code, bool selected) {
      return GestureDetector(
        onTap: () => controller.setLanguage(code),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? (onRed ? AppColors.white : AppColors.red)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: selected
                  ? (onRed ? AppColors.red : AppColors.white)
                  : (onRed ? AppColors.white : AppColors.black),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: onRed
            ? Colors.black.withValues(alpha: 0.18)
            : AppColors.cream,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: onRed
              ? Colors.white.withValues(alpha: 0.35)
              : AppColors.fieldBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          option('عربي', 'ar', isAr),
          option('EN', 'en', !isAr),
        ],
      ),
    );
  }
}

/// Red auth header: language toggle in the top corner, then centered
/// mascot, modest Wiki Burger wordmark under it, and the slogan lockup.
/// No checker strip; the cream sheet's rounded edge is the transition.
class AuthHeader extends StatelessWidget {
  final LocaleController localeController;
  final double mascotHeight;
  final double wordmarkSize;
  final double sloganScale;

  /// Space above the language-toggle row (below the safe area).
  /// Register trims this to raise the whole header block.
  final double topSpacing;

  /// Clear red gap between the slogan's black badge and the sheet's
  /// rounded top edge. Register gets a larger gap so the badge never
  /// crowds the create-account sheet.
  final double bottomSpacing;
  const AuthHeader({
    super.key,
    required this.localeController,
    this.mascotHeight = 148,
    this.wordmarkSize = 22,
    this.sloganScale = 0.66,
    this.topSpacing = 10,
    this.bottomSpacing = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.red,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, topSpacing, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  LanguageToggle(controller: localeController, onRed: true),
                ],
              ),
            ),
            Mascot(height: mascotHeight),
            const SizedBox(height: 2),
            BrandWordmark(fontSize: wordmarkSize),
            const SizedBox(height: 7),
            SloganLockup(scale: sloganScale),
            SizedBox(height: bottomSpacing),
          ],
        ),
      ),
    );
  }
}

/// Pill primary button with loading state; disabled while loading.
class PrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onPressed;
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                color: AppColors.white,
              ),
            )
          : Text(label),
    );
  }
}

/// Label above a pill field, with optional password show/hide.
class AppField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool obscure;
  final TextInputType keyboardType;
  final List<String>? autofillHints;
  final TextInputAction textInputAction;
  const AppField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.validator,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 8, bottom: 8),
          child: Text(
            widget.label,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          obscureText: _hidden,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHints,
          textInputAction: widget.textInputAction,
          decoration: InputDecoration(
            hintText: widget.hint,
            suffixIcon: widget.obscure
                ? IconButton(
                    icon: Icon(
                      _hidden
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.greyText,
                    ),
                    onPressed: () => setState(() => _hidden = !_hidden),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

/// White rounded sheet that holds the auth form under the red header.
class AuthSheet extends StatelessWidget {
  final Widget child;
  const AuthSheet({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
          child: child,
        ),
      ),
    );
  }
}

void showAppSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
}
