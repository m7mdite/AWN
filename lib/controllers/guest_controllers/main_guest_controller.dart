import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../views/public_views/home_screen.dart';

abstract class MainGuestController extends GetxController {}

class MainGuestControllerImp extends MainGuestController {
  String titleAppBar = "";

  final List<Map<String, dynamic>> listPage = [
    {"title": "الصفحة الرئيسية", "icon": Icons.home, "page": HomeScreen()},
    {"title": "الطلبات", "icon": Icons.history_edu_sharp},
    {"title": "المنشورات", "icon": Icons.post_add_sharp},
    {"title": "الملف الشخصي", "icon": Icons.account_circle},
  ];
  List<Map<String, dynamic>> get bottomNavItems {
    return listPage
        .map((item) => {"title": item["title"], "icon": item["icon"]})
        .toList();
  }
}
