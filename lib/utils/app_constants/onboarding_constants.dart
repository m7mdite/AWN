import 'package:flutter/material.dart';
import 'package:mytooth/utils/app_constants/app_images_constant.dart';

import 'colors_constant.dart';

class OnboardingItem {
  final String image;
  final String title;
  final String description;
  final Color color1;
  final Color color2;

  OnboardingItem({
    required this.image,
    required this.title,
    required this.description,
    required this.color1,
    required this.color2,
  });
}

class OnboardingConstants {
  static List<OnboardingItem> items = [
    OnboardingItem(
      image: AppImages.onboarding1,
      title: "أسنانك في أمان تام",
      description: "بيئة رقمية آمنة تحافظ على خصوصية بياناتك وتوفر لك رعاية متكاملة لأسنانك مع أعلى معايير الأمان",
      color1: AppColors.onboarding1Start,
      color2: AppColors.onboarding1End,
    ),
    OnboardingItem(
      image: AppImages.onboarding2,
      title: "معالجات مجانية بمستوى أكاديمي",
      description: "استشر أفضل أطباء الأسنان في بيئة جامعية متطورة، حيث تتوفر لك المعالجات مجاناً وبجودة أكاديمية عالية",
      color1: AppColors.onboarding2Start,
      color2: AppColors.onboarding2End,
    ),
    OnboardingItem(
      image: AppImages.onboarding3,
      title: "سهولة في التواصل ومرونة في التعامل",
      description: "تواصل مباشر مع المشرفين والطلاب، وادارة طلباتك بسلاسة، وبيئة تفاعلية تتيح لك المتابعة في أي وقت",
      color1: AppColors.onboarding3Start,
      color2: AppColors.onboarding3End,
    ),
    OnboardingItem(
      image: AppImages.onboarding4,
      title: "تصميم أنيق وكفاءة عالية",
      description: "تجربة مستخدم متميزة بلمسات جمالية عصرية، مع ضمان أعلى درجات الكفاءة والدقة الأكاديمية في كل خطوة",
      color1: AppColors.onboarding4Start,
      color2: AppColors.onboarding4End,
    ),
  ];
}