import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/app_routes.dart';
import '../../../base/base_widget.dart';
import '../../../core/style/color/app_color.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_dimens.dart';
import '../controllers/profile_controller.dart';

class ProfileView extends BaseView<ProfileController> {
  const ProfileView({super.key});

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
        final user = controller.session.currentUser.value;
        final displayName = user?.name.isNotEmpty == true
            ? user!.name
            : 'guest_user'.tr;
        final displayPhone = user?.phone.isNotEmpty == true
            ? '+91 ${user!.phone}'
            : 'member_badge'.tr;
        final photoUrl = (user?.photo?.isNotEmpty == true)
            ? user!.photo!
            : 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=500&q=80';

        return ListView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.only(bottom: 32.dp),
          children: [
            _buildHeader(
              scheme: scheme,
              text: text,
              themeData: themeData,
              deepPrimary: deepPrimary,
              topPadding: topPadding,
              displayName: displayName,
              displayPhone: displayPhone,
              photoUrl: photoUrl,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.dp, 20.dp, 16.dp, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionLabel(text, scheme, 'account_section'.tr),
                  SizedBox(height: 8.dp),
                  _buildGroupedCard(
                    themeData: themeData,
                    scheme: scheme,
                    children: [
                      _buildActionTile(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.locationIcon,
                        title: 'saved_addresses'.tr,
                        subtitle: 'manage_locations_hint'.tr,
                        onTap: () => Get.toNamed(AppRoutes.address),
                      ),
                      const Divider(),
                      _buildActionTile(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.calendarIcon,
                        title: 'my_bookings'.tr,
                        subtitle: 'bookings_history_hint'.tr,
                        onTap: () => Get.toNamed(AppRoutes.bookings),
                      ),
                      const Divider(),
                      _buildActionTile(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.heartIcon,
                        title: 'favorites'.tr,
                        subtitle: 'saved_styles_hint'.tr,
                        onTap: () => Get.toNamed(AppRoutes.favorites),
                      ),
                      const Divider(),
                      _buildActionTile(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.giftIcon,
                        title: 'offers_loyalty'.tr,
                        subtitle: 'offers_loyalty_hint'.tr,
                        onTap: () => Get.toNamed(AppRoutes.offers),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.dp),
                  _buildSectionLabel(text, scheme, 'preferences_section'.tr),
                  SizedBox(height: 8.dp),
                  _buildPreferencesCard(themeData, scheme, text),
                  SizedBox(height: 20.dp),
                  _buildSectionLabel(text, scheme, 'support_section'.tr),
                  SizedBox(height: 8.dp),
                  _buildGroupedCard(
                    themeData: themeData,
                    scheme: scheme,
                    children: [
                      _buildActionTile(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.headphoneIcon,
                        title: 'help_support'.tr,
                        onTap: controller.showHelpSupport,
                      ),
                      const Divider(),
                      ListTile(
                        leading: _buildTileIcon(scheme, AppAssets.infoCircleIcon),
                        title: Text(
                          'app_version_label'.tr,
                          style: text.bodyLarge?.copyWith(
                            fontSize: 14.5.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.dp,
                            vertical: 4.dp,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(12.dp),
                          ),
                          child: Text(
                            'v${controller.appVersion.value}',
                            style: text.bodySmall?.copyWith(
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.dp),
                  baseButton(
                    'logout'.tr,
                    isOutlined: true,
                    borderRadius: 10.dp,
                    onTap: () => _confirmLogout(scheme),
                    icon: baseIcon(
                      AppAssets.logoutIcon,
                      size: 18.dp,
                      color: scheme.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildHeader({
    required ColorScheme scheme,
    required TextTheme text,
    required ThemeData themeData,
    required Color deepPrimary,
    required double topPadding,
    required String displayName,
    required String displayPhone,
    required String photoUrl,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            16.dp,
            topPadding + 18.dp,
            16.dp,
            52.dp,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [scheme.primary, deepPrimary],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24.dp)),
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    padding: EdgeInsets.all(3.dp),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: scheme.secondary.withValues(alpha: 0.85),
                        width: 2,
                      ),
                    ),
                    child: baseImage(
                      photoUrl,
                      width: 66.dp,
                      height: 66.dp,
                      radius: 40.dp,
                    ),
                  ),
                  Positioned(
                    right: 2.dp,
                    bottom: 2.dp,
                    child: Container(
                      width: 18.dp,
                      height: 18.dp,
                      decoration: BoxDecoration(
                        color: AppColor.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: deepPrimary, width: 2),
                      ),
                      alignment: Alignment.center,
                      child: baseIcon(
                        AppAssets.tickCircleIcon,
                        size: 11.dp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(width: 14.dp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.headlineSmall?.copyWith(
                        fontSize: 21.sp,
                        fontWeight: FontWeight.w700,
                        color: scheme.onPrimary,
                      ),
                    ),
                    SizedBox(height: 3.dp),
                    Text(
                      displayPhone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        fontSize: 13.sp,
                        color: scheme.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 8.dp),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 9.dp,
                        vertical: 4.dp,
                      ),
                      decoration: BoxDecoration(
                        color: deepPrimary.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20.dp),
                        border: Border.all(
                          color: scheme.secondary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          baseIcon(
                                AppAssets.crownIcon,
                                size: 12.dp,
                                color: scheme.secondary,
                              ) ??
                              const SizedBox.shrink(),
                          SizedBox(width: 5.dp),
                          Flexible(
                            child: Text(
                              'member_badge'.tr,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall?.copyWith(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                                color: scheme.onPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Overlapping Quick Actions Strip
        Positioned(
          left: 16.dp,
          right: 16.dp,
          bottom: -26.dp,
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 12.dp, horizontal: 8.dp),
            decoration: BoxDecoration(
              color: themeData.cardColor,
              borderRadius: BorderRadius.circular(16.dp),
              border: Border.all(
                color: scheme.outlineVariant.withValues(alpha: 0.65),
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.12),
                  blurRadius: 16.dp,
                  offset: Offset(0, 6.dp),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _quickActionItem(
                    scheme: scheme,
                    text: text,
                    icon: AppAssets.calendarIcon,
                    label: 'bookings'.tr,
                    onTap: () => Get.toNamed(AppRoutes.bookings),
                  ),
                ),
                _verticalDivider(scheme),
                Expanded(
                  child: _quickActionItem(
                    scheme: scheme,
                    text: text,
                    icon: AppAssets.heartIcon,
                    label: 'favorites'.tr,
                    onTap: () => Get.toNamed(AppRoutes.favorites),
                  ),
                ),
                _verticalDivider(scheme),
                Expanded(
                  child: _quickActionItem(
                    scheme: scheme,
                    text: text,
                    icon: AppAssets.discountIcon,
                    label: 'offers'.tr,
                    onTap: () => Get.toNamed(AppRoutes.offers),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider(ColorScheme scheme) {
    return Container(
      width: 1,
      height: 30.dp,
      color: scheme.outlineVariant.withValues(alpha: 0.6),
    );
  }

  Widget _quickActionItem({
    required ColorScheme scheme,
    required TextTheme text,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.dp),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 2.dp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            baseIcon(icon, size: 19.dp, color: scheme.primary) ??
                const SizedBox.shrink(),
            SizedBox(height: 4.dp),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(
                fontSize: 11.5.sp,
                fontWeight: FontWeight.w700,
                color: scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(
    TextTheme text,
    ColorScheme scheme,
    String label,
  ) {
    return Padding(
      padding: EdgeInsets.only(left: 4.dp, top: 18.dp),
      child: Text(
        label.toUpperCase(),
        style: text.bodySmall?.copyWith(
          fontSize: 11.5.sp,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildGroupedCard({
    required ThemeData themeData,
    required ColorScheme scheme,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: themeData.cardColor,
        borderRadius: BorderRadius.circular(16.dp),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.06),
            blurRadius: 12.dp,
            offset: Offset(0, 4.dp),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _buildPreferencesCard(
    ThemeData themeData,
    ColorScheme scheme,
    TextTheme text,
  ) {
    final activeLang = controller.currentLocaleCode.value;
    final activeTheme = controller.themeService.currentThemeMode.value;

    return _buildGroupedCard(
      themeData: themeData,
      scheme: scheme,
      children: [
        // Language Selector
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.dp, vertical: 12.dp),
          child: Row(
            children: [
              _buildTileIcon(scheme, AppAssets.globalIcon),
              SizedBox(width: 14.dp),
              Expanded(
                child: Text(
                  'language'.tr,
                  style: text.bodyLarge?.copyWith(
                    fontSize: 14.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.all(3.dp),
                decoration: BoxDecoration(
                  color: themeData.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(10.dp),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _langChip(
                      scheme: scheme,
                      text: text,
                      label: 'EN',
                      selected: activeLang == 'en',
                      onTap: () =>
                          controller.setLocale(const Locale('en', 'US')),
                    ),
                    _langChip(
                      scheme: scheme,
                      text: text,
                      label: 'हिंदी',
                      selected: activeLang == 'hi',
                      onTap: () =>
                          controller.setLocale(const Locale('hi', 'IN')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        // Theme Mode Selector
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.dp, vertical: 12.dp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _buildTileIcon(scheme, AppAssets.moonIcon),
                  SizedBox(width: 14.dp),
                  Text(
                    'theme'.tr,
                    style: text.bodyLarge?.copyWith(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.dp),
              Container(
                padding: EdgeInsets.all(4.dp),
                decoration: BoxDecoration(
                  color: themeData.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(12.dp),
                  border: Border.all(
                    color: scheme.outlineVariant.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _themeOption(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.monitorIcon,
                        label: 'system_mode'.tr,
                        selected: activeTheme == ThemeMode.system,
                        onTap: () => controller.setTheme(ThemeMode.system),
                      ),
                    ),
                    SizedBox(width: 4.dp),
                    Expanded(
                      child: _themeOption(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.sunIcon,
                        label: 'light_mode'.tr,
                        selected: activeTheme == ThemeMode.light,
                        onTap: () => controller.setTheme(ThemeMode.light),
                      ),
                    ),
                    SizedBox(width: 4.dp),
                    Expanded(
                      child: _themeOption(
                        scheme: scheme,
                        text: text,
                        icon: AppAssets.moonIcon,
                        label: 'dark_mode'.tr,
                        selected: activeTheme == ThemeMode.dark,
                        onTap: () => controller.setTheme(ThemeMode.dark),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        // Notifications Switch
        ListTile(
          leading: _buildTileIcon(scheme, AppAssets.notificationIcon),
          title: Text(
            'notifications_pref'.tr,
            style: text.bodyLarge?.copyWith(
              fontSize: 14.5.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: Switch.adaptive(
            value: controller.notificationsEnabled.value,
            activeTrackColor: scheme.primary,
            onChanged: controller.toggleNotifications,
          ),
        ),
      ],
    );
  }

  Widget _langChip({
    required ColorScheme scheme,
    required TextTheme text,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8.dp),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 12.dp, vertical: 6.dp),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8.dp),
        ),
        child: Text(
          label,
          style: text.bodySmall?.copyWith(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _themeOption({
    required ColorScheme scheme,
    required TextTheme text,
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final fg = selected ? scheme.onPrimary : scheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9.dp),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: 8.dp, horizontal: 6.dp),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(9.dp),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            baseIcon(
                  icon,
                  size: 14.dp,
                  color: selected ? scheme.secondary : fg,
                ) ??
                const SizedBox.shrink(),
            SizedBox(width: 4.dp),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(
                  fontSize: 11.5.sp,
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

  Widget _buildTileIcon(ColorScheme scheme, IconData icon) {
    return Container(
      padding: EdgeInsets.all(8.dp),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10.dp),
      ),
      child: baseIcon(icon, size: 18.dp, color: scheme.onPrimaryContainer),
    );
  }

  Widget _buildActionTile({
    required ColorScheme scheme,
    required TextTheme text,
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: _buildTileIcon(scheme, icon),
      title: Text(
        title,
        style: text.bodyLarge?.copyWith(
          fontSize: 14.5.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(fontSize: 11.5.sp),
            )
          : null,
      trailing: baseIcon(
        AppAssets.arrowRightIcon,
        size: 16.dp,
        color: scheme.onSurfaceVariant,
      ),
      onTap: onTap,
    );
  }

  void _confirmLogout(ColorScheme scheme) {
    Get.defaultDialog(
      title: 'logout_confirm_title'.tr,
      middleText: 'logout_confirm_msg'.tr,
      textCancel: 'cancel'.tr,
      textConfirm: 'logout'.tr,
      buttonColor: scheme.primary,
      confirmTextColor: scheme.onPrimary,
      cancelTextColor: scheme.primary,
      onConfirm: () {
        Get.back();
        controller.logout();
      },
    );
  }
}
