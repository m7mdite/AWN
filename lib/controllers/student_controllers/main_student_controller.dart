import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../views/public_views/home_screen.dart';
import '../../views/public_views/posts/feed_screen.dart';
import '../../views/public_views/settings/setting_screen.dart';
import '../../views/student_views/student_requests_screen.dart';
import 'verification_gate_controller.dart';

abstract class MainStudentController extends GetxController {}

class MainStudentControllerImp extends MainStudentController {
  String titleAppBar = "";
  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      VerificationGate.instance.checkOnHome();
    });
  }
 

  PageController pageController = PageController(initialPage: 0);
  final List<Map<String, dynamic>> listPage = [
    {"title": "الصفحة الرئيسية", "icon": Icons.home, "page": HomeScreen()},
    {
      "title": "الطلبات",
      "icon": Icons.history_edu_sharp,
      "page": StudentRequestsScreen(),
    },
    {"title": "المنشورات", "icon": Icons.post_add_sharp, "page": FeedScreen()},
    {
      "title": "الملف الشخصي",
      "icon": Icons.account_circle,
      "page": SettingScreen(),
    },
  ];

  int selectedPage = 0;

  List<Map<String, dynamic>> get bottomNavItems {
    return listPage
        .map((item) => {"title": item["title"], "icon": item["icon"]})
        .toList();
  }

  void toPage(int index) {
    titleAppBar = listPage[index]["title"];

    pageController.animateToPage(
      index,
      curve: Curves.easeIn,
      duration: const Duration(milliseconds: 100),
    );
  }

  dynamic getPage() {
    return listPage[selectedPage];
  }

  void onPageChanged(int index) {
    selectedPage = index;
    update();
  }
}
