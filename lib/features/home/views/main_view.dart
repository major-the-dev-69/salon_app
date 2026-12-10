import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../bookings/views/bookings_view.dart';
import '../../offers_loyalty/views/offers_loyalty_view.dart';
import '../../profile/views/profile_view.dart';
import '../../services/views/services_view.dart';
import '../controllers/home_controller.dart';
import 'home_view.dart';

class MainView extends GetView<HomeController> {
  const MainView({super.key});

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      HomeView(),
      ServicesView(),
      BookingsView(),
      OffersLoyaltyView(),
      ProfileView(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentNavIndex.value,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: controller.currentNavIndex.value,
          onDestinationSelected: (idx) =>
              controller.currentNavIndex.value = idx,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: 'home'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.spa_outlined),
              selectedIcon: const Icon(Icons.spa),
              label: 'services'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.calendar_today_outlined),
              selectedIcon: const Icon(Icons.calendar_today),
              label: 'bookings'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.local_offer_outlined),
              selectedIcon: const Icon(Icons.local_offer),
              label: 'offers'.tr,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: 'profile'.tr,
            ),
          ],
        ),
      ),
    );
  }
}
