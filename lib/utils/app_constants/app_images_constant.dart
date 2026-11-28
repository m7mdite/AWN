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


}
