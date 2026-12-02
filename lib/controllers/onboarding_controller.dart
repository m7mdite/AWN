import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../app_route.dart';
import '../services/local_storge/local_user_storage.dart';

class OnboardingController extends GetxController {
  late PageController pageController;
  RxInt currentPage = 0.obs;

  @override
  void onInit() {
    pageController = PageController(viewportFraction: 0.9);
    super.onInit();
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }

  void goToPage(int index) {
    currentPage.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }
  Future<void> _finish() async {
    await Get.find<LocalUserStorage>().saveSeenOnboarding();
    Get.offAllNamed(AppRoute.auth);
  }

  void nextPage() {
    if (currentPage.value < 3) {
      goToPage(currentPage.value + 1);
    } else {
      _finish();
    }
  }

  void skip() {
    _finish();
  }
}