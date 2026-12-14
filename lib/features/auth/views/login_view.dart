import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/auth_controller.dart';

class LoginView extends BaseView<AuthController> {
  const LoginView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroHeader(context),
            Transform.translate(
              offset: Offset(0, -24.dp),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.dp),
                child: _buildLoginCard(isDark),
              ),
            ),
            _buildTrustFooter(),
            SizedBox(height: 24.dp),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final deepPrimary = Color.lerp(colorScheme.primary, colorScheme.shadow, 0.45)!;
    final deepestPrimary = Color.lerp(colorScheme.primary, colorScheme.shadow, 0.72)!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(24.dp, topPadding + 28.dp, 24.dp, 52.dp),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, deepPrimary, deepestPrimary],
          stops: const [0.0, 0.65, 1.0],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _LoginPatternPainter(
                goldColor: colorScheme.secondary,
                accentColor: colorScheme.tertiary,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(6.dp),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.dp),
                  border: Border.all(
                    color: colorScheme.secondary.withValues(alpha: 0.65),
                    width: 1.4.dp,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.secondary.withValues(alpha: 0.18),
                      deepPrimary.withValues(alpha: 0.75),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.secondary.withValues(alpha: 0.18),
                      blurRadius: 24.dp,
                      spreadRadius: 2.dp,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.dp),
                  child:
                      baseIcon(AppAssets.appLogo, size: 96.dp) ??
                      const SizedBox.shrink(),
                ),
              ),
              SizedBox(height: 16.dp),
              Text(
                'app_name'.tr == 'app_name' ? 'Hair Beauty' : 'app_name'.tr,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: colorScheme.onPrimary,
                ),
              ),
              SizedBox(height: 6.dp),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  baseIcon(
                        AppAssets.sparkleIcon,
                        size: 14.dp,
                        color: colorScheme.secondary,
                      ) ??
                      const SizedBox.shrink(),
                  SizedBox(width: 6.dp),
                  Text(
                    'Signature Salon & Care',
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: colorScheme.secondary,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 6.dp),
                  baseIcon(
                        AppAssets.sparkleIcon,
                        size: 14.dp,
                        color: colorScheme.secondary,
                      ) ??
                      const SizedBox.shrink(),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard(bool isDark) {
    final borderColor = isDark
        ? colorScheme.secondary.withValues(alpha: 0.22)
        : colorScheme.outlineVariant.withValues(alpha: 0.75);

    return Container(
      padding: EdgeInsets.all(20.dp),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8.dp),
        border: Border.all(color: borderColor, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 18.dp,
            offset: Offset(0, 8.dp),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.dp),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6.dp),
                ),
                child: baseIcon(
                  AppAssets.crownIcon,
                  size: 18.dp,
                  color: colorScheme.primary,
                ),
              ),
              SizedBox(width: 12.dp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back',
                      style: textTheme.titleLarge?.copyWith(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.dp),
                    Text(
                      'Sign in with your mobile number',
                      style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 22.dp),
          Text(
            'enter_phone'.tr == 'enter_phone'
                ? 'Mobile Number'
                : 'enter_phone'.tr,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: 8.dp),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.dp),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.05),
                  blurRadius: 10.dp,
                  offset: Offset(0, 3.dp),
                ),
              ],
            ),
            child: baseTextField(
              textController: controller.phoneController,
              hint: '98765 43210',
              keyboardType: TextInputType.phone,
              maxLength: 10,
              textInputAction: TextInputAction.done,
              borderRadius: 8.dp,
              fillColor: theme.scaffoldBackgroundColor,
              focusedBorderColor: colorScheme.secondary,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) {
                if (!controller.isLoading.value) {
                  controller.sendOtp();
                }
              },
              prefixIcon: _buildPhonePrefix(),
              suffixIcon: Padding(
                padding: EdgeInsets.only(right: 10.dp),
                child: baseIcon(
                  AppAssets.callIcon,
                  size: 18.dp,
                  color: colorScheme.primary.withValues(alpha: 0.7),
                ),
              ),
            ),
          ),
          SizedBox(height: 20.dp),
          Obx(
            () => baseButton(
              'send_otp'.tr == 'send_otp' ? 'Continue with OTP' : 'send_otp'.tr,
              onTap: controller.sendOtp,
              isLoading: controller.isLoading.value,
              borderRadius: 8.dp,
              icon: baseIcon(
                AppAssets.arrowRightIcon,
                size: 18.dp,
                color: colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhonePrefix() {
    return Padding(
      padding: EdgeInsets.only(left: 10.dp, right: 8.dp),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.dp, vertical: 6.dp),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6.dp),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                baseIcon(
                      AppAssets.mobileIcon,
                      size: 14.dp,
                      color: colorScheme.primary,
                    ) ??
                    const SizedBox.shrink(),
                SizedBox(width: 4.dp),
                Text(
                  '+91',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.dp),
          Container(
            width: 1.0,
            height: 22.dp,
            color: colorScheme.outlineVariant,
          ),
        ],
      ),
    );
  }

  Widget _buildTrustFooter() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.dp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          baseIcon(
                AppAssets.shieldTickIcon,
                size: 16.dp,
                color: colorScheme.primary,
              ) ??
              const SizedBox.shrink(),
          SizedBox(width: 6.dp),
          Flexible(
            child: Text(
              'Instant OTP verification • Safe & secure login',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoginPatternPainter extends CustomPainter {
  const _LoginPatternPainter({
    required this.goldColor,
    required this.accentColor,
  });

  final Color goldColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(108);

    // Subtle Art-Deco diagonal lattice lines
    final gridPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final step = 36.dp;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + size.height, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(x + size.height, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }

    // Concentric golden arcs framing the logo area
    final center = Offset(size.width * 0.5, size.height * 0.42);
    final arcPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;

    canvas.drawCircle(center, 74.dp, arcPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 98.dp),
      -math.pi * 0.85,
      math.pi * 0.7,
      false,
      arcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 98.dp),
      math.pi * 0.15,
      math.pi * 0.7,
      false,
      arcPaint,
    );

    // Scattered bokeh dots & 4-point sparkles
    for (var i = 0; i < 18; i++) {
      final pt = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final color = i % 3 == 0 ? accentColor : goldColor;
      final dotPaint = Paint()
        ..color = color.withValues(alpha: 0.07 + rng.nextDouble() * 0.09)
        ..style = PaintingStyle.fill;

      if (i % 4 == 0) {
        _drawSparkle(canvas, pt, (4 + rng.nextDouble() * 5).dp, dotPaint);
      } else {
        canvas.drawCircle(pt, (1.5 + rng.nextDouble() * 3.5).dp, dotPaint);
      }
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Paint paint) {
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
  bool shouldRepaint(covariant _LoginPatternPainter oldDelegate) =>
      oldDelegate.goldColor != goldColor ||
      oldDelegate.accentColor != accentColor;
}
