import 'package:flutter/material.dart';

import 'colors_constant.dart';

class AppGradients {
  static LinearGradient get arcticFrostGradient => LinearGradient(
    colors: [
      AppColors.white,
      AppColors.white70,
      AppColors.primaryLightAccent,
      AppColors.primary,
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
