import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/style/color/app_color.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/splash_controller.dart';

class SplashView extends BaseView<SplashController> {
  const SplashView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColor.darkBg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColor.primary, AppColor.primaryDark, AppColor.darkBg],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SplashPatternPainter(
                  primaryAccent: colorScheme.secondary,
                  secondaryAccent: AppColor.accent,
                ),
              ),
            ),
            Positioned(
              top: -60.dp,
              right: -60.dp,
              child: _AmbientGlow(
                size: 240.dp,
                color: AppColor.accent.withValues(alpha: 0.14),
              ),
            ),
            Positioned(
              bottom: -80.dp,
              left: -50.dp,
              child: _AmbientGlow(
                size: 260.dp,
                color: colorScheme.secondary.withValues(alpha: 0.12),
              ),
            ),
            ..._buildFloatingPatternIcons(),
            SafeArea(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: 0.92 + (0.08 * value),
                      child: child,
                    ),
                  );
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.dp,
                    vertical: 32.dp,
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        const Spacer(flex: 2),
                        _buildLogoSection(),
                        SizedBox(height: 24.dp),
                        Text(
                          'app_name'.tr,
                          textAlign: TextAlign.center,
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 28.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: AppColor.darkText,
                          ),
                        ),
                        SizedBox(height: 8.dp),
                        Text(
                          'Luxury Hair & Beauty Studio',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14.sp,
                            letterSpacing: 0.6,
                            color: colorScheme.secondary,
                          ),
                        ),
                        SizedBox(height: 24.dp),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8.dp,
                          runSpacing: 8.dp,
                          children: [
                            _buildFeaturePill(AppAssets.scissorIcon, 'Styling'),
                            _buildFeaturePill(AppAssets.crownIcon, 'Bridal'),
                            _buildFeaturePill(AppAssets.brushIcon, 'Care'),
                          ],
                        ),
                        const Spacer(flex: 3),
                        SizedBox(
                          width: 140.dp,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(100.dp),
                            child: LinearProgressIndicator(
                              minHeight: 3.5.dp,
                              backgroundColor: colorScheme.secondary.withValues(
                                alpha: 0.2,
                              ),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                colorScheme.secondary,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 16.dp),
                        Text(
                          'Preparing your experience...',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            color: AppColor.darkSubText,
                            letterSpacing: 0.4,
                          ),
                        ),
                        SizedBox(height: 6.dp),
                        Obx(
                          () => Text(
                            'v${controller.appVersion.value}',
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11.sp,
                              color: colorScheme.secondary.withValues(
                                alpha: 0.75,
                              ),
                              letterSpacing: 0.5,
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
      ),
    );
  }

  List<Widget> _buildFloatingPatternIcons() {
    final items =
        <
          ({
            IconData icon,
            double? top,
            double? bottom,
            double? left,
            double? right,
            double size,
            double angle,
            double opacity,
          })
        >[
          (
            icon: AppAssets.crownIcon,
            top: 72.dp,
            bottom: null,
            left: 28.dp,
            right: null,
            size: 26.dp,
            angle: -0.25,
            opacity: 0.12,
          ),
          (
            icon: AppAssets.sparkleIcon,
            top: 120.dp,
            bottom: null,
            left: null,
            right: 36.dp,
            size: 22.dp,
            angle: 0.2,
            opacity: 0.16,
          ),
          (
            icon: AppAssets.scissorIcon,
            top: null,
            bottom: 140.dp,
            left: 24.dp,
            right: null,
            size: 28.dp,
            angle: 0.35,
            opacity: 0.10,
          ),
          (
            icon: AppAssets.brushIcon,
            top: null,
            bottom: 110.dp,
            left: null,
            right: 30.dp,
            size: 24.dp,
            angle: -0.3,
            opacity: 0.12,
          ),
        ];

    return items.map((item) {
      return Positioned(
        top: item.top,
        bottom: item.bottom,
        left: item.left,
        right: item.right,
        child: Transform.rotate(
          angle: item.angle,
          child: baseIcon(
            item.icon,
            size: item.size,
            color: colorScheme.secondary.withValues(alpha: item.opacity),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildLogoSection() {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 188.dp,
          height: 188.dp,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: colorScheme.secondary.withValues(alpha: 0.22),
                blurRadius: 42.dp,
                spreadRadius: 4.dp,
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.all(8.dp),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30.dp),
            border: Border.all(
              color: colorScheme.secondary.withValues(alpha: 0.55),
              width: 1.5,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colorScheme.secondary.withValues(alpha: 0.16),
                AppColor.primaryDark.withValues(alpha: 0.65),
              ],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20.dp),
            child:
                baseIcon(AppAssets.appLogo, size: 160.dp) ??
                const SizedBox.shrink(),
          ),
        ),
        Positioned(
          top: -10.dp,
          right: -10.dp,
          child: _buildAccentBadge(AppAssets.sparkleIcon),
        ),
        Positioned(
          bottom: -8.dp,
          left: -8.dp,
          child: _buildAccentBadge(AppAssets.scissorIcon),
        ),
      ],
    );
  }

  Widget _buildAccentBadge(IconData icon) {
    return Container(
      padding: EdgeInsets.all(8.dp),
      decoration: BoxDecoration(
        color: AppColor.primaryDark,
        shape: BoxShape.circle,
        border: Border.all(
          color: colorScheme.secondary.withValues(alpha: 0.7),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.35),
            blurRadius: 10.dp,
          ),
        ],
      ),
      child: baseIcon(icon, size: 16.dp, color: colorScheme.secondary),
    );
  }

  Widget _buildFeaturePill(IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.dp, vertical: 6.dp),
      decoration: BoxDecoration(
        color: AppColor.darkSurface.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(100.dp),
        border: Border.all(
          color: colorScheme.secondary.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          baseIcon(icon, size: 16.dp, color: colorScheme.secondary) ??
              const SizedBox.shrink(),
          SizedBox(width: 6.dp),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: AppColor.darkText,
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashPatternPainter extends CustomPainter {
  const _SplashPatternPainter({
    required this.primaryAccent,
    required this.secondaryAccent,
  });

  final Color primaryAccent;
  final Color secondaryAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);

    // Subtle scattered bokeh dots and rings
    for (var i = 0; i < 24; i++) {
      final center = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final radius = (2 + rng.nextDouble() * 5).dp;
      final isPink = i % 3 == 0;
      final baseColor = isPink ? secondaryAccent : primaryAccent;
      final alpha = 0.04 + rng.nextDouble() * 0.08;

      final paint = Paint()
        ..color = baseColor.withValues(alpha: alpha)
        ..style = i.isEven ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 1.0;

      canvas.drawCircle(center, radius, paint);
    }

    // Scattered 4-point sparkles
    for (var i = 0; i < 12; i++) {
      final center = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final starSize = (5 + rng.nextDouble() * 7).dp;
      final paint = Paint()
        ..color = primaryAccent.withValues(alpha: 0.07 + rng.nextDouble() * 0.1)
        ..style = PaintingStyle.fill;

      _drawFourPointStar(canvas, center, starSize, paint);
    }

    // Soft decorative curved arcs
    final arcPaint = Paint()
      ..color = primaryAccent.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.5, size.height * 0.42),
        radius: 145.dp,
      ),
      -math.pi * 0.8,
      math.pi * 0.65,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(size.width * 0.5, size.height * 0.42),
        radius: 175.dp,
      ),
      math.pi * 0.15,
      math.pi * 0.55,
      false,
      arcPaint,
    );
  }

  void _drawFourPointStar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final inner = radius * 0.28;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + inner,
        center.dy - inner,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + inner,
        center.dy + inner,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - inner,
        center.dy + inner,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - inner,
        center.dy - inner,
        center.dx,
        center.dy - radius,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AmbientGlow extends StatelessWidget {
  const _AmbientGlow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0.0)]),
      ),
    );
  }
}
