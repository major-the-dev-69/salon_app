import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../base/base_widget.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../../bookings/views/bookings_view.dart';
import '../../offers_loyalty/views/offers_loyalty_view.dart';
import '../../profile/views/profile_view.dart';
import '../../services/views/services_view.dart';
import '../controllers/home_controller.dart';
import 'home_view.dart';

class MainView extends BaseView<HomeController> {
  const MainView({super.key});

  @override
  bool get showAppBar => false;

  @override
  bool get useSafeArea => false;

  static const _pages = <Widget>[
    HomeView(),
    ServicesView(),
    BookingsView(),
    OffersLoyaltyView(),
    ProfileView(),
  ];

  @override
  Widget buildBody(BuildContext context) {
    return PageView(
      controller: controller.pageController,
      onPageChanged: controller.onPageChanged,
      physics: const BouncingScrollPhysics(),
      children: _pages,
    );
  }

  @override
  Widget? get bottomNavigationBar {
    final items = <({IconData icon, IconData selectedIcon, String label})>[
      (
        icon: AppAssets.homeOutlineIcon,
        selectedIcon: AppAssets.homeIcon,
        label: 'home'.tr,
      ),
      (
        icon: AppAssets.scissorOutlineIcon,
        selectedIcon: AppAssets.scissorIcon,
        label: 'services'.tr,
      ),
      (
        icon: AppAssets.calendarOutlineIcon,
        selectedIcon: AppAssets.calendarIcon,
        label: 'bookings'.tr,
      ),
      (
        icon: AppAssets.giftOutlineIcon,
        selectedIcon: AppAssets.giftIcon,
        label: 'offers'.tr,
      ),
      (
        icon: AppAssets.userOutlineIcon,
        selectedIcon: AppAssets.userIcon,
        label: 'profile'.tr,
      ),
    ];

    return Obx(() {
      final selectedIndex = controller.currentNavIndex.value;
      final isDark = theme.brightness == Brightness.dark;
      final borderColor = isDark
          ? colorScheme.secondary.withValues(alpha: 0.18)
          : colorScheme.outlineVariant.withValues(alpha: 0.6);

      return Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(top: BorderSide(color: borderColor, width: 1.0)),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 16.dp,
              offset: Offset(0, -4.dp),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 66.dp,
            child: Stack(
              children: [
                AnimatedAlign(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment(
                    -1.0 + (2.0 * selectedIndex / (items.length - 1)),
                    -1.0,
                  ),
                  child: FractionallySizedBox(
                    widthFactor: 1 / items.length,
                    child: Center(
                      child: Container(
                        width: 32.dp,
                        height: 3.dp,
                        decoration: BoxDecoration(
                          color: colorScheme.secondary,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(4.dp),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = selectedIndex == index;
                    return Expanded(
                      child: _NavBarItem(
                        iconWidget:
                            baseIcon(
                              isSelected ? item.selectedIcon : item.icon,
                              size: isSelected ? 22.dp : 20.dp,
                              color: isSelected
                                  ? colorScheme.primary
                                  : colorScheme.onSurfaceVariant,
                            ) ??
                            const SizedBox.shrink(),
                        label: item.label,
                        isSelected: isSelected,
                        selectedBg: colorScheme.primary.withValues(alpha: 0.1),
                        labelColor: isSelected
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant,
                        textStyle: textTheme.bodySmall,
                        onTap: () => controller.onNavTap(index),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}

class _NavBarItem extends StatelessWidget {
  const _NavBarItem({
    required this.iconWidget,
    required this.label,
    required this.isSelected,
    required this.selectedBg,
    required this.labelColor,
    required this.textStyle,
    required this.onTap,
  });

  final Widget iconWidget;
  final String label;
  final bool isSelected;
  final Color selectedBg;
  final Color labelColor;
  final TextStyle? textStyle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      splashColor: selectedBg,
      highlightColor: Colors.transparent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOutCubic,
            padding: EdgeInsets.symmetric(
              horizontal: isSelected ? 14.dp : 8.dp,
              vertical: 5.dp,
            ),
            decoration: BoxDecoration(
              color: isSelected ? selectedBg : Colors.transparent,
              borderRadius: BorderRadius.circular(8.dp),
            ),
            child: AnimatedScale(
              scale: isSelected ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: KeyedSubtree(
                  key: ValueKey(isSelected),
                  child: iconWidget,
                ),
              ),
            ),
          ),
          SizedBox(height: 3.dp),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: (textStyle ?? const TextStyle()).copyWith(
              fontSize: isSelected ? 11.sp : 10.5.sp,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: labelColor,
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
