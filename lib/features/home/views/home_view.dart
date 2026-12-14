import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../components/app_state_widgets.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../../../services/salon_context_service.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../hairstyle_gallery/models/hairstyle_model.dart';
import '../../offers_loyalty/models/package_model.dart';
import '../../salon_detail/models/salon_model.dart';
import '../../services/models/category_model.dart';
import '../../services/models/service_model.dart';
import '../../slot_selection/models/worker_model.dart';
import '../controllers/home_controller.dart';

class HomeView extends BaseView<HomeController> {
  const HomeView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  Color get _deepPrimary =>
      Color.lerp(colorScheme.primary, colorScheme.shadow, 0.45)!;

  Color get _deepestPrimary =>
      Color.lerp(colorScheme.primary, colorScheme.shadow, 0.72)!;

  @override
  Widget buildBody(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(() {
        if (controller.isLoading.value &&
            controller.popularServices.isEmpty &&
            controller is SingleSalonHomeController) {
          return const AppLoadingState();
        }
        if (controller is MultiSalonHomeController) {
          return _buildMultiSalonHome(
            context,
            controller as MultiSalonHomeController,
          );
        }
        return _buildSingleSalonHome(
          context,
          controller as SingleSalonHomeController,
        );
      }),
    );
  }

  Widget _buildSingleSalonHome(
    BuildContext context,
    SingleSalonHomeController c,
  ) {
    final cart = Get.find<CartController>();
    final isDark = theme.brightness == Brightness.dark;

    return RefreshIndicator(
      color: colorScheme.secondary,
      onRefresh: c.loadHome,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: _buildSingleSalonHeader(context, c, cart),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16.dp, 16.dp, 16.dp, 28.dp),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildFilterBar(c, isDark),
                SizedBox(height: 18.dp),
                _buildPromoBanner(c),
                if (c.activeBooking.value != null) ...[
                  SizedBox(height: 16.dp),
                  _buildActiveBookingBanner(c, isDark),
                ],
                if (c.categories.isNotEmpty) ...[
                  SizedBox(height: 22.dp),
                  _buildSectionHeader(
                    title: 'categories'.tr,
                    actionLabel: 'see_all'.tr,
                    onAction: () => Get.toNamed(AppRoutes.services),
                  ),
                  SizedBox(height: 12.dp),
                  _buildCategoriesStrip(c.categories, isDark),
                ],
                if (c.popularServices.isNotEmpty) ...[
                  SizedBox(height: 24.dp),
                  _buildSectionHeader(
                    title: 'popular_services'.tr,
                    actionLabel: 'see_all'.tr,
                    onAction: () => Get.toNamed(AppRoutes.services),
                  ),
                  SizedBox(height: 12.dp),
                  ...c.popularServices.map(
                    (service) => Padding(
                      padding: EdgeInsets.only(bottom: 12.dp),
                      child: _buildServiceCard(service, c, cart, isDark),
                    ),
                  ),
                ],
                if (c.trendingHairstyles.isNotEmpty) ...[
                  SizedBox(height: 14.dp),
                  _buildSectionHeader(
                    title: 'trending_hairstyles'.tr,
                    actionLabel: 'hairstyle_gallery'.tr,
                    onAction: () => Get.toNamed(AppRoutes.gallery),
                  ),
                  SizedBox(height: 12.dp),
                  _buildHairstylesCarousel(c.trendingHairstyles),
                ],
                if (c.topProfessionals.isNotEmpty) ...[
                  SizedBox(height: 24.dp),
                  _buildSectionHeader(
                    title: 'top_professionals'.tr,
                  ),
                  SizedBox(height: 12.dp),
                  _buildProfessionalsStrip(c.topProfessionals, isDark),
                ],
                if (c.packages.isNotEmpty) ...[
                  SizedBox(height: 24.dp),
                  _buildSectionHeader(
                    title: 'featured_packages'.tr,
                    actionLabel: 'offers'.tr,
                    onAction: () => Get.toNamed(AppRoutes.offers),
                  ),
                  SizedBox(height: 12.dp),
                  _buildPackagesList(c.packages),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleSalonHeader(
    BuildContext context,
    SingleSalonHomeController c,
    CartController cart,
  ) {
    final topPadding = MediaQuery.paddingOf(context).top;
    final salon = c.salon.value;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.dp, topPadding + 14.dp, 16.dp, 20.dp),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, _deepPrimary, _deepestPrimary],
          stops: const [0.0, 0.7, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HomeHeaderPatternPainter(
                goldColor: colorScheme.secondary,
                accentColor: colorScheme.tertiary,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(3.dp),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.dp),
                      border: Border.all(
                        color: colorScheme.secondary.withValues(alpha: 0.65),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6.dp),
                      child: baseIcon(AppAssets.appLogo, size: 42.dp) ??
                          const SizedBox.shrink(),
                    ),
                  ),
                  SizedBox(width: 12.dp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          salon?.name ?? 'app_name'.tr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 19.sp,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                        SizedBox(height: 2.dp),
                        Row(
                          children: [
                            baseIcon(
                                  AppAssets.locationIcon,
                                  size: 13.dp,
                                  color: colorScheme.secondary,
                                ) ??
                                const SizedBox.shrink(),
                            SizedBox(width: 4.dp),
                            Expanded(
                              child: Text(
                                salon?.address.isNotEmpty == true
                                    ? salon!.address
                                    : 'Luxury Hair & Beauty Studio',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  fontSize: 12.sp,
                                  color: colorScheme.onPrimary.withValues(
                                    alpha: 0.78,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.dp),
                  Obx(() => _buildCartButton(cart.items.length)),
                ],
              ),
              SizedBox(height: 14.dp),
              Row(
                children: [
                  _buildHeaderBadge(
                    icon: AppAssets.starIcon,
                    label:
                        '${(salon?.rating ?? 4.9).toStringAsFixed(1)} (${salon?.reviewCount ?? 428} ${'reviews'.tr})',
                  ),
                  SizedBox(width: 8.dp),
                  _buildHeaderBadge(
                    icon: AppAssets.clockIcon,
                    label: salon?.timings.isNotEmpty == true
                        ? salon!.timings
                        : 'open_now'.tr,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCartButton(int count) {
    return Material(
      color: _deepestPrimary.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(8.dp),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.cart),
        borderRadius: BorderRadius.circular(8.dp),
        child: Container(
          padding: EdgeInsets.all(10.dp),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.dp),
            border: Border.all(
              color: colorScheme.secondary.withValues(alpha: 0.35),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              baseIcon(
                    AppAssets.bagIcon,
                    size: 20.dp,
                    color: colorScheme.secondary,
                  ) ??
                  const SizedBox.shrink(),
              if (count > 0)
                Positioned(
                  top: -6.dp,
                  right: -6.dp,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 5.dp,
                      vertical: 1.dp,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.error,
                      borderRadius: BorderRadius.circular(6.dp),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onError,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBadge({required IconData icon, required String label}) {
    return Flexible(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.dp, vertical: 6.dp),
        decoration: BoxDecoration(
          color: _deepestPrimary.withValues(alpha: 0.68),
          borderRadius: BorderRadius.circular(6.dp),
          border: Border.all(
            color: colorScheme.secondary.withValues(alpha: 0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            baseIcon(icon, size: 13.dp, color: colorScheme.secondary) ??
                const SizedBox.shrink(),
            SizedBox(width: 5.dp),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 11.sp,
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar(SingleSalonHomeController c, bool isDark) {
    final border = isDark
        ? colorScheme.secondary.withValues(alpha: 0.2)
        : colorScheme.outlineVariant.withValues(alpha: 0.7);

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(4.dp),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8.dp),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                _buildSegmentItem(
                  label: 'women'.tr,
                  icon: AppAssets.crownIcon,
                  selected: c.selectedGender.value == Gender.women,
                  onTap: () => c.setGender(Gender.women),
                ),
                SizedBox(width: 4.dp),
                _buildSegmentItem(
                  label: 'men'.tr,
                  icon: AppAssets.scissorIcon,
                  selected: c.selectedGender.value == Gender.men,
                  onTap: () => c.setGender(Gender.men),
                ),
              ],
            ),
          ),
        ),
        SizedBox(width: 10.dp),
        Expanded(
          child: Container(
            padding: EdgeInsets.all(4.dp),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8.dp),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                _buildSegmentItem(
                  label: 'visit_salon'.tr,
                  icon: AppAssets.shopIcon,
                  selected: c.orderType.value == OrderType.salon,
                  onTap: () => c.setOrderType(OrderType.salon),
                ),
                SizedBox(width: 4.dp),
                _buildSegmentItem(
                  label: 'home_service'.tr,
                  icon: AppAssets.homeIcon,
                  selected: c.orderType.value == OrderType.home,
                  onTap: () => c.setOrderType(OrderType.home),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSegmentItem({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6.dp),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(horizontal: 6.dp, vertical: 8.dp),
          decoration: BoxDecoration(
            color: selected ? colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(6.dp),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              baseIcon(
                    icon,
                    size: 13.dp,
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurfaceVariant,
                  ) ??
                  const SizedBox.shrink(),
              SizedBox(width: 4.dp),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    fontSize: 11.sp,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPromoBanner(SingleSalonHomeController c) {
    final coverUrl = c.salon.value?.cover ??
        'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=1200&q=80';

    return ClipRRect(
      borderRadius: BorderRadius.circular(8.dp),
      child: SizedBox(
        height: 168.dp,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _NetworkPhoto(url: coverUrl),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    _deepPrimary.withValues(alpha: 0.92),
                    colorScheme.primary.withValues(alpha: 0.72),
                    colorScheme.shadow.withValues(alpha: 0.25),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(18.dp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.dp,
                      vertical: 4.dp,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondary.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(4.dp),
                      border: Border.all(
                        color: colorScheme.secondary.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      'special_offer_banner'.tr,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: colorScheme.secondary,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'special_offer_title'.tr,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleLarge?.copyWith(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onPrimary,
                          height: 1.2,
                        ),
                      ),
                      SizedBox(height: 4.dp),
                      Text(
                        'special_offer_subtitle'.tr,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 11.5.sp,
                          color: colorScheme.onPrimary.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                  InkWell(
                    onTap: () => Get.toNamed(AppRoutes.offers),
                    borderRadius: BorderRadius.circular(6.dp),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.dp,
                        vertical: 6.dp,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondary,
                        borderRadius: BorderRadius.circular(6.dp),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'claim_offer'.tr,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSecondary,
                            ),
                          ),
                          SizedBox(width: 4.dp),
                          baseIcon(
                                AppAssets.arrowRightIcon,
                                size: 13.dp,
                                color: colorScheme.onSecondary,
                              ) ??
                              const SizedBox.shrink(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveBookingBanner(SingleSalonHomeController c, bool isDark) {
    final booking = c.activeBooking.value!;
    return Container(
      padding: EdgeInsets.all(14.dp),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(8.dp),
        border: Border.all(
          color: colorScheme.secondary.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.dp),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6.dp),
            ),
            child: baseIcon(
              AppAssets.clockIcon,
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
                  'active_booking'.tr,
                  style: textTheme.titleMedium?.copyWith(fontSize: 14.sp),
                ),
                Text(
                  booking.status.apiValue,
                  style: textTheme.bodySmall?.copyWith(fontSize: 12.sp),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Get.toNamed(
              AppRoutes.tracking,
              arguments: booking.id,
            ),
            child: Text('track'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: textTheme.titleLarge?.copyWith(
            fontSize: 17.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (actionLabel != null && onAction != null)
          InkWell(
            onTap: onAction,
            borderRadius: BorderRadius.circular(6.dp),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 6.dp, vertical: 4.dp),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    actionLabel,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: 3.dp),
                  baseIcon(
                        AppAssets.arrowRightIcon,
                        size: 13.dp,
                        color: colorScheme.primary,
                      ) ??
                      const SizedBox.shrink(),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCategoriesStrip(List<CategoryModel> categories, bool isDark) {
    return SizedBox(
      height: 108.dp,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => SizedBox(width: 12.dp),
        itemBuilder: (context, index) {
          final cat = categories[index];
          return InkWell(
            onTap: () => Get.toNamed(AppRoutes.services, arguments: cat),
            borderRadius: BorderRadius.circular(8.dp),
            child: SizedBox(
              width: 82.dp,
              child: Column(
                children: [
                  Container(
                    height: 70.dp,
                    width: 82.dp,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8.dp),
                      border: Border.all(
                        color: isDark
                            ? colorScheme.secondary.withValues(alpha: 0.3)
                            : colorScheme.outlineVariant,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7.dp),
                      child: _NetworkPhoto(url: cat.icon ?? ''),
                    ),
                  ),
                  SizedBox(height: 6.dp),
                  Text(
                    cat.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceCard(
    ServiceModel service,
    SingleSalonHomeController c,
    CartController cart,
    bool isDark,
  ) {
    final border = isDark
        ? colorScheme.secondary.withValues(alpha: 0.18)
        : colorScheme.outlineVariant.withValues(alpha: 0.7);
    final imageUrl = service.images.isNotEmpty ? service.images.first : '';

    return InkWell(
      onTap: () => Get.toNamed(AppRoutes.serviceDetail, arguments: service),
      borderRadius: BorderRadius.circular(8.dp),
      child: Container(
        padding: EdgeInsets.all(10.dp),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(8.dp),
          border: Border.all(color: border),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: isDark ? 0.25 : 0.05),
              blurRadius: 12.dp,
              offset: Offset(0, 4.dp),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6.dp),
              child: SizedBox(
                width: 92.dp,
                height: 92.dp,
                child: _NetworkPhoto(url: imageUrl),
              ),
            ),
            SizedBox(width: 12.dp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (service.description.isNotEmpty) ...[
                    SizedBox(height: 3.dp),
                    Text(
                      service.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(fontSize: 11.5.sp),
                    ),
                  ],
                  SizedBox(height: 8.dp),
                  Row(
                    children: [
                      baseIcon(
                            AppAssets.clockIcon,
                            size: 13.dp,
                            color: colorScheme.primary,
                          ) ??
                          const SizedBox.shrink(),
                      SizedBox(width: 4.dp),
                      Text(
                        DateTimeUtils.formatDurationMinutes(
                          service.durationMin,
                        ),
                        style: textTheme.bodySmall?.copyWith(fontSize: 11.sp),
                      ),
                      const Spacer(),
                      Text(
                        DateTimeUtils.formatCurrency(
                          service.effectivePrice(c.orderType.value),
                        ),
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 14.5.sp,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                      SizedBox(width: 8.dp),
                      InkWell(
                        onTap: () => cart.addService(service),
                        borderRadius: BorderRadius.circular(6.dp),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.dp,
                            vertical: 6.dp,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(6.dp),
                          ),
                          child: Text(
                            'add_to_cart'.tr,
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHairstylesCarousel(List<HairstyleModel> hairstyles) {
    return SizedBox(
      height: 190.dp,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: hairstyles.length,
        separatorBuilder: (_, _) => SizedBox(width: 12.dp),
        itemBuilder: (context, index) {
          final style = hairstyles[index];
          final imageUrl = style.images.isNotEmpty ? style.images.first : '';
          return InkWell(
            onTap: () => Get.toNamed(AppRoutes.gallery),
            borderRadius: BorderRadius.circular(8.dp),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.dp),
              child: SizedBox(
                width: 146.dp,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _NetworkPhoto(url: imageUrl),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            _deepestPrimary.withValues(alpha: 0.9),
                          ],
                          stops: const [0.45, 1.0],
                        ),
                      ),
                    ),
                    if (style.tags.isNotEmpty)
                      Positioned(
                        top: 8.dp,
                        left: 8.dp,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 7.dp,
                            vertical: 3.dp,
                          ),
                          decoration: BoxDecoration(
                            color: _deepPrimary.withValues(alpha: 0.85),
                            borderRadius: BorderRadius.circular(4.dp),
                            border: Border.all(
                              color: colorScheme.secondary.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Text(
                            style.tags.first,
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.secondary,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 10.dp,
                      right: 10.dp,
                      bottom: 10.dp,
                      child: Text(
                        style.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfessionalsStrip(List<WorkerModel> workers, bool isDark) {
    final border = isDark
        ? colorScheme.secondary.withValues(alpha: 0.2)
        : colorScheme.outlineVariant.withValues(alpha: 0.7);

    return SizedBox(
      height: 150.dp,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: workers.length,
        separatorBuilder: (_, _) => SizedBox(width: 12.dp),
        itemBuilder: (context, index) {
          final w = workers[index];
          return Container(
            width: 138.dp,
            padding: EdgeInsets.all(10.dp),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(8.dp),
              border: Border.all(color: border),
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8.dp),
                      child: SizedBox(
                        width: 58.dp,
                        height: 58.dp,
                        child: _NetworkPhoto(url: w.photo ?? ''),
                      ),
                    ),
                    if (w.isOnline)
                      Positioned(
                        right: 2.dp,
                        bottom: 2.dp,
                        child: Container(
                          width: 10.dp,
                          height: 10.dp,
                          decoration: BoxDecoration(
                            color: colorScheme.tertiary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.cardColor,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 8.dp),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        w.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 12.5.sp,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    if (w.isVerified) ...[
                      SizedBox(width: 3.dp),
                      baseIcon(
                            AppAssets.verifyIcon,
                            size: 13.dp,
                            color: colorScheme.secondary,
                          ) ??
                          const SizedBox.shrink(),
                    ],
                  ],
                ),
                SizedBox(height: 2.dp),
                Text(
                  w.skills.take(2).join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(fontSize: 10.5.sp),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    baseIcon(
                          AppAssets.starIcon,
                          size: 13.dp,
                          color: colorScheme.secondary,
                        ) ??
                        const SizedBox.shrink(),
                    SizedBox(width: 4.dp),
                    Text(
                      w.rating.toStringAsFixed(1),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPackagesList(List<PackageModel> packages) {
    return Column(
      children: packages
          .map(
            (pkg) => Padding(
              padding: EdgeInsets.only(bottom: 10.dp),
              child: InkWell(
                onTap: () => Get.toNamed(AppRoutes.offers),
                borderRadius: BorderRadius.circular(8.dp),
                child: Container(
                  padding: EdgeInsets.all(14.dp),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colorScheme.primary, _deepPrimary],
                    ),
                    borderRadius: BorderRadius.circular(8.dp),
                    border: Border.all(
                      color: colorScheme.secondary.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.dp),
                        decoration: BoxDecoration(
                          color: colorScheme.secondary.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(6.dp),
                        ),
                        child: baseIcon(
                          AppAssets.giftIcon,
                          size: 20.dp,
                          color: colorScheme.secondary,
                        ),
                      ),
                      SizedBox(width: 12.dp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pkg.name,
                              style: textTheme.titleMedium?.copyWith(
                                fontSize: 14.5.sp,
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 2.dp),
                            Text(
                              pkg.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 11.5.sp,
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.78,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 10.dp),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            DateTimeUtils.formatCurrency(pkg.price),
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.secondary,
                            ),
                          ),
                          if (pkg.validity.isNotEmpty)
                            Text(
                              pkg.validity,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 10.sp,
                                color: colorScheme.onPrimary.withValues(
                                  alpha: 0.72,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildMultiSalonHome(
    BuildContext context,
    MultiSalonHomeController c,
  ) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return RefreshIndicator(
      color: colorScheme.secondary,
      onRefresh: c.loadHome,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
              16.dp,
              topPadding + 16.dp,
              16.dp,
              20.dp,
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
                Text(
                  'app_name'.tr,
                  style: textTheme.headlineSmall?.copyWith(
                    color: colorScheme.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 12.dp),
                baseTextField(
                  textController: c.searchController,
                  hint: 'search_salons_hint'.tr,
                  borderRadius: 8.dp,
                  fillColor: theme.cardColor,
                  focusedBorderColor: colorScheme.secondary,
                  onSubmitted: (_) => c.loadHome(),
                  prefixIcon: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12.dp),
                    child: baseIcon(
                      AppAssets.searchIcon,
                      size: 18.dp,
                      color: colorScheme.secondary,
                    ),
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
                _buildSectionHeader(
                  title: 'nearby_salons'.tr,
                  actionLabel: 'salons'.tr,
                  onAction: () => Get.toNamed(AppRoutes.salonList),
                ),
                SizedBox(height: 12.dp),
                ...c.nearbySalons.map(
                  (salon) => Padding(
                    padding: EdgeInsets.only(bottom: 12.dp),
                    child: _buildMultiSalonCard(salon),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMultiSalonCard(SalonModel salon) {
    return InkWell(
      onTap: () {
        Get.find<SalonContextService>().setSalon(salon);
        Get.toNamed(AppRoutes.salonDetail, arguments: salon);
      },
      borderRadius: BorderRadius.circular(8.dp),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(8.dp),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(7.dp),
              ),
              child: SizedBox(
                height: 140.dp,
                width: double.infinity,
                child: _NetworkPhoto(url: salon.cover ?? ''),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12.dp),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          salon.name,
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 2.dp),
                        Text(
                          salon.address,
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      baseIcon(
                            AppAssets.starIcon,
                            size: 15.dp,
                            color: colorScheme.secondary,
                          ) ??
                          const SizedBox.shrink(),
                      SizedBox(width: 4.dp),
                      Text(
                        salon.rating.toStringAsFixed(1),
                        style: textTheme.titleMedium?.copyWith(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NetworkPhoto extends StatelessWidget {
  const _NetworkPhoto({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (url.isEmpty) {
      return Container(
        color: scheme.primary.withValues(alpha: 0.12),
        alignment: Alignment.center,
        child: Image.asset(AppAssets.appLogo, fit: BoxFit.cover),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (_, _) => Shimmer.fromColors(
        baseColor: scheme.primary.withValues(alpha: 0.16),
        highlightColor: scheme.secondary.withValues(alpha: 0.18),
        child: Container(color: scheme.surface),
      ),
      errorWidget: (_, _, _) => Container(
        color: scheme.primary.withValues(alpha: 0.16),
        alignment: Alignment.center,
        child: Image.asset(AppAssets.appLogo, fit: BoxFit.cover),
      ),
    );
  }
}

class _HomeHeaderPatternPainter extends CustomPainter {
  const _HomeHeaderPatternPainter({
    required this.goldColor,
    required this.accentColor,
  });

  final Color goldColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(21);
    final arcPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.15),
      56.dp,
      arcPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.2),
      84.dp,
      arcPaint,
    );

    for (var i = 0; i < 10; i++) {
      final pt = Offset(
        rng.nextDouble() * size.width,
        rng.nextDouble() * size.height,
      );
      final paint = Paint()
        ..color = (i % 3 == 0 ? accentColor : goldColor).withValues(
          alpha: 0.09,
        );
      canvas.drawCircle(pt, (1.5 + rng.nextDouble() * 2.5).dp, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _HomeHeaderPatternPainter oldDelegate) =>
      oldDelegate.goldColor != goldColor ||
      oldDelegate.accentColor != accentColor;
}
