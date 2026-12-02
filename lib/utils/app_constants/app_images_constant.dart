import 'package:get/get.dart';
import '../../controllers/theme_controller.dart'; 
class AppImages {
  AppImages._();

  static AppThemeType get _theme => Get.isRegistered<ThemeController>()
      ? ThemeController.instance.currentTheme
      : AppThemeType.blue;

  static String get authBackground {
    switch (_theme) {
      case AppThemeType.dark:
        return "images/images_asnan/back_dark.png";
      case AppThemeType.pink:
        return "images/images_asnan/back_pink.png";
      case AppThemeType.blue:
        return "images/images_asnan/back_blue.png"; 

    }
  }
  static String toothNumber = "images/images_asnan/tooth_number.png";
  static String toothNumberChild = "images/images_asnan/tooth_number_child.png";
  static String onboarding1 = "images/onboarding/onboarding1.png";
  static String onboarding2 = "images/onboarding/onboarding2.png";
  static String onboarding3 = "images/onboarding/onboarding3.png";
  static String onboarding4 = "images/onboarding/onboarding4.png";

}
