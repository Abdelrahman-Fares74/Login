import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/common.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.red,
      body: SafeArea(
        child: Column(
          children: [
            Spacer(),
            Mascot(height: 285),
            SizedBox(height: 14),
            BrandWordmark(fontSize: 30),
            SizedBox(height: 14),
            SloganLockup(scale: 1.05),
            Spacer(),
            SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}
