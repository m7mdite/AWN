import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/theme_controller.dart';

class ThemeSwitcherWidget extends StatelessWidget {
  const ThemeSwitcherWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (controller) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _colorCircle(controller, AppThemeType.blue, Colors.blue),
            _colorCircle(controller, AppThemeType.dark, const Color(0xFF121212)),
            _colorCircle(controller, AppThemeType.pink, Colors.pink),
          ],
        );
      },
    );
  }

  Widget _colorCircle(ThemeController controller, AppThemeType type, Color color) {
    final bool selected = controller.currentTheme == type;
    return GestureDetector(
      onTap: () => controller.changeTheme(type),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.white : Colors.transparent,
            width: 3,
          ),
        ),
        child: selected
            ? const Icon(Icons.check, color: Colors.white, size: 18)
            : null,
      ),
    );
  }
}

