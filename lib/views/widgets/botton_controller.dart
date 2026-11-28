import 'package:flutter/material.dart';

import '../../utils/app_constants/app_theme_constants.dart';
import '../../utils/app_constants/colors_constant.dart';

class BottonContainer extends StatelessWidget {
  final String body;
  final void Function()? onTap;
  final bool selected;
  final double? paddingHorizontal;
  final double? paddingVertical;
  final double? fontSize;
  final Color? color;
  const BottonContainer(
      {super.key,
      required this.body,
      this.onTap,
      this.selected = true,
      this.paddingHorizontal = 3,
      this.paddingVertical = 1,
      this.fontSize = 16,
      this.color = AppColors.black});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap!();
      },
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: paddingHorizontal!, vertical: paddingVertical!),
        decoration: BoxDecoration(
          image: selected
              ? DecorationImage(
                  image: AssetImage(
                      "images/images_asnan/a73e4065-5ddb-48a0-abdb-07db5334d9e9.jpeg"),
                  fit: BoxFit.cover,
                )
              : null,
          color: selected ? AppColors.white : AppColors.grey,
          border: Border.all(
            color: !selected ? AppColors.successAccent : AppColors.primaryAccent,
            width: 1,
          ),
          borderRadius: AppThemeConstants.borderRadius,
          boxShadow: [
            BoxShadow(
              color: const Color.fromARGB(87, 0, 0, 0),
              spreadRadius: 1,
              blurRadius: 10,
            ),
          ],
        ),
        child: Text(
          body,
          style: TextStyle(fontSize: fontSize, color: color),
        ),
      ),
    );
  }
}
