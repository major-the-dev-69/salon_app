import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/bookings_controller.dart';

class BookingsView extends BaseView<BookingsController> {
  const BookingsView({super.key});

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
    final tabs = [
      'upcoming'.tr,
      'ongoing'.tr,
      'completed'.tr,
      'cancelled'.tr,
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              16.dp,
              topPadding + 14.dp,
              16.dp,
              16.dp,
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
                          AppAssets.calendarIcon,
                          size: 20.dp,
                          color: colorScheme.secondary,
                        ) ??
                        const SizedBox.shrink(),
                    SizedBox(width: 8.dp),
                    Text(
                      'bookings'.tr,
                      style: textTheme.headlineSmall?.copyWith(
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.dp),
                Obx(
                  () => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: List.generate(tabs.length, (i) {
                        final selected = controller.selectedTab.value == i;
                        return Padding(
                          padding: EdgeInsets.only(right: 8.dp),
                          child: InkWell(
                            onTap: () => controller.changeTab(i),
                            borderRadius: BorderRadius.circular(8.dp),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.dp,
                                vertical: 8.dp,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? colorScheme.secondary
                                    : _deepPrimary.withValues(alpha: 0.65),
                                borderRadius: BorderRadius.circular(8.dp),
                                border: Border.all(
                                  color: selected
                                      ? colorScheme.secondary
                                      : colorScheme.secondary.withValues(
                                          alpha: 0.3,
                                        ),
                                ),
                              ),
                              child: Text(
                                tabs[i],
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? colorScheme.onSecondary
                                      : colorScheme.onPrimary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) return const AppLoadingState();
              if (controller.errorMessage.value != null &&
                  controller.bookings.isEmpty) {
                return AppErrorState(
                  message: controller.errorMessage.value!,
                  onRetry: controller.fetchBookings,
                );
              }
              if (controller.bookings.isEmpty) {
                return EmptyStateWidget(title: 'no_bookings'.tr);
              }

              final borderColor = isDark
                  ? colorScheme.secondary.withValues(alpha: 0.18)
                  : colorScheme.outlineVariant.withValues(alpha: 0.7);

              return RefreshIndicator(
                color: colorScheme.secondary,
                onRefresh: controller.fetchBookings,
                child: ListView.separated(
                  padding: EdgeInsets.all(16.dp),
                  itemCount: controller.bookings.length,
                  separatorBuilder: (_, _) => SizedBox(height: 12.dp),
                  itemBuilder: (_, index) {
                    final b = controller.bookings[index];
                    final serviceImage = b.services.isNotEmpty &&
                            b.services.first.images.isNotEmpty
                        ? b.services.first.images.first
                        : (b.worker?.photo ?? '');
                    final serviceTitle = b.services.isNotEmpty
                        ? b.services.first.name
                        : (b.salonName.isNotEmpty ? b.salonName : '#${b.id}');

                    return InkWell(
                      onTap: () =>
                          Get.toNamed(AppRoutes.tracking, arguments: b.id),
                      borderRadius: BorderRadius.circular(8.dp),
                      child: Container(
                        padding: EdgeInsets.all(12.dp),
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
                        child: Column(
                          children: [
                            Row(
                              children: [
                                baseImage(
                                  serviceImage,
                                  width: 68.dp,
                                  height: 68.dp,
                                  radius: 6.dp,
                                ),
                                SizedBox(width: 12.dp),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        serviceTitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.titleMedium?.copyWith(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(height: 3.dp),
                                      Text(
                                        b.salonName.isNotEmpty
                                            ? b.salonName
                                            : '#${b.id}',
                                        style: textTheme.bodySmall?.copyWith(
                                          fontSize: 12.sp,
                                        ),
                                      ),
                                      SizedBox(height: 6.dp),
                                      Row(
                                        children: [
                                          baseIcon(
                                                AppAssets.clockIcon,
                                                size: 13.dp,
                                                color: colorScheme.primary,
                                              ) ??
                                              const SizedBox.shrink(),
                                          SizedBox(width: 4.dp),
                                          Expanded(
                                            child: Text(
                                              DateTimeUtils.formatDateTime(
                                                b.slotStart,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(fontSize: 11.5.sp),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.dp),
                            Divider(
                              height: 1,
                              color: colorScheme.outlineVariant.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            SizedBox(height: 10.dp),
                            Row(
                              children: [
                                if (b.worker != null) ...[
                                  baseImage(
                                    b.worker!.photo ?? '',
                                    width: 24.dp,
                                    height: 24.dp,
                                    radius: 6.dp,
                                  ),
                                  SizedBox(width: 6.dp),
                                  Text(
                                    b.worker!.name,
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.dp,
                                    vertical: 4.dp,
                                  ),
                                  decoration: BoxDecoration(
                                    color: colorScheme.primary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(6.dp),
                                  ),
                                  child: Text(
                                    b.status.apiValue.toUpperCase(),
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w700,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.dp),
                                Text(
                                  DateTimeUtils.formatCurrency(b.totalAmount),
                                  style: textTheme.titleMedium?.copyWith(
                                    fontSize: 15.sp,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
