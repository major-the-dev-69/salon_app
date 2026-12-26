import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../components/empty_state_widget.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/style/color/app_color.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/service_detail_controller.dart';
import '../models/service_detail_model.dart';

class ServiceDetailView extends BaseView<ServiceDetailController> {
  const ServiceDetailView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  Color get _deepPrimary =>
      Color.lerp(colorScheme.primary, colorScheme.shadow, 0.42)!;

  Color _cardBorder(bool isDark) => isDark
      ? colorScheme.secondary.withValues(alpha: 0.2)
      : colorScheme.outlineVariant.withValues(alpha: 0.55);

  @override
  Widget buildBody(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(() {
        if (controller.isLoading.value && controller.detail.value == null) {
          return const AppLoadingState();
        }
        if (controller.errorMessage.value != null &&
            controller.detail.value == null) {
          return AppErrorState(
            message: controller.errorMessage.value!,
            onRetry: controller.fetchDetail,
          );
        }

        final d = controller.detail.value;
        if (d == null) {
          return EmptyStateWidget(title: 'no_services'.tr);
        }

        final s = d.service;
        final gallery = controller.galleryImages;

        return Stack(
          children: [
            CustomScrollView(
              controller: controller.scrollController,
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildHeroSliver(context, d, gallery, isDark),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(16.dp, 0, 16.dp, 124.dp),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSummaryCard(d, s, isDark),
                        if (d.highlights.isNotEmpty) ...[
                          SizedBox(height: 16.dp),
                          _buildHighlightsStrip(d.highlights, isDark),
                        ],
                        SizedBox(height: 18.dp),
                        _buildOverviewCard(d, isDark),
                        if (d.inclusions.isNotEmpty) ...[
                          SizedBox(height: 18.dp),
                          _buildInclusionsSection(d.inclusions, isDark),
                        ],
                        if (d.productsUsed.isNotEmpty) ...[
                          SizedBox(height: 18.dp),
                          _buildProductsSection(d.productsUsed, isDark),
                        ],
                        if (d.beforeAfter.isNotEmpty) ...[
                          SizedBox(height: 18.dp),
                          _buildBeforeAfterSection(
                            d.beforeAfter.first,
                            isDark,
                          ),
                        ],
                        if (d.hygieneNotes.isNotEmpty) ...[
                          SizedBox(height: 18.dp),
                          _buildHygieneCard(d.hygieneNotes, isDark),
                        ],
                        SizedBox(height: 18.dp),
                        _buildReviewsSection(d, isDark),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildStickyBottomBar(d, isDark),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeroSliver(
    BuildContext context,
    ServiceDetailModel d,
    List<String> gallery,
    bool isDark,
  ) {
    final expandedHeight = 330.dp;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: true,
      elevation: 0,
      stretch: true,
      backgroundColor: colorScheme.primary,
      leadingWidth: 64.dp,
      leading: Padding(
        padding: EdgeInsets.only(left: 14.dp, top: 8.dp, bottom: 8.dp),
        child: _circleActionButton(
          icon: AppAssets.arrowLeftIcon,
          onTap: Get.back,
        ),
      ),
      title: Obx(
        () => AnimatedOpacity(
          duration: const Duration(milliseconds: 220),
          opacity: controller.isHeaderCollapsed.value ? 1.0 : 0.0,
          child: Text(
            d.service.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: colorScheme.onPrimary,
            ),
          ),
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 8.dp),
          child: _circleActionButton(
            icon: AppAssets.shareIcon,
            onTap: controller.onShare,
          ),
        ),
        SizedBox(width: 8.dp),
        Padding(
          padding: EdgeInsets.only(right: 14.dp, top: 8.dp, bottom: 8.dp),
          child: Obx(
            () => _circleActionButton(
              icon: controller.isFavorite.value
                  ? AppAssets.heartIcon
                  : AppAssets.heartOutlineIcon,
              iconColor: controller.isFavorite.value
                  ? AppColor.accent
                  : Colors.white,
              onTap: controller.toggleFavorite,
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [
          StretchMode.zoomBackground,
          StretchMode.fadeTitle,
        ],
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (gallery.isNotEmpty)
              PageView.builder(
                controller: controller.pageController,
                itemCount: gallery.length,
                onPageChanged: controller.onImageChanged,
                itemBuilder: (_, index) {
                  return baseImage(
                    gallery[index],
                    fit: BoxFit.cover,
                    radius: 0,
                  );
                },
              )
            else
              Container(color: _deepPrimary),
            // Top dark scrim for crisp icons
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.0, 0.3, 0.65, 1.0],
                    colors: [
                      Colors.black.withValues(alpha: 0.55),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.15),
                      _deepPrimary.withValues(alpha: 0.85),
                    ],
                  ),
                ),
              ),
            ),
            // Bottom overlay: discount pill + dots + counter
            Positioned(
              left: 16.dp,
              right: 16.dp,
              bottom: 30.dp,
              child: Row(
                children: [
                  if (d.discountLabel != null && d.discountLabel!.isNotEmpty)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.dp,
                        vertical: 5.dp,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        borderRadius: BorderRadius.circular(20.dp),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          baseIcon(
                                AppAssets.discountIcon,
                                size: 13.dp,
                                color: colorScheme.primary,
                              ) ??
                              const SizedBox.shrink(),
                          SizedBox(width: 4.dp),
                          Text(
                            d.discountLabel!,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.primary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  if (gallery.length > 1)
                    Obx(
                      () => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(gallery.length, (idx) {
                          final active =
                              controller.currentImageIndex.value == idx;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: EdgeInsets.symmetric(horizontal: 3.dp),
                            height: 6.dp,
                            width: active ? 20.dp : 6.dp,
                            decoration: BoxDecoration(
                              color: active
                                  ? colorScheme.secondary
                                  : Colors.white.withValues(alpha: 0.55),
                              borderRadius: BorderRadius.circular(10.dp),
                            ),
                          );
                        }),
                      ),
                    ),
                  SizedBox(width: 10.dp),
                  if (gallery.length > 1)
                    Obx(
                      () => Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 9.dp,
                          vertical: 4.dp,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(16.dp),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            baseIcon(
                                  AppAssets.galleryIcon,
                                  size: 12.dp,
                                  color: colorScheme.secondary,
                                ) ??
                                const SizedBox.shrink(),
                            SizedBox(width: 4.dp),
                            Text(
                              '${controller.currentImageIndex.value + 1}/${gallery.length}',
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Rounded top notch blending into scaffold background
            Positioned(
              left: 0,
              right: 0,
              bottom: -1,
              child: Container(
                height: 22.dp,
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(22.dp),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circleActionButton({
    required IconData icon,
    required VoidCallback onTap,
    Color color = Colors.black,
    Color iconColor = Colors.white,
  }) {
    return Material(
      color: color.withValues(alpha: 0.42),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 40.dp,
          height: 40.dp,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          alignment: Alignment.center,
          child: baseIcon(icon, size: 19.dp, color: iconColor),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    ServiceDetailModel d,
    dynamic s,
    bool isDark,
  ) {
    final genderLabel = s.gender == Gender.men
        ? 'men'.tr
        : s.gender == Gender.women
            ? 'women'.tr
            : 'unisex'.tr;

    return Container(
      padding: EdgeInsets.all(16.dp),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.dp),
        border: Border.all(color: _cardBorder(isDark)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.3 : 0.06),
            blurRadius: 18.dp,
            offset: Offset(0, 6.dp),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8.dp,
            runSpacing: 6.dp,
            children: [
              _softTag(
                icon: AppAssets.crownIcon,
                label: 'popular_choice'.tr,
                bg: colorScheme.secondary.withValues(alpha: 0.22),
                fg: isDark ? colorScheme.secondary : colorScheme.primary,
              ),
              _softTag(
                icon: AppAssets.sparkleIcon,
                label: genderLabel,
                bg: colorScheme.primary.withValues(alpha: 0.1),
                fg: isDark ? colorScheme.secondary : colorScheme.primary,
              ),
            ],
          ),
          SizedBox(height: 12.dp),
          Text(
            s.name,
            style: textTheme.headlineSmall?.copyWith(
              fontSize: 21.sp,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          if (d.subtitle.isNotEmpty) ...[
            SizedBox(height: 6.dp),
            Text(
              d.subtitle,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.5.sp,
                height: 1.35,
              ),
            ),
          ],
          SizedBox(height: 14.dp),
          Row(
            children: [
              // Rating chip
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 9.dp,
                  vertical: 5.dp,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(8.dp),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    baseIcon(
                          AppAssets.starIcon,
                          size: 13.dp,
                          color: colorScheme.secondary,
                        ) ??
                        const SizedBox.shrink(),
                    SizedBox(width: 4.dp),
                    Text(
                      d.rating.toStringAsFixed(1),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.dp),
              Flexible(
                child: Text(
                  '${d.reviewCount} ${'reviews'.tr}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (d.bookedCountLabel.isNotEmpty) ...[
                _dotSeparator(),
                Flexible(
                  child: Text(
                    '${d.bookedCountLabel} ${'booked_label'.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 14.dp),
          Divider(height: 1, color: _cardBorder(isDark)),
          SizedBox(height: 14.dp),
          // Mode Selector: Visit Salon vs Home Service
          Obx(() {
            final isHome = controller.selectedOrderType.value == OrderType.home;
            final salonAvailable = controller.supportsSalonVisit;
            final homeAvailable = controller.supportsHomeService;

            return Row(
              children: [
                if (salonAvailable)
                  Expanded(
                    child: _modeOptionTile(
                      isSelected: !isHome,
                      icon: AppAssets.shopIcon,
                      title: 'salon_visit'.tr,
                      price: DateTimeUtils.formatCurrency(s.price),
                      duration: DateTimeUtils.formatDurationMinutes(
                        s.durationMin,
                      ),
                      isDark: isDark,
                      onTap: () => controller.selectOrderType(OrderType.salon),
                    ),
                  ),
                if (salonAvailable && homeAvailable) SizedBox(width: 10.dp),
                if (homeAvailable)
                  Expanded(
                    child: _modeOptionTile(
                      isSelected: isHome,
                      icon: AppAssets.homeIcon,
                      title: 'home_service'.tr,
                      price: DateTimeUtils.formatCurrency(
                        s.effectivePrice(OrderType.home),
                      ),
                      duration: DateTimeUtils.formatDurationMinutes(
                        s.durationMin,
                      ),
                      isDark: isDark,
                      onTap: () => controller.selectOrderType(OrderType.home),
                    ),
                  ),
              ],
            );
          }),
          SizedBox(height: 10.dp),
          Obx(() {
            final isHome = controller.selectedOrderType.value == OrderType.home;
            return Row(
              children: [
                baseIcon(
                      AppAssets.infoCircleIcon,
                      size: 14.dp,
                      color: colorScheme.primary,
                    ) ??
                    const SizedBox.shrink(),
                SizedBox(width: 6.dp),
                Expanded(
                  child: Text(
                    isHome
                        ? 'home_service_charge'.tr
                        : controller.supportsHomeService
                            ? 'all_inclusive_note'.tr
                            : 'service_unavailable_home'.tr,
                    style: textTheme.bodySmall?.copyWith(fontSize: 11.5.sp),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _modeOptionTile({
    required bool isSelected,
    required IconData icon,
    required String title,
    required String price,
    required String duration,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final bg = isSelected
        ? colorScheme.primary.withValues(alpha: isDark ? 0.45 : 0.08)
        : theme.scaffoldBackgroundColor;
    final border = isSelected ? colorScheme.primary : _cardBorder(isDark);
    final accentColor = isDark ? colorScheme.secondary : colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.dp),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.all(12.dp),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12.dp),
          border: Border.all(color: border, width: isSelected ? 1.5 : 1.0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                baseIcon(
                      icon,
                      size: 16.dp,
                      color: isSelected
                          ? accentColor
                          : colorScheme.onSurfaceVariant,
                    ) ??
                    const SizedBox.shrink(),
                SizedBox(width: 6.dp),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: isSelected
                          ? accentColor
                          : colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                if (isSelected)
                  baseIcon(
                        AppAssets.tickCircleIcon,
                        size: 15.dp,
                        color: accentColor,
                      ) ??
                      const SizedBox.shrink(),
              ],
            ),
            SizedBox(height: 8.dp),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  price,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? accentColor : null,
                  ),
                ),
                SizedBox(width: 6.dp),
                Flexible(
                  child: Text(
                    duration,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(fontSize: 11.sp),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightsStrip(List<String> highlights, bool isDark) {
    final icons = [
      AppAssets.awardIcon,
      AppAssets.shieldTickIcon,
      AppAssets.flashIcon,
      AppAssets.verifyIcon,
    ];

    return SizedBox(
      height: 38.dp,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: highlights.length,
        separatorBuilder: (_, _) => SizedBox(width: 8.dp),
        itemBuilder: (_, idx) {
          final icon = icons[idx % icons.length];
          return Container(
            padding: EdgeInsets.symmetric(horizontal: 12.dp, vertical: 7.dp),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(20.dp),
              border: Border.all(color: _cardBorder(isDark)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                baseIcon(
                      icon,
                      size: 14.dp,
                      color: isDark
                          ? colorScheme.secondary
                          : colorScheme.primary,
                    ) ??
                    const SizedBox.shrink(),
                SizedBox(width: 6.dp),
                Text(
                  highlights[idx],
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCard(ServiceDetailModel d, bool isDark) {
    final description = d.longDescription.isNotEmpty
        ? d.longDescription
        : d.service.description;

    return _sectionCard(
      isDark: isDark,
      icon: AppAssets.sparkleIcon,
      title: 'service_overview'.tr,
      child: Obx(() {
        final expanded = controller.isDescriptionExpanded.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              description,
              maxLines: expanded ? null : 3,
              overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.5.sp,
                height: 1.5,
              ),
            ),
            if (description.length > 130) ...[
              SizedBox(height: 6.dp),
              GestureDetector(
                onTap: controller.toggleDescription,
                child: Text(
                  expanded ? 'read_less'.tr : 'read_more'.tr,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? colorScheme.secondary
                        : colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildInclusionsSection(
    List<ServiceStepModel> steps,
    bool isDark,
  ) {
    final totalMin = steps.fold<int>(0, (sum, e) => sum + e.durationMin);

    return _sectionCard(
      isDark: isDark,
      icon: AppAssets.tickCircleIcon,
      title: 'whats_included'.tr,
      trailing: _softTag(
        icon: AppAssets.clockIcon,
        label: DateTimeUtils.formatDurationMinutes(totalMin),
        bg: colorScheme.secondary.withValues(alpha: 0.2),
        fg: isDark ? colorScheme.secondary : colorScheme.primary,
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          final step = steps[index];
          final isLast = index == steps.length - 1;

          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 28.dp,
                  child: Column(
                    children: [
                      Container(
                        width: 26.dp,
                        height: 26.dp,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.secondary,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w800,
                            color: colorScheme.secondary,
                          ),
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 1.5,
                            margin: EdgeInsets.symmetric(vertical: 4.dp),
                            color: colorScheme.secondary.withValues(
                              alpha: 0.45,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: 12.dp),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: isLast ? 0 : 14.dp),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                step.title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            SizedBox(width: 8.dp),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 7.dp,
                                vertical: 3.dp,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withValues(
                                  alpha: isDark ? 0.35 : 0.08,
                                ),
                                borderRadius: BorderRadius.circular(6.dp),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  baseIcon(
                                        AppAssets.timerIcon,
                                        size: 11.dp,
                                        color: isDark
                                            ? colorScheme.secondary
                                            : colorScheme.primary,
                                      ) ??
                                      const SizedBox.shrink(),
                                  SizedBox(width: 3.dp),
                                  Text(
                                    DateTimeUtils.formatDurationMinutes(
                                      step.durationMin,
                                    ),
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.w700,
                                      color: isDark
                                          ? colorScheme.secondary
                                          : colorScheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3.dp),
                        Text(
                          step.description,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12.5.sp,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildProductsSection(
    List<ServiceProductModel> products,
    bool isDark,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeaderRow(
          icon: AppAssets.dropIcon,
          title: 'products_used'.tr,
          isDark: isDark,
        ),
        SizedBox(height: 10.dp),
        SizedBox(
          height: 192.dp,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: products.length,
            separatorBuilder: (_, _) => SizedBox(width: 12.dp),
            itemBuilder: (_, idx) {
              final p = products[idx];
              return Container(
                width: 158.dp,
                padding: EdgeInsets.all(10.dp),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(14.dp),
                  border: Border.all(color: _cardBorder(isDark)),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withValues(
                        alpha: isDark ? 0.25 : 0.04,
                      ),
                      blurRadius: 10.dp,
                      offset: Offset(0, 4.dp),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        baseImage(
                          p.imageUrl,
                          width: double.infinity,
                          height: 92.dp,
                          radius: 10.dp,
                        ),
                        Positioned(
                          left: 6.dp,
                          top: 6.dp,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.dp,
                              vertical: 3.dp,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primary.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(6.dp),
                            ),
                            child: Text(
                              p.brand,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 9.5.sp,
                                fontWeight: FontWeight.w700,
                                color: colorScheme.secondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.dp),
                    Text(
                      p.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 3.dp),
                    Text(
                      p.benefit,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.sp,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBeforeAfterSection(BeforeAfterModel item, bool isDark) {
    return _sectionCard(
      isDark: isDark,
      icon: AppAssets.brushIcon,
      title: 'before_and_after'.tr,
      trailing: Text(
        'drag_to_compare'.tr,
        style: textTheme.bodySmall?.copyWith(
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
          color: isDark ? colorScheme.secondary : colorScheme.primary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (item.title.isNotEmpty) ...[
            Text(
              item.title,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 10.dp),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(14.dp),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = 220.dp;

                return Obx(() {
                  final split = controller.compareSplit.value;
                  final dividerX = width * split;

                  return GestureDetector(
                    onHorizontalDragUpdate: (details) {
                      controller.updateCompareSplit(
                        details.localPosition.dx / width,
                      );
                    },
                    onTapDown: (details) {
                      controller.updateCompareSplit(
                        details.localPosition.dx / width,
                      );
                    },
                    child: SizedBox(
                      width: width,
                      height: height,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // After image (right side / base)
                          baseImage(
                            item.afterImage,
                            width: width,
                            height: height,
                            radius: 0,
                          ),
                          // Before image clipped to left of slider
                          ClipRect(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              widthFactor: split,
                              child: SizedBox(
                                width: width,
                                height: height,
                                child: baseImage(
                                  item.beforeImage,
                                  width: width,
                                  height: height,
                                  radius: 0,
                                ),
                              ),
                            ),
                          ),
                          // Labels
                          Positioned(
                            left: 10.dp,
                            top: 10.dp,
                            child: _overlayLabel(
                              'before_label'.tr,
                              Colors.black.withValues(alpha: 0.6),
                              Colors.white,
                            ),
                          ),
                          Positioned(
                            right: 10.dp,
                            top: 10.dp,
                            child: _overlayLabel(
                              'after_label'.tr,
                              colorScheme.secondary,
                              colorScheme.primary,
                            ),
                          ),
                          // Vertical divider line
                          Positioned(
                            left: dividerX - 1.5,
                            top: 0,
                            bottom: 0,
                            child: Container(
                              width: 3,
                              color: colorScheme.secondary,
                            ),
                          ),
                          // Draggable handle
                          Positioned(
                            left: dividerX - 18.dp,
                            top: (height / 2) - 18.dp,
                            child: Container(
                              width: 36.dp,
                              height: 36.dp,
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: colorScheme.secondary,
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 8.dp,
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  baseIcon(
                                        AppAssets.arrowLeftIcon,
                                        size: 12.dp,
                                        color: colorScheme.secondary,
                                      ) ??
                                      const SizedBox.shrink(),
                                  baseIcon(
                                        AppAssets.arrowRightIcon,
                                        size: 12.dp,
                                        color: colorScheme.secondary,
                                      ) ??
                                      const SizedBox.shrink(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHygieneCard(List<String> notes, bool isDark) {
    return Container(
      padding: EdgeInsets.all(16.dp),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [colorScheme.primary.withValues(alpha: 0.55), _deepPrimary]
              : [
                  colorScheme.primary.withValues(alpha: 0.06),
                  colorScheme.secondary.withValues(alpha: 0.14),
                ],
        ),
        borderRadius: BorderRadius.circular(16.dp),
        border: Border.all(
          color: colorScheme.secondary.withValues(alpha: isDark ? 0.3 : 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(7.dp),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(8.dp),
                ),
                child: baseIcon(
                  AppAssets.shieldTickIcon,
                  size: 16.dp,
                  color: colorScheme.secondary,
                ),
              ),
              SizedBox(width: 10.dp),
              Text(
                'hygiene_and_safety'.tr,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.dp),
          ...notes.map(
            (note) => Padding(
              padding: EdgeInsets.only(bottom: 8.dp),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 2.dp),
                    child: baseIcon(
                      AppAssets.verifyIcon,
                      size: 15.dp,
                      color: AppColor.success,
                    ),
                  ),
                  SizedBox(width: 8.dp),
                  Expanded(
                    child: Text(
                      note,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13.sp,
                        height: 1.35,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection(ServiceDetailModel d, bool isDark) {
    return _sectionCard(
      isDark: isDark,
      icon: AppAssets.messageIcon,
      title: 'customer_reviews'.tr,
      trailing: Text(
        '${d.reviewCount} ${'reviews'.tr}',
        style: textTheme.bodySmall?.copyWith(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Aggregate rating summary
          Container(
            padding: EdgeInsets.all(14.dp),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(12.dp),
              border: Border.all(color: _cardBorder(isDark)),
            ),
            child: Row(
              children: [
                Column(
                  children: [
                    Text(
                      d.rating.toStringAsFixed(1),
                      style: textTheme.headlineSmall?.copyWith(
                        fontSize: 30.sp,
                        fontWeight: FontWeight.w800,
                        color: isDark
                            ? colorScheme.secondary
                            : colorScheme.primary,
                      ),
                    ),
                    SizedBox(height: 2.dp),
                    _starRow(d.rating.round(), size: 13.dp),
                    SizedBox(height: 4.dp),
                    Text(
                      '${d.reviewCount} ${'reviews'.tr}',
                      style: textTheme.bodySmall?.copyWith(fontSize: 10.5.sp),
                    ),
                  ],
                ),
                SizedBox(width: 16.dp),
                Expanded(
                  child: Column(
                    children: [5, 4, 3, 2, 1].map((star) {
                      final ratio = (d.ratingBreakdown[star] ?? 0.0).clamp(
                        0.0,
                        1.0,
                      );
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.5.dp),
                        child: Row(
                          children: [
                            Text(
                              '$star',
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 3.dp),
                            baseIcon(
                                  AppAssets.starIcon,
                                  size: 10.dp,
                                  color: colorScheme.secondary,
                                ) ??
                                const SizedBox.shrink(),
                            SizedBox(width: 6.dp),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6.dp),
                                child: LinearProgressIndicator(
                                  value: ratio,
                                  minHeight: 6.dp,
                                  backgroundColor: colorScheme.outlineVariant
                                      .withValues(alpha: 0.35),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isDark
                                        ? colorScheme.secondary
                                        : colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.dp),
          if (d.reviews.isEmpty)
            Text(
              'no_reviews_yet'.tr,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            )
          else
            ...d.reviews.map((rev) => _reviewTile(rev, isDark)),
        ],
      ),
    );
  }

  Widget _reviewTile(ServiceReviewItem rev, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.dp),
      padding: EdgeInsets.all(12.dp),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12.dp),
        border: Border.all(color: _cardBorder(isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              baseImage(
                rev.avatarUrl,
                width: 38.dp,
                height: 38.dp,
                radius: 20.dp,
              ),
              SizedBox(width: 10.dp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            rev.authorName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (rev.isVerified) ...[
                          SizedBox(width: 4.dp),
                          baseIcon(
                                AppAssets.verifyIcon,
                                size: 13.dp,
                                color: AppColor.success,
                              ) ??
                              const SizedBox.shrink(),
                        ],
                      ],
                    ),
                    Text(
                      rev.dateLabel,
                      style: textTheme.bodySmall?.copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
              _starRow(rev.rating, size: 13.dp),
            ],
          ),
          SizedBox(height: 8.dp),
          Text(
            rev.comment,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13.sp,
              height: 1.4,
              color: colorScheme.onSurface,
            ),
          ),
          if (rev.tags.isNotEmpty) ...[
            SizedBox(height: 8.dp),
            Wrap(
              spacing: 6.dp,
              runSpacing: 6.dp,
              children: rev.tags
                  .map(
                    (tag) => Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.dp,
                        vertical: 3.dp,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondary.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12.dp),
                      ),
                      child: Text(
                        tag,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 10.5.sp,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? colorScheme.secondary
                              : colorScheme.primary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStickyBottomBar(ServiceDetailModel d, bool isDark) {
    final cart = controller.cartController;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: _cardBorder(isDark))),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.45 : 0.1),
            blurRadius: 18.dp,
            offset: Offset(0, -6.dp),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.dp, 12.dp, 16.dp, 12.dp),
          child: Obx(() {
            // Access cart.items to subscribe to reactive updates
            final _ = cart.items.length;
            final qty = controller.quantityInCart;
            final price = controller.activePrice;
            final originalPrice = controller.activeOriginalPrice;
            final isHome = controller.selectedOrderType.value == OrderType.home;

            return Row(
              children: [
                // Price column
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHome ? 'home_service'.tr : 'salon_visit'.tr,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          DateTimeUtils.formatCurrency(price),
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w800,
                            color: isDark
                                ? colorScheme.secondary
                                : colorScheme.primary,
                          ),
                        ),
                        if (originalPrice != null && originalPrice > price) ...[
                          SizedBox(width: 6.dp),
                          Text(
                            DateTimeUtils.formatCurrency(originalPrice),
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 12.sp,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                SizedBox(width: 14.dp),
                // Actions
                if (qty > 0) ...[
                  Container(
                    height: AppDimens.buttonHeight,
                    padding: EdgeInsets.symmetric(horizontal: 6.dp),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(
                        alpha: isDark ? 0.35 : 0.08,
                      ),
                      borderRadius: BorderRadius.circular(10.dp),
                      border: Border.all(color: colorScheme.primary),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: controller.decrementFromCart,
                          borderRadius: BorderRadius.circular(6.dp),
                          child: Padding(
                            padding: EdgeInsets.all(6.dp),
                            child: baseIcon(
                              AppAssets.minusIcon,
                              size: 16.dp,
                              color: isDark
                                  ? colorScheme.secondary
                                  : colorScheme.primary,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 6.dp),
                          child: Text(
                            '$qty',
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? colorScheme.secondary
                                  : colorScheme.primary,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: controller.addToCart,
                          borderRadius: BorderRadius.circular(6.dp),
                          child: Padding(
                            padding: EdgeInsets.all(6.dp),
                            child: baseIcon(
                              AppAssets.addIcon,
                              size: 16.dp,
                              color: isDark
                                  ? colorScheme.secondary
                                  : colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.dp),
                  Expanded(
                    child: baseButton(
                      'view_cart'.tr,
                      onTap: () => Get.toNamed(AppRoutes.cart),
                      borderRadius: 8.dp,
                      icon: baseIcon(
                        AppAssets.bagIcon,
                        size: 16.dp,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ] else ...[
                  InkWell(
                    onTap: controller.addToCart,
                    borderRadius: BorderRadius.circular(8.dp),
                    child: Container(
                      height: AppDimens.buttonHeight,
                      padding: EdgeInsets.symmetric(horizontal: 14.dp),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.dp),
                        border: Border.all(
                          color: isDark
                              ? colorScheme.secondary
                              : colorScheme.primary,
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          baseIcon(
                                AppAssets.addIcon,
                                size: 17.dp,
                                color: isDark
                                    ? colorScheme.secondary
                                    : colorScheme.primary,
                              ) ??
                              const SizedBox.shrink(),
                          SizedBox(width: 4.dp),
                          Text(
                            'add_short'.tr,
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? colorScheme.secondary
                                  : colorScheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 8.dp),
                  Expanded(
                    child: baseButton(
                      'book_now'.tr,
                      onTap: controller.bookNow,
                      borderRadius: 8.dp,
                      icon: baseIcon(
                        AppAssets.calendarIcon,
                        size: 16.dp,
                        color: colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _sectionCard({
    required bool isDark,
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      padding: EdgeInsets.all(16.dp),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.dp),
        border: Border.all(color: _cardBorder(isDark)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 12.dp,
            offset: Offset(0, 4.dp),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeaderRow(
            icon: icon,
            title: title,
            isDark: isDark,
            trailing: trailing,
          ),
          SizedBox(height: 12.dp),
          child,
        ],
      ),
    );
  }

  Widget _sectionHeaderRow({
    required IconData icon,
    required String title,
    required bool isDark,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.dp),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(
              alpha: isDark ? 0.45 : 0.09,
            ),
            borderRadius: BorderRadius.circular(8.dp),
          ),
          child: baseIcon(
            icon,
            size: 15.dp,
            color: isDark ? colorScheme.secondary : colorScheme.primary,
          ),
        ),
        SizedBox(width: 8.dp),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _softTag({
    required IconData icon,
    required String label,
    required Color bg,
    required Color fg,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.dp, vertical: 4.dp),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20.dp),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          baseIcon(icon, size: 12.dp, color: fg) ?? const SizedBox.shrink(),
          SizedBox(width: 4.dp),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontSize: 11.sp,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _overlayLabel(String text, Color bg, Color fg) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.dp, vertical: 4.dp),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14.dp),
      ),
      child: Text(
        text,
        style: textTheme.bodySmall?.copyWith(
          fontSize: 10.5.sp,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }

  Widget _starRow(int filledCount, {required double size}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (idx) {
        final filled = idx < filledCount;
        return Padding(
          padding: EdgeInsets.only(right: idx == 4 ? 0 : 2.dp),
          child: baseIcon(
                filled ? AppAssets.starIcon : AppAssets.starOutlineIcon,
                size: size,
                color: filled
                    ? colorScheme.secondary
                    : colorScheme.outlineVariant,
              ) ??
              const SizedBox.shrink(),
        );
      }),
    );
  }

  Widget _dotSeparator() {
    return Container(
      width: 4.dp,
      height: 4.dp,
      margin: EdgeInsets.symmetric(horizontal: 8.dp),
      decoration: BoxDecoration(
        color: colorScheme.outlineVariant,
        shape: BoxShape.circle,
      ),
    );
  }
}
