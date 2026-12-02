import 'package:flutter/material.dart';
import 'package:mytooth/utils/app_constants/app_images_constant.dart';

import '../../utils/app_constants/app_shapes.dart';
import '../../utils/app_constants/colors_constant.dart';

class SelectOneOption extends StatelessWidget {
  final void Function()? onTap;
  final bool selectOption;
  final String title;
  const SelectOneOption(
      {super.key,
      
      this.title = "", this.onTap,  this.selectOption=false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(5),
        decoration: BoxDecoration(
          border: selectOption
              ? Border.all(color: AppColors.white, width: 2)
              : Border.all(),
          borderRadius: AppShapes.borderRadius,
          image:selectOption? DecorationImage(
              image: AssetImage(AppImages.authBackground),
              fit: BoxFit.cover,
              colorFilter: ColorFilter.srgbToLinearGamma(),opacity: 0.5
              ):null,
        ),
        child: Row(
          children: [
            Text(title),
            if (selectOption)
              Icon(
                Icons.check_circle,
                color: AppColors.white,
              )
          ],
        ),
      ),
    );
  }
}
