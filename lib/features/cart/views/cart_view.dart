import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../core/config/app_enums.dart';
import '../../../core/style/color/app_color.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../../core/utils/date_time_utils.dart';
import '../controllers/cart_controller.dart';
import '../models/cart_model.dart';

class CartView extends BaseView<CartController> {
  const CartView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  Color get _deepPrimary =>
      Color.lerp(colorScheme.primary, colorScheme.shadow, 0.42)!;

  Color get _cardBorder => colorScheme.outlineVariant.withValues(alpha: 0.6);

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: theme.cardColor,
    borderRadius: BorderRadius.circular(16.dp),
    border: Border.all(color: _cardBorder),
    boxShadow: [
      BoxShadow(
        color: colorScheme.shadow.withValues(alpha: 0.08),
        blurRadius: 12.dp,
        offset: Offset(0, 4.dp),
      ),
    ],
  );

  @override
  Widget buildBody(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Obx(() {
        final isEmpty = controller.items.isEmpty;

        return Column(
          children: [
            _buildHeader(topPadding, isEmpty),
            Expanded(
              child: isEmpty
                  ? _buildEmptyState()
                  : Stack(
                      children: [
                        ListView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            16.dp,
                            16.dp,
                            16.dp,
                            120.dp,
                          ),
                          children: [
                            _buildOrderTypeCard(),
                            SizedBox(height: 16.dp),
                            _buildItemsCard(),
                            SizedBox(height: 16.dp),
                            _buildCouponCard(),
                            SizedBox(height: 16.dp),
                            _buildBillSummaryCard(),
                            SizedBox(height: 14.dp),
                            _buildSafetyStrip(),
                          ],
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: _buildStickyCheckoutBar(),
                        ),
                      ],
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader(double topPadding, bool isEmpty) {
    final count = controller.totalCount;
    final countLabel = count == 1 ? 'item_label'.tr : 'items_label'.tr;
    final totalDuration = controller.totalDurationMin;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16.dp, topPadding + 10.dp, 16.dp, 16.dp),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, _deepPrimary],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18.dp)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.18),
            blurRadius: 14.dp,
            offset: Offset(0, 4.dp),
          ),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: _deepPrimary.withValues(alpha: 0.65),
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
                    color: colorScheme.secondary.withValues(alpha: 0.35),
                  ),
                ),
                alignment: Alignment.center,
                child: baseIcon(
                  AppAssets.arrowLeftIcon,
                  size: 18.dp,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ),
          SizedBox(width: 12.dp),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'cart'.tr,
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onPrimary,
                  ),
                ),
                if (!isEmpty)
                  Text(
                    '$count $countLabel • ${DateTimeUtils.formatDurationMinutes(totalDuration)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      color: colorScheme.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
          if (!isEmpty)
            InkWell(
              onTap: _confirmClearCart,
              borderRadius: BorderRadius.circular(10.dp),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 10.dp,
                  vertical: 7.dp,
                ),
                decoration: BoxDecoration(
                  color: _deepPrimary.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(10.dp),
                  border: Border.all(
                    color: colorScheme.secondary.withValues(alpha: 0.32),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    baseIcon(
                          AppAssets.trashIcon,
                          size: 14.dp,
                          color: colorScheme.secondary,
                        ) ??
                        const SizedBox.shrink(),
                    SizedBox(width: 5.dp),
                    Text(
                      'clear_cart'.tr,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onPrimary,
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

  void _confirmClearCart() {
    Get.defaultDialog(
      title: 'clear_cart_title'.tr,
      middleText: 'clear_cart_confirm'.tr,
      textCancel: 'cancel'.tr,
      textConfirm: 'clear'.tr,
      buttonColor: colorScheme.primary,
      confirmTextColor: colorScheme.onPrimary,
      cancelTextColor: colorScheme.primary,
      onConfirm: () {
        controller.clearCart();
        Get.back();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.dp),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 24.dp, vertical: 34.dp),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(20.dp),
            border: Border.all(color: _cardBorder),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.08),
                blurRadius: 16.dp,
                offset: Offset(0, 6.dp),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 84.dp,
                height: 84.dp,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primaryContainer.withValues(alpha: 0.7),
                      colorScheme.secondaryContainer.withValues(alpha: 0.7),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: baseIcon(
                  AppAssets.bagIcon,
                  size: 38.dp,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
              SizedBox(height: 18.dp),
              Text(
                'cart_empty_title'.tr,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.dp),
              Text(
                'cart_empty_subtitle'.tr,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5.sp,
                  height: 1.4,
                ),
              ),
              SizedBox(height: 24.dp),
              baseButton(
                'explore_services'.tr,
                onTap: () => Get.back(),
                borderRadius: 10.dp,
                icon: baseIcon(
                  AppAssets.scissorIcon,
                  size: 17.dp,
                  color: colorScheme.onPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderTypeCard() {
    final isHome = controller.orderType.value == OrderType.home;

    return Container(
      padding: EdgeInsets.all(14.dp),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(4.dp),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: BorderRadius.circular(12.dp),
              border: Border.all(color: _cardBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _modeTab(
                    label: 'visit_salon'.tr,
                    icon: AppAssets.shopIcon,
                    selected: !isHome,
                    onTap: () => controller.setOrderType(OrderType.salon),
                  ),
                ),
                SizedBox(width: 4.dp),
                Expanded(
                  child: _modeTab(
                    label: 'home_service'.tr,
                    icon: AppAssets.homeIcon,
                    selected: isHome,
                    onTap: () => controller.setOrderType(OrderType.home),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.dp),
          Row(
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
                  isHome ? 'home_travel_note'.tr : 'salon_visit_note'.tr,
                  style: textTheme.bodySmall?.copyWith(fontSize: 11.5.sp),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modeTab({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final fg = selected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9.dp),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(vertical: 10.dp, horizontal: 8.dp),
        decoration: BoxDecoration(
          color: selected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9.dp),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colorScheme.primary.withValues(alpha: 0.25),
                    blurRadius: 8.dp,
                    offset: Offset(0, 2.dp),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            baseIcon(
                  icon,
                  size: 16.dp,
                  color: selected ? colorScheme.secondary : fg,
                ) ??
                const SizedBox.shrink(),
            SizedBox(width: 6.dp),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12.5.sp,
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

  Widget _buildItemsCard() {
    return Container(
      padding: EdgeInsets.all(14.dp),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: AppAssets.scissorIcon,
            title: 'selected_services'.tr,
            trailing: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.dp, vertical: 3.dp),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12.dp),
              ),
              child: Text(
                '${controller.totalCount}',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ),
          ),
          SizedBox(height: 12.dp),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.items.length,
            separatorBuilder: (_, _) => Padding(
              padding: EdgeInsets.symmetric(vertical: 10.dp),
              child: Divider(height: 1, color: _cardBorder),
            ),
            itemBuilder: (_, index) => _cartItemTile(controller.items[index]),
          ),
          SizedBox(height: 12.dp),
          InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(10.dp),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 10.dp),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(10.dp),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  baseIcon(
                        AppAssets.addIcon,
                        size: 16.dp,
                        color: colorScheme.onPrimaryContainer,
                      ) ??
                      const SizedBox.shrink(),
                  SizedBox(width: 6.dp),
                  Text(
                    'add_more_services'.tr,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onPrimaryContainer,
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

  Widget _cartItemTile(CartItemModel item) {
    final s = item.service;
    final unitPrice = s.effectivePrice(controller.orderType.value);
    final lineTotal = unitPrice * item.quantity;
    final imageUrl = s.images.isNotEmpty ? s.images.first : '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => Get.toNamed(AppRoutes.serviceDetail, arguments: s),
          child: baseImage(
            imageUrl,
            width: 72.dp,
            height: 72.dp,
            radius: 10.dp,
          ),
        ),
        SizedBox(width: 12.dp),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => Get.toNamed(AppRoutes.serviceDetail, arguments: s),
                child: Text(
                  s.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
              ),
              SizedBox(height: 4.dp),
              Row(
                children: [
                  baseIcon(
                        AppAssets.clockIcon,
                        size: 12.dp,
                        color: colorScheme.onSurfaceVariant,
                      ) ??
                      const SizedBox.shrink(),
                  SizedBox(width: 4.dp),
                  Text(
                    DateTimeUtils.formatDurationMinutes(s.durationMin),
                    style: textTheme.bodySmall?.copyWith(fontSize: 11.5.sp),
                  ),
                  SizedBox(width: 8.dp),
                  Flexible(
                    child: Text(
                      DateTimeUtils.formatCurrency(unitPrice),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11.5.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.dp),
              Row(
                children: [
                  Text(
                    DateTimeUtils.formatCurrency(lineTotal),
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.dp,
                      vertical: 3.dp,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(
                        alpha: 0.45,
                      ),
                      borderRadius: BorderRadius.circular(8.dp),
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: () => controller.removeService(s.id),
                          borderRadius: BorderRadius.circular(6.dp),
                          child: Padding(
                            padding: EdgeInsets.all(4.dp),
                            child: baseIcon(
                              item.quantity == 1
                                  ? AppAssets.trashIcon
                                  : AppAssets.minusIcon,
                              size: 15.dp,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.dp),
                          child: Text(
                            '${item.quantity}',
                            style: textTheme.titleMedium?.copyWith(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w800,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => controller.addService(s),
                          borderRadius: BorderRadius.circular(6.dp),
                          child: Padding(
                            padding: EdgeInsets.all(4.dp),
                            child: baseIcon(
                              AppAssets.addIcon,
                              size: 15.dp,
                              color: colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCouponCard() {
    final applied = controller.couponCode.value;

    return Container(
      padding: EdgeInsets.all(14.dp),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            icon: AppAssets.discountIcon,
            title: 'apply_coupon'.tr,
            trailing: InkWell(
              onTap: () => Get.toNamed(AppRoutes.offers),
              borderRadius: BorderRadius.circular(8.dp),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'browse_offers'.tr,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.primary,
                    ),
                  ),
                  SizedBox(width: 2.dp),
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
          SizedBox(height: 12.dp),
          if (applied != null && applied.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.dp, vertical: 10.dp),
              decoration: BoxDecoration(
                color: AppColor.success.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10.dp),
                border: Border.all(
                  color: AppColor.success.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  baseIcon(
                        AppAssets.tickCircleIcon,
                        size: 18.dp,
                        color: AppColor.success,
                      ) ??
                      const SizedBox.shrink(),
                  SizedBox(width: 8.dp),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          applied,
                          style: textTheme.titleMedium?.copyWith(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColor.success,
                            letterSpacing: 0.6,
                          ),
                        ),
                        Text(
                          'coupon_applied'.tr,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11.sp,
                            color: AppColor.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: controller.removeCoupon,
                    borderRadius: BorderRadius.circular(20.dp),
                    child: Padding(
                      padding: EdgeInsets.all(4.dp),
                      child: baseIcon(
                        AppAssets.closeCircleIcon,
                        size: 20.dp,
                        color: AppColor.success,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: baseTextField(
                    textController: controller.couponController,
                    hint: 'coupon_hint'.tr,
                    borderRadius: 10.dp,
                    fillColor: theme.scaffoldBackgroundColor,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.dp,
                      vertical: 12.dp,
                    ),
                    prefixIcon: Padding(
                      padding: EdgeInsets.all(12.dp),
                      child: baseIcon(
                        AppAssets.giftIcon,
                        size: 18.dp,
                        color: colorScheme.primary,
                      ),
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => controller.applyCoupon(),
                  ),
                ),
                SizedBox(width: 10.dp),
                InkWell(
                  onTap: controller.applyCoupon,
                  borderRadius: BorderRadius.circular(10.dp),
                  child: Container(
                    height: 46.dp,
                    padding: EdgeInsets.symmetric(horizontal: 18.dp),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(10.dp),
                    ),
                    child: Text(
                      'apply'.tr,
                      style: textTheme.titleMedium?.copyWith(
                        fontSize: 13.5.sp,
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
    );
  }

  Widget _buildBillSummaryCard() {
    final isHome = controller.orderType.value == OrderType.home;
    final hasDiscount = controller.discount.value > 0;

    return Container(
      padding: EdgeInsets.all(16.dp),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(icon: AppAssets.sparkleIcon, title: 'bill_summary'.tr),
          SizedBox(height: 12.dp),
          _billRow(
            label: 'subtotal'.tr,
            value: DateTimeUtils.formatCurrency(controller.subtotal.value),
          ),
          _billRow(
            label: 'travel_fee'.tr,
            value: isHome
                ? DateTimeUtils.formatCurrency(controller.travelFee.value)
                : 'free_label'.tr,
            valueColor: isHome ? null : AppColor.success,
          ),
          _billRow(
            label: 'taxes_gst'.tr,
            value: DateTimeUtils.formatCurrency(controller.tax.value),
          ),
          if (hasDiscount)
            _billRow(
              label: 'discount'.tr,
              value:
                  '- ${DateTimeUtils.formatCurrency(controller.discount.value)}',
              valueColor: AppColor.success,
            ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.dp),
            child: Divider(height: 1, color: _cardBorder),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'total_payable'.tr,
                style: textTheme.titleMedium?.copyWith(
                  fontSize: 15.5.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                DateTimeUtils.formatCurrency(controller.total.value),
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _billRow({
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.dp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: textTheme.bodyMedium?.copyWith(fontSize: 13.sp),
            ),
          ),
          SizedBox(width: 12.dp),
          Text(
            value,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSafetyStrip() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.dp, vertical: 10.dp),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12.dp),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        children: [
          baseIcon(
                AppAssets.shieldTickIcon,
                size: 18.dp,
                color: AppColor.success,
              ) ??
              const SizedBox.shrink(),
          SizedBox(width: 8.dp),
          Expanded(
            child: Text(
              'safe_booking_note'.tr,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyCheckoutBar() {
    final isHome = controller.orderType.value == OrderType.home;
    final ctaLabel = isHome ? 'proceed_to_address'.tr : 'proceed_to_slot'.tr;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: _cardBorder)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.14),
            blurRadius: 18.dp,
            offset: Offset(0, -6.dp),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.dp, 12.dp, 16.dp, 12.dp),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'total_payable'.tr,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    DateTimeUtils.formatCurrency(controller.total.value),
                    style: textTheme.titleLarge?.copyWith(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
              SizedBox(width: 16.dp),
              Expanded(
                child: baseButton(
                  ctaLabel,
                  onTap: controller.proceedToCheckout,
                  borderRadius: 10.dp,
                  icon: baseIcon(
                    isHome ? AppAssets.locationIcon : AppAssets.calendarIcon,
                    size: 16.dp,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader({
    required IconData icon,
    required String title,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6.dp),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(8.dp),
          ),
          child: baseIcon(
            icon,
            size: 15.dp,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
        SizedBox(width: 8.dp),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge?.copyWith(
              fontSize: 15.5.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}
