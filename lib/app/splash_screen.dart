import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_durations.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_typography.dart';
import '../core/localization/app_localizations.dart';
import '../core/widgets/brand_mark.dart';
import 'app_router.dart';


/// Brand splash screen.
///
/// Deep green backdrop, the wordmark and a single gold detail. The transition is
/// driven purely by navigation readiness: `main` completes all startup work
/// before the first frame, so the splash hands over as soon as that frame has
/// been drawn. There is no timer and no artificial delay.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppDurations.splash,
    )..forward();
    // Navigate as soon as the first frame is on screen and navigation is live.
    WidgetsBinding.instance.addPostFrameCallback((_) => _handOver());
  }

  void _handOver() {
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.shell);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkGreen,
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _controller,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const BrandMark(size: 96, strokeWidth: 2),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  context.l10n.appTitle.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.white,
                    letterSpacing: 6,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: 72,
                  height: 2,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        AppColors.gold,
                        AppColors.accentGold,
                      ],
                    ),
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}