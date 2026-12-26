import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/style/color/app_color.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../bookings/models/booking_model.dart';
import '../controllers/live_tracking_controller.dart';

class LiveTrackingView extends BaseView<LiveTrackingController> {
  const LiveTrackingView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  @override
  Widget buildBody(BuildContext context) {
    final themeData = Theme.of(context);
    final scheme = themeData.colorScheme;
    final text = themeData.textTheme;
    final deepPrimary = Color.lerp(scheme.primary, scheme.shadow, 0.45)!;
    final topPadding = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(() {
        if (controller.isLoading.value && controller.booking.value == null) {
          return const AppLoadingState();
        }
        final b = controller.booking.value;
        if (b == null) {
          return AppErrorState(
            message: controller.errorMessage.value ?? 'something_wrong'.tr,
            onRetry: controller.fetchStatus,
          );
        }

        return Column(
          children: [
            _buildHeader(scheme, text, deepPrimary, topPadding, b),
            Expanded(
              child: Stack(
                children: [
                  RefreshIndicator(
                    color: scheme.secondary,
                    onRefresh: controller.fetchStatus,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: EdgeInsets.fromLTRB(16.dp, 16.dp, 16.dp, 126.dp),
                      children: [
                        _buildLiveMapCard(themeData, scheme, text, b),
                        SizedBox(height: 16.dp),
                        _buildStatusTimelineCard(themeData, scheme, text, b),
                        SizedBox(height: 16.dp),
                        _buildWorkerCard(themeData, scheme, text, b),
                        SizedBox(height: 16.dp),
                        _buildBookingDetailsCard(themeData, scheme, text, b),
                        if (controller.canModifyBooking) ...[
                          SizedBox(height: 14.dp),
                          _buildModifyActions(scheme, text),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _buildStickyBottomBar(themeData, scheme, text),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader(
    ColorScheme scheme,
    TextTheme text,
    Color deepPrimary,
    double topPadding,
    BookingModel b,
  ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.dp, topPadding + 10.dp, 16.dp, 16.dp),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primary, deepPrimary],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18.dp)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.18),
            blurRadius: 14.dp,
            offset: Offset(0, 4.dp),
          ),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: deepPrimary.withValues(alpha: 0.65),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: Get.back,
              child: Container(
                width: 38.dp,
                height: 38.dp,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scheme.secondary.withValues(alpha: 0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: baseIcon(
                  AppAssets.arrowLeftIcon,
                  size: 18.dp,
                  color: scheme.onPrimary,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.dp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'live_tracking'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.headlineSmall?.copyWith(
                          fontSize: 19.sp,
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.dp),
                    _LiveBadge(label: 'live_badge'.tr),
                  ],
                ),
                SizedBox(height: 2.dp),
                Text(
                  '${'booking_id_label'.tr} #${b.id}',
                  style: text.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: scheme.secondary,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: deepPrimary.withValues(alpha: 0.65),
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: controller.fetchStatus,
              child: Container(
                width: 38.dp,
                height: 38.dp,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scheme.secondary.withValues(alpha: 0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: baseIcon(
                  AppAssets.refreshIcon,
                  size: 17.dp,
                  color: scheme.secondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveMapCard(
    ThemeData themeData,
    ColorScheme scheme,
    TextTheme text,
    BookingModel b,
  ) {
    final eta = controller.etaMinutes.value;
    final dist = controller.distanceKm.value;
    final workerPhoto = b.worker?.photo ?? '';

    return Container(
      decoration: _cardDecoration(themeData, scheme),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 230.dp,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final mapW = constraints.maxWidth;
                final mapH = constraints.maxHeight;
                final workerPt = _RouteMapPainter.pointAt(
                  Size(mapW, mapH),
                  controller.routeProgress.value,
                );

                return Stack(
                  children: [
                    // Styled route map canvas (theme-driven)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RouteMapPainter(
                          bgColor: scheme.primaryContainer.withValues(
                            alpha: 0.38,
                          ),
                          roadColor: themeData.cardColor.withValues(alpha: 0.9),
                          gridColor: scheme.outlineVariant.withValues(
                            alpha: 0.35,
                          ),
                          routeColor: scheme.primary,
                          accentColor: scheme.secondary,
                          progress: controller.routeProgress.value,
                        ),
                      ),
                    ),
                    // Salon origin pin
                    Positioned(
                      left: 18.dp,
                      top: mapH * 0.14,
                      child: _mapPinBadge(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.shopIcon,
                        label: b.salonName.isNotEmpty
                            ? b.salonName
                            : 'salons'.tr,
                        bg: themeData.cardColor,
                        fg: scheme.primary,
                      ),
                    ),
                    // Pulsing worker live beacon
                    Positioned(
                      left: workerPt.dx - 34.dp,
                      top: workerPt.dy - 34.dp,
                      child: _PulsingWorkerMarker(
                        pulseColor: scheme.primary,
                        borderColor: scheme.secondary,
                        child: workerPhoto.isNotEmpty
                            ? baseImage(
                                workerPhoto,
                                width: 40.dp,
                                height: 40.dp,
                                radius: 24.dp,
                              )
                            : Container(
                                width: 40.dp,
                                height: 40.dp,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: baseIcon(
                                  AppAssets.userIcon,
                                  size: 18.dp,
                                  color: scheme.secondary,
                                ),
                              ),
                      ),
                    ),
                    // Customer home destination pin
                    Positioned(
                      right: 18.dp,
                      bottom: mapH * 0.16,
                      child: _mapPinBadge(
                        scheme: scheme,
                        text: text,
                        icon: b.orderType == OrderType.home
                            ? AppAssets.homeIcon
                            : AppAssets.locationIcon,
                        label: b.address?.label ?? 'you_label'.tr,
                        bg: scheme.primary,
                        fg: scheme.onPrimary,
                      ),
                    ),
                    // Floating SOS button
                    Positioned(
                      top: 12.dp,
                      right: 12.dp,
                      child: InkWell(
                        onTap: () => _confirmSos(scheme),
                        borderRadius: BorderRadius.circular(20.dp),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 11.dp,
                            vertical: 7.dp,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.error,
                            borderRadius: BorderRadius.circular(20.dp),
                            boxShadow: [
                              BoxShadow(
                                color: AppColor.error.withValues(alpha: 0.4),
                                blurRadius: 10.dp,
                                offset: Offset(0, 3.dp),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              baseIcon(
                                    AppAssets.dangerIcon,
                                    size: 14.dp,
                                    color: Colors.white,
                                  ) ??
                                  const SizedBox.shrink(),
                              SizedBox(width: 4.dp),
                              Text(
                                'sos'.tr,
                                style: text.bodySmall?.copyWith(
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Coordinates chip
                    if (b.worker?.lat != null && b.worker?.lng != null)
                      Positioned(
                        bottom: 12.dp,
                        left: 12.dp,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9.dp,
                            vertical: 5.dp,
                          ),
                          decoration: BoxDecoration(
                            color: themeData.cardColor.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(14.dp),
                            border: Border.all(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              baseIcon(
                                    AppAssets.gpsIcon,
                                    size: 12.dp,
                                    color: scheme.primary,
                                  ) ??
                                  const SizedBox.shrink(),
                              SizedBox(width: 4.dp),
                              Text(
                                '${b.worker!.lat!.toStringAsFixed(4)}, ${b.worker!.lng!.toStringAsFixed(4)}',
                                style: text.bodySmall?.copyWith(
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          // ETA Strip
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.dp, vertical: 12.dp),
            decoration: BoxDecoration(
              color: themeData.cardColor,
              border: Border(
                top: BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.dp),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(10.dp),
                  ),
                  child: baseIcon(
                    AppAssets.clockIcon,
                    size: 18.dp,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                SizedBox(width: 12.dp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'arriving_in'.tr,
                        style: text.bodySmall?.copyWith(fontSize: 11.5.sp),
                      ),
                      Text(
                        '$eta ${'eta_min_short'.tr} • ${dist.toStringAsFixed(1)} km',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleMedium?.copyWith(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.dp,
                    vertical: 5.dp,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16.dp),
                  ),
                  child: Text(
                    _statusLabel(b.status),
                    style: text.bodySmall?.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: scheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapPinBadge({
    required ColorScheme scheme,
    required TextTheme text,
    required IconData icon,
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.dp, vertical: 5.dp),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18.dp),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.14),
            blurRadius: 8.dp,
            offset: Offset(0, 3.dp),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          baseIcon(icon, size: 13.dp, color: fg) ?? const SizedBox.shrink(),
          SizedBox(width: 4.dp),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 108.dp),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTimelineCard(
    ThemeData themeData,
    ColorScheme scheme,
    TextTheme text,
    BookingModel b,
  ) {
    final steps = [
      'status_accepted'.tr,
      'status_on_the_way'.tr,
      'status_arrived'.tr,
      'status_in_progress'.tr,
      'status_completed'.tr,
    ];
    final activeIdx = controller.activeStepIndex;

    return Container(
      padding: EdgeInsets.all(16.dp),
      decoration: _cardDecoration(themeData, scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            scheme,
            text,
            AppAssets.tickCircleIcon,
            'service_journey'.tr,
          ),
          SizedBox(height: 16.dp),
          Row(
            children: List.generate(steps.length * 2 - 1, (idx) {
              if (idx.isOdd) {
                final stepBefore = idx ~/ 2;
                final done = stepBefore < activeIdx;
                return Expanded(
                  child: Container(
                    height: 3.dp,
                    decoration: BoxDecoration(
                      color: done
                          ? scheme.primary
                          : scheme.outlineVariant.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(2.dp),
                    ),
                  ),
                );
              }
              final stepIdx = idx ~/ 2;
              final completed = stepIdx < activeIdx;
              final active = stepIdx == activeIdx;

              return Container(
                width: active ? 28.dp : 22.dp,
                height: active ? 28.dp : 22.dp,
                decoration: BoxDecoration(
                  color: completed || active
                      ? scheme.primary
                      : themeData.scaffoldBackgroundColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: active
                        ? scheme.secondary
                        : completed
                        ? scheme.primary
                        : scheme.outlineVariant,
                    width: active ? 2.5 : 1.5,
                  ),
                ),
                alignment: Alignment.center,
                child: completed
                    ? baseIcon(
                        AppAssets.tickCircleIcon,
                        size: 13.dp,
                        color: scheme.secondary,
                      )
                    : active
                    ? Container(
                        width: 8.dp,
                        height: 8.dp,
                        decoration: BoxDecoration(
                          color: scheme.secondary,
                          shape: BoxShape.circle,
                        ),
                      )
                    : Text(
                        '${stepIdx + 1}',
                        style: text.bodySmall?.copyWith(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w700,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
              );
            }),
          ),
          SizedBox(height: 10.dp),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: List.generate(steps.length, (idx) {
              final active = idx == activeIdx;
              final completed = idx < activeIdx;
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.dp),
                  child: Text(
                    steps[idx],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(
                      fontSize: 10.sp,
                      height: 1.2,
                      fontWeight: active || completed
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: active
                          ? scheme.primary
                          : completed
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWorkerCard(
    ThemeData themeData,
    ColorScheme scheme,
    TextTheme text,
    BookingModel b,
  ) {
    final worker = b.worker;
    final photo = worker?.photo ?? '';

    return Container(
      padding: EdgeInsets.all(16.dp),
      decoration: _cardDecoration(themeData, scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            scheme,
            text,
            AppAssets.userIcon,
            'assigned_professional'.tr,
          ),
          SizedBox(height: 14.dp),
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.5.dp),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.secondary, width: 2),
                ),
                child: baseImage(
                  photo,
                  width: 56.dp,
                  height: 56.dp,
                  radius: 30.dp,
                ),
              ),
              SizedBox(width: 12.dp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            worker?.name ?? 'select_professional'.tr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (worker?.isVerified == true) ...[
                          SizedBox(width: 5.dp),
                          baseIcon(
                                AppAssets.verifyIcon,
                                size: 16.dp,
                                color: AppColor.success,
                              ) ??
                              const SizedBox.shrink(),
                        ],
                      ],
                    ),
                    SizedBox(height: 4.dp),
                    Row(
                      children: [
                        baseIcon(
                              AppAssets.starIcon,
                              size: 13.dp,
                              color: scheme.secondary,
                            ) ??
                            const SizedBox.shrink(),
                        SizedBox(width: 4.dp),
                        Text(
                          (worker?.rating ?? 4.9).toStringAsFixed(1),
                          style: text.bodySmall?.copyWith(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: scheme.onSurface,
                          ),
                        ),
                        if (worker?.isVerified == true) ...[
                          SizedBox(width: 8.dp),
                          Text(
                            '•  ${'verified'.tr}',
                            style: text.bodySmall?.copyWith(
                              fontSize: 11.5.sp,
                              color: AppColor.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (worker != null && worker.skills.isNotEmpty) ...[
                      SizedBox(height: 6.dp),
                      Wrap(
                        spacing: 6.dp,
                        runSpacing: 4.dp,
                        children: worker.skills
                            .map(
                              (skill) => Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8.dp,
                                  vertical: 2.5.dp,
                                ),
                                decoration: BoxDecoration(
                                  color: scheme.secondaryContainer.withValues(
                                    alpha: 0.7,
                                  ),
                                  borderRadius: BorderRadius.circular(10.dp),
                                ),
                                child: Text(
                                  skill,
                                  style: text.bodySmall?.copyWith(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w600,
                                    color: scheme.onSecondaryContainer,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.dp),
          const Divider(),
          SizedBox(height: 12.dp),
          Row(
            children: [
              Expanded(
                child: _workerActionButton(
                  scheme: scheme,
                  text: text,
                  icon: AppAssets.callIcon,
                  label: 'call_worker'.tr,
                  filled: true,
                  onTap: controller.callWorker,
                ),
              ),
              SizedBox(width: 8.dp),
              Expanded(
                child: _workerActionButton(
                  scheme: scheme,
                  text: text,
                  icon: AppAssets.messageIcon,
                  label: 'chat_label'.tr,
                  onTap: controller.openChat,
                ),
              ),
              SizedBox(width: 8.dp),
              _workerIconAction(
                scheme: scheme,
                icon: AppAssets.shareIcon,
                onTap: controller.shareTrip,
              ),
            ],
          ),
          SizedBox(height: 10.dp),
          Row(
            children: [
              baseIcon(
                    AppAssets.shieldTickIcon,
                    size: 13.dp,
                    color: AppColor.success,
                  ) ??
                  const SizedBox.shrink(),
              SizedBox(width: 6.dp),
              Expanded(
                child: Text(
                  'masked_call_note'.tr,
                  style: text.bodySmall?.copyWith(fontSize: 11.sp),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _workerActionButton({
    required ColorScheme scheme,
    required TextTheme text,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool filled = false,
  }) {
    final bg = filled
        ? scheme.primary
        : scheme.primaryContainer.withValues(alpha: 0.45);
    final fg = filled ? scheme.onPrimary : scheme.onPrimaryContainer;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.dp),
      child: Container(
        height: 40.dp,
        padding: EdgeInsets.symmetric(horizontal: 10.dp),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10.dp),
          border: filled
              ? null
              : Border.all(color: scheme.primary.withValues(alpha: 0.28)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            baseIcon(
                  icon,
                  size: 15.dp,
                  color: filled ? scheme.secondary : fg,
                ) ??
                const SizedBox.shrink(),
            SizedBox(width: 6.dp),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _workerIconAction({
    required ColorScheme scheme,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.dp),
      child: Container(
        width: 40.dp,
        height: 40.dp,
        decoration: BoxDecoration(
          color: scheme.secondaryContainer.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(10.dp),
        ),
        alignment: Alignment.center,
        child: baseIcon(icon, size: 17.dp, color: scheme.onSecondaryContainer),
      ),
    );
  }

  Widget _buildBookingDetailsCard(
    ThemeData themeData,
    ColorScheme scheme,
    TextTheme text,
    BookingModel b,
  ) {
    return Container(
      padding: EdgeInsets.all(16.dp),
      decoration: _cardDecoration(themeData, scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            scheme,
            text,
            AppAssets.scissorIcon,
            'booking_details_label'.tr,
            trailing: Text(
              DateTimeUtils.formatCurrency(b.totalAmount),
              style: text.titleMedium?.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
          ),
          if (b.services.isNotEmpty) ...[
            SizedBox(height: 12.dp),
            ...b.services.map(
              (s) => Padding(
                padding: EdgeInsets.only(bottom: 8.dp),
                child: Row(
                  children: [
                    baseImage(
                      s.images.isNotEmpty ? s.images.first : '',
                      width: 46.dp,
                      height: 46.dp,
                      radius: 8.dp,
                    ),
                    SizedBox(width: 10.dp),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodyLarge?.copyWith(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            DateTimeUtils.formatDurationMinutes(s.durationMin),
                            style: text.bodySmall?.copyWith(fontSize: 11.5.sp),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      DateTimeUtils.formatCurrency(
                        s.effectivePrice(b.orderType),
                      ),
                      style: text.bodyLarge?.copyWith(
                        fontSize: 13.5.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (b.address != null) ...[
            SizedBox(height: 6.dp),
            const Divider(),
            SizedBox(height: 12.dp),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.all(7.dp),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8.dp),
                  ),
                  child: baseIcon(
                    AppAssets.locationIcon,
                    size: 16.dp,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                SizedBox(width: 10.dp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${'service_address_label'.tr} • ${b.address!.label}',
                        style: text.bodySmall?.copyWith(
                          fontSize: 11.5.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 2.dp),
                      Text(
                        b.address!.line1,
                        style: text.bodyLarge?.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (b.address!.landmark.isNotEmpty)
                        Text(
                          b.address!.landmark,
                          style: text.bodySmall?.copyWith(fontSize: 11.5.sp),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModifyActions(ColorScheme scheme, TextTheme text) {
    return Row(
      children: [
        Expanded(
          child: baseButton(
            'reschedule'.tr,
            isOutlined: true,
            borderRadius: 10.dp,
            onTap: controller.rescheduleBooking,
            icon: baseIcon(
              AppAssets.calendarIcon,
              size: 16.dp,
              color: scheme.primary,
            ),
          ),
        ),
        SizedBox(width: 10.dp),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _confirmCancel(scheme),
            style: OutlinedButton.styleFrom(
              minimumSize: Size.fromHeight(AppDimens.buttonHeight),
              foregroundColor: AppColor.error,
              side: const BorderSide(color: AppColor.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.dp),
              ),
            ),
            icon:
                baseIcon(
                  AppAssets.closeCircleIcon,
                  size: 17.dp,
                  color: AppColor.error,
                ) ??
                const SizedBox.shrink(),
            label: Text('cancel'.tr),
          ),
        ),
      ],
    );
  }

  Widget _buildStickyBottomBar(
    ThemeData themeData,
    ColorScheme scheme,
    TextTheme text,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: themeData.cardColor,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.14),
            blurRadius: 18.dp,
            offset: Offset(0, -6.dp),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.dp, 10.dp, 16.dp, 12.dp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  baseIcon(
                        AppAssets.infoCircleIcon,
                        size: 13.dp,
                        color: scheme.onSurfaceVariant,
                      ) ??
                      const SizedBox.shrink(),
                  SizedBox(width: 5.dp),
                  Flexible(
                    child: Text(
                      'qr_ready_hint'.tr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(fontSize: 11.sp),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.dp),
              baseButton(
                'scan_start_qr'.tr,
                onTap: controller.openArrivalVerification,
                borderRadius: 10.dp,
                icon: baseIcon(
                  AppAssets.verifyIcon,
                  size: 18.dp,
                  color: scheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration(ThemeData themeData, ColorScheme scheme) {
    return BoxDecoration(
      color: themeData.cardColor,
      borderRadius: BorderRadius.circular(16.dp),
      border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
      boxShadow: [
        BoxShadow(
          color: scheme.shadow.withValues(alpha: 0.08),
          blurRadius: 12.dp,
          offset: Offset(0, 4.dp),
        ),
      ],
    );
  }

  Widget _sectionHeader(
    ColorScheme scheme,
    TextTheme text,
    IconData icon,
    String title, {
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.dp),
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8.dp),
          ),
          child: baseIcon(icon, size: 15.dp, color: scheme.onPrimaryContainer),
        ),
        SizedBox(width: 8.dp),
        Expanded(
          child: Text(
            title,
            style: text.titleLarge?.copyWith(
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }

  String _statusLabel(BookingStatus status) {
    switch (status) {
      case BookingStatus.accepted:
        return 'status_accepted'.tr;
      case BookingStatus.onTheWay:
        return 'status_on_the_way'.tr;
      case BookingStatus.arrived:
        return 'status_arrived'.tr;
      case BookingStatus.inProgress:
        return 'status_in_progress'.tr;
      case BookingStatus.completed:
        return 'status_completed'.tr;
      default:
        return 'status_requested'.tr;
    }
  }

  void _confirmSos(ColorScheme scheme) {
    Get.defaultDialog(
      title: 'sos_alert_title'.tr,
      middleText: 'sos_alert_msg'.tr,
      textCancel: 'cancel'.tr,
      textConfirm: 'send_sos'.tr,
      buttonColor: AppColor.error,
      confirmTextColor: Colors.white,
      cancelTextColor: scheme.primary,
      onConfirm: () {
        Get.back();
        controller.sendSosAlert();
      },
    );
  }

  void _confirmCancel(ColorScheme scheme) {
    Get.defaultDialog(
      title: 'cancel_confirm_title'.tr,
      middleText: 'cancel_confirm_msg'.tr,
      textCancel: 'cancel'.tr,
      textConfirm: 'reject'.tr,
      buttonColor: AppColor.error,
      confirmTextColor: Colors.white,
      cancelTextColor: scheme.primary,
      onConfirm: () {
        Get.back();
        controller.cancelBooking();
      },
    );
  }
}

class _LiveBadge extends StatefulWidget {
  const _LiveBadge({required this.label});

  final String label;

  @override
  State<_LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<_LiveBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 7.dp, vertical: 3.dp),
      decoration: BoxDecoration(
        color: AppColor.success.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10.dp),
        border: Border.all(color: AppColor.success.withValues(alpha: 0.65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FadeTransition(
            opacity: Tween<double>(begin: 0.35, end: 1.0).animate(_anim),
            child: Container(
              width: 6.dp,
              height: 6.dp,
              decoration: const BoxDecoration(
                color: AppColor.success,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: 4.dp),
          Text(
            widget.label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingWorkerMarker extends StatefulWidget {
  const _PulsingWorkerMarker({
    required this.pulseColor,
    required this.borderColor,
    required this.child,
  });

  final Color pulseColor;
  final Color borderColor;
  final Widget child;

  @override
  State<_PulsingWorkerMarker> createState() => _PulsingWorkerMarkerState();
}

class _PulsingWorkerMarkerState extends State<_PulsingWorkerMarker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68.dp,
      height: 68.dp,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _anim,
            builder: (_, _) {
              final scale = 0.7 + (_anim.value * 0.7);
              final opacity = (1.0 - _anim.value).clamp(0.0, 1.0);
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 58.dp,
                  height: 58.dp,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: widget.pulseColor.withValues(alpha: opacity * 0.35),
                  ),
                ),
              );
            },
          ),
          Container(
            padding: EdgeInsets.all(2.5.dp),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.pulseColor,
              border: Border.all(color: widget.borderColor, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.25),
                  blurRadius: 10.dp,
                  offset: Offset(0, 4.dp),
                ),
              ],
            ),
            child: widget.child,
          ),
        ],
      ),
    );
  }
}

class _RouteMapPainter extends CustomPainter {
  _RouteMapPainter({
    required this.bgColor,
    required this.roadColor,
    required this.gridColor,
    required this.routeColor,
    required this.accentColor,
    required this.progress,
  });

  final Color bgColor;
  final Color roadColor;
  final Color gridColor;
  final Color routeColor;
  final Color accentColor;
  final double progress;

  static Path _buildRoutePath(Size size) {
    return Path()
      ..moveTo(size.width * 0.18, size.height * 0.32)
      ..cubicTo(
        size.width * 0.38,
        size.height * 0.22,
        size.width * 0.48,
        size.height * 0.72,
        size.width * 0.8,
        size.height * 0.74,
      );
  }

  static Offset pointAt(Size size, double progress) {
    final path = _buildRoutePath(size);
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) {
      return Offset(size.width * 0.5, size.height * 0.5);
    }
    final metric = metrics.first;
    final tangent = metric.getTangentForOffset(
      metric.length * progress.clamp(0.0, 1.0),
    );
    return tangent?.position ?? Offset(size.width * 0.5, size.height * 0.5);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = bgColor;
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Subtle city grid
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 36) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Stylized avenues
    final roadPaint = Paint()
      ..color = roadColor
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final road1 = Path()
      ..moveTo(-10, size.height * 0.28)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.14,
        size.width + 10,
        size.height * 0.42,
      );
    final road2 = Path()
      ..moveTo(size.width * 0.2, -10)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.55,
        size.width * 0.72,
        size.height + 10,
      );
    canvas.drawPath(road1, roadPaint);
    canvas.drawPath(road2, roadPaint);

    // Active route curve
    final routePath = _buildRoutePath(size);

    // Dashed route preview
    final dashPaint = Paint()
      ..color = routeColor.withValues(alpha: 0.38)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final metric in routePath.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = math.min(distance + 9, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), dashPaint);
        distance += 16;
      }

      // Completed portion
      final activePaint = Paint()
        ..color = routeColor
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(
        metric.extractPath(0, metric.length * progress.clamp(0.0, 1.0)),
        activePaint,
      );

      // Highlight dot at origin
      final start = metric.getTangentForOffset(0)?.position;
      if (start != null) {
        canvas.drawCircle(start, 6, Paint()..color = accentColor);
        canvas.drawCircle(start, 3.2, Paint()..color = routeColor);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RouteMapPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.routeColor != routeColor ||
      oldDelegate.bgColor != bgColor;
}
