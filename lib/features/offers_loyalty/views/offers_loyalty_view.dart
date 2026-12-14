import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/offers_loyalty_controller.dart';

class OffersLoyaltyView extends BaseView<OffersLoyaltyController> {
  const OffersLoyaltyView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  Color get _deepPrimary =>
      Color.lerp(colorScheme.primary, colorScheme.shadow, 0.45)!;

  @override
  Widget buildBody(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(() {
        if (controller.isLoading.value && controller.offers.isEmpty) {
          return const AppLoadingState();
        }
        if (controller.errorMessage.value != null && controller.offers.isEmpty) {
          return AppErrorState(
            message: controller.errorMessage.value!,
            onRetry: controller.fetchOffersAndLoyalty,
          );
        }

        final borderColor = isDark
            ? colorScheme.secondary.withValues(alpha: 0.2)
            : colorScheme.outlineVariant.withValues(alpha: 0.7);

        return RefreshIndicator(
          color: colorScheme.secondary,
          onRefresh: controller.fetchOffersAndLoyalty,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  16.dp,
                  topPadding + 14.dp,
                  16.dp,
                  22.dp,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [colorScheme.primary, _deepPrimary],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        baseIcon(
                              AppAssets.giftIcon,
                              size: 20.dp,
                              color: colorScheme.secondary,
                            ) ??
                            const SizedBox.shrink(),
                        SizedBox(width: 8.dp),
                        Text(
                          'offers_loyalty'.tr,
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 21.sp,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.dp),
                    Container(
                      padding: EdgeInsets.all(16.dp),
                      decoration: BoxDecoration(
                        color: _deepPrimary.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(8.dp),
                        border: Border.all(
                          color: colorScheme.secondary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12.dp),
                            decoration: BoxDecoration(
                              color: colorScheme.secondary.withValues(
                                alpha: 0.18,
                              ),
                              borderRadius: BorderRadius.circular(8.dp),
                            ),
                            child: baseIcon(
                              AppAssets.crownIcon,
                              size: 24.dp,
                              color: colorScheme.secondary,
                            ),
                          ),
                          SizedBox(width: 14.dp),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'loyalty_points'.tr,
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 12.sp,
                                    color: colorScheme.onPrimary.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 2.dp),
                                Text(
                                  '${controller.loyaltyPoints.value} pts',
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontSize: 24.sp,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          baseIcon(
                                AppAssets.awardIcon,
                                size: 26.dp,
                                color: colorScheme.secondary.withValues(
                                  alpha: 0.7,
                                ),
                              ) ??
                              const SizedBox.shrink(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16.dp),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (controller.offers.isEmpty)
                      EmptyStateWidget(title: 'no_offers'.tr)
                    else
                      ...controller.offers.map(
                        (o) => Padding(
                          padding: EdgeInsets.only(bottom: 12.dp),
                          child: Container(
                            padding: EdgeInsets.all(14.dp),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: BorderRadius.circular(8.dp),
                              border: Border.all(color: borderColor),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.shadow.withValues(
                                    alpha: isDark ? 0.25 : 0.05,
                                  ),
                                  blurRadius: 12.dp,
                                  offset: Offset(0, 4.dp),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 52.dp,
                                  height: 52.dp,
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(8.dp),
                                  ),
                                  alignment: Alignment.center,
                                  child: baseIcon(
                                    AppAssets.discountIcon,
                                    size: 24.dp,
                                    color: colorScheme.primary,
                                  ),
                                ),
                                SizedBox(width: 12.dp),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        o.title,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontSize: 14.5.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (o.description.isNotEmpty) ...[
                                        SizedBox(height: 3.dp),
                                        Text(
                                          o.description,
                                          style: textTheme.bodySmall?.copyWith(
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(width: 10.dp),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.dp,
                                    vertical: 6.dp,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.secondary.withValues(
                                      alpha: 0.18,
                                    ),
                                    borderRadius: BorderRadius.circular(6.dp),
                                    border: Border.all(
                                      color: colorScheme.secondary.withValues(
                                        alpha: 0.6,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    o.code,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
