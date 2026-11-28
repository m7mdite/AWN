import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/app_constants/app_images_constant.dart';
import '../../utils/app_constants/app_theme_constants.dart';
import '../../utils/app_constants/colors_constant.dart';

void showsnack({String? title, String? message}) {
  Get.showSnackbar(
    GetSnackBar(
      snackPosition: SnackPosition.TOP,
      duration: Duration(seconds: 3),
      backgroundColor: AppColors.transparent,
      padding: EdgeInsets.zero,
      margin: EdgeInsets.all(10),
      borderRadius: 16,
      messageText: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(AppImages.authBackground),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.linearToSrgbGamma(),
          ),
          borderRadius: AppThemeConstants.borderRadius,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title ?? " عنوان التنبيه",
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 5),
              Text(
                message ?? " هذه هي رسالة التنبيه التي تظهر على الصورة.",
                style: TextStyle(color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
