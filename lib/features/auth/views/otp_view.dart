import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/config/app_enums.dart';
import '../controllers/auth_controller.dart';

class OtpView extends BaseView<AuthController> {
  const OtpView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeroHeader(context),
                Transform.translate(
                  offset: Offset(0, -24.dp),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.dp),
                    child: controller.isNewUser.value
                        ? _buildProfileCard(isDark)
                        : _buildOtpCard(isDark),
                  ),
                ),
                SizedBox(height: 16.dp),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroHeader(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final isNewUser = controller.isNewUser.value;
    final deepPrimary =
        Color.lerp(colorScheme.primary, colorScheme.shadow, 0.45)!;
    final deepestPrimary =
        Color.lerp(colorScheme.primary, colorScheme.shadow, 0.72)!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20.dp,
        topPadding + 14.dp,
        20.dp,
        48.dp,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, deepPrimary, deepestPrimary],
          stops: const [0.0, 0.65, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _OtpPatternPainter(
                goldColor: colorScheme.secondary,
                accentColor: colorScheme.tertiary,
              ),
            ),
          ),
          Column(
            children: [
              Row(
                children: [
                  Material(
                    color: deepestPrimary.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(8.dp),
                    child: InkWell(
                      onTap: () => Get.back(),
                      borderRadius: BorderRadius.circular(8.dp),
                      child: Container(
                        padding: EdgeInsets.all(10.dp),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8.dp),
                          border: Border.all(
                            color: colorScheme.secondary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: baseIcon(
                          AppAssets.arrowLeftIcon,
                          size: 18.dp,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.dp,
                      vertical: 6.dp,
                    ),
                    decoration: BoxDecoration(
                      color: deepestPrimary.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(6.dp),
                      border: Border.all(
                        color: colorScheme.secondary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        baseIcon(
                              AppAssets.shieldTickIcon,
                              size: 14.dp,
                              color: colorScheme.secondary,
                            ) ??
                            const SizedBox.shrink(),
                        SizedBox(width: 6.dp),
                        Text(
                          isNewUser ? 'step_2_of_2'.tr : 'otp_step_badge'.tr,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11.sp,
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.dp),
              Container(
                padding: EdgeInsets.all(5.dp),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8.dp),
                  border: Border.all(
                    color: colorScheme.secondary.withValues(alpha: 0.65),
                    width: 1.3.dp,
                  ),
                  color: deepPrimary.withValues(alpha: 0.8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.dp),
                  child: baseIcon(AppAssets.appLogo, size: 72.dp) ??
                      const SizedBox.shrink(),
                ),
              ),
              SizedBox(height: 14.dp),
              Text(
                isNewUser ? 'complete_profile'.tr : 'verify_otp'.tr,
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontSize: 23.sp,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onPrimary,
                ),
              ),
              SizedBox(height: 6.dp),
              Text(
                isNewUser
                    ? 'profile_setup_subtitle'.tr
                    : '${'otp_sent_to'.tr} +91 ${controller.phoneController.text.trim()}',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 13.sp,
                  color: colorScheme.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOtpCard(bool isDark) {
    final borderColor = isDark
        ? colorScheme.secondary.withValues(alpha: 0.22)
        : colorScheme.outlineVariant.withValues(alpha: 0.75);

    return Container(
      padding: EdgeInsets.all(20.dp),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8.dp),
        border: Border.all(color: borderColor),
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
                  AppAssets.lockIcon,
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
                      'enter_otp'.tr,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 2.dp),
                    Text(
                      'otp_demo_hint'.tr,
                      style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.dp),
          baseTextField(
            textController: controller.otpController,
            hint: '• • • •',
            keyboardType: TextInputType.number,
            maxLength: 4,
            borderRadius: 8.dp,
            fillColor: theme.scaffoldBackgroundColor,
            focusedBorderColor: colorScheme.secondary,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!controller.isLoading.value) {
                controller.verifyOtp();
              }
            },
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.dp),
              child: baseIcon(
                AppAssets.lockIcon,
                size: 18.dp,
                color: colorScheme.primary,
              ),
            ),
            suffixIcon: Padding(
              padding: EdgeInsets.only(right: 12.dp),
              child: baseIcon(
                AppAssets.tickCircleIcon,
                size: 18.dp,
                color: colorScheme.secondary,
              ),
            ),
          ),
          SizedBox(height: 20.dp),
          baseButton(
            'verify_otp'.tr,
            onTap: controller.verifyOtp,
            isLoading: controller.isLoading.value,
            borderRadius: 8.dp,
            icon: baseIcon(
              AppAssets.arrowRightIcon,
              size: 18.dp,
              color: colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: 14.dp),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => Get.back(),
                child: Text(
                  'change_number'.tr,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: controller.isLoading.value ? null : controller.sendOtp,
                child: Text(
                  'resend_otp'.tr,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(bool isDark) {
    final borderColor = isDark
        ? colorScheme.secondary.withValues(alpha: 0.22)
        : colorScheme.outlineVariant.withValues(alpha: 0.75);

    return Container(
      padding: EdgeInsets.all(20.dp),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8.dp),
        border: Border.all(color: borderColor),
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
          Text(
            'full_name'.tr,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 8.dp),
          baseTextField(
            textController: controller.nameController,
            hint: 'enter_full_name_hint'.tr,
            borderRadius: 8.dp,
            fillColor: theme.scaffoldBackgroundColor,
            focusedBorderColor: colorScheme.secondary,
            prefixIcon: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.dp),
              child: baseIcon(
                AppAssets.userIcon,
                size: 18.dp,
                color: colorScheme.primary,
              ),
            ),
          ),
          SizedBox(height: 18.dp),
          Text(
            'gender'.tr,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 10.dp),
          Row(
            children: [Gender.women, Gender.men].map((g) {
              final selected = controller.selectedGender.value == g;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: g == Gender.women ? 8.dp : 0,
                    left: g == Gender.men ? 8.dp : 0,
                  ),
                  child: InkWell(
                    onTap: () => controller.selectedGender.value = g,
                    borderRadius: BorderRadius.circular(8.dp),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: EdgeInsets.symmetric(vertical: 12.dp),
                      decoration: BoxDecoration(
                        color: selected
                            ? colorScheme.primary.withValues(alpha: 0.12)
                            : theme.scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(8.dp),
                        border: Border.all(
                          color: selected
                              ? colorScheme.primary
                              : colorScheme.outlineVariant,
                          width: selected ? 1.5 : 1.0,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          baseIcon(
                                g == Gender.women
                                    ? AppAssets.crownIcon
                                    : AppAssets.scissorIcon,
                                size: 16.dp,
                                color: selected
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ) ??
                              const SizedBox.shrink(),
                          SizedBox(width: 6.dp),
                          Text(
                            g.name.tr,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 13.sp,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? colorScheme.primary
                                  : colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 22.dp),
          baseButton(
            'proceed'.tr,
            onTap: controller.completeProfile,
            isLoading: controller.isLoading.value,
            borderRadius: 8.dp,
            icon: baseIcon(
              AppAssets.arrowRightIcon,
              size: 18.dp,
              color: colorScheme.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OtpPatternPainter extends CustomPainter {
  const _OtpPatternPainter({
    required this.goldColor,
    required this.accentColor,
  });

  final Color goldColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(77);
    final arcPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width * 0.5, size.height * 0.45);
    canvas.drawCircle(center, 66.dp, arcPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 92.dp),
      -math.pi * 0.75,
      math.pi * 0.55,
      false,
      arcPaint,
    );

    for (var i = 0; i < 14; i++) {
      final pt = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final paint = Paint()
        ..color = (i % 3 == 0 ? accentColor : goldColor)
            .withValues(alpha: 0.08 + rng.nextDouble() * 0.08);
      canvas.drawCircle(pt, (1.5 + rng.nextDouble() * 3).dp, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OtpPatternPainter oldDelegate) =>
      oldDelegate.goldColor != goldColor ||
      oldDelegate.accentColor != accentColor;
}
