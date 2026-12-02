import 'package:flutter/material.dart';
import 'package:mytooth/utils/app_constants/app_images_constant.dart';

import '../../utils/app_constants/app_shapes.dart';
import '../../utils/app_constants/colors_constant.dart';

class AppButton extends StatelessWidget {
  final String body;
  final void Function()? onTap;
  final bool selected;
  final double? paddingHorizontal;
  final double? paddingVertical;
  final double? fontSize;
  final Color? color;
  final Color? shadowColor ;
  const AppButton(
      {super.key,
      required this.body,
      this.shadowColor,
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
              ? DecorationImage(colorFilter: ColorFilter.linearToSrgbGamma(),
                  image: AssetImage(
                      AppImages.authBackground),
                  fit: BoxFit.cover,
                )
              : null,
          color: selected ? AppColors.white : AppColors.grey,
          border: Border.all(
            color: !selected ? AppColors.successAccent : AppColors.primaryAccent,
            width: 1,
          ),
          borderRadius: AppShapes.borderRadius,
          boxShadow: [
            BoxShadow(
              color:shadowColor?? const Color.fromARGB(87, 0, 0, 0),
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
