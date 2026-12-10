import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  static TextStyle greeting(BuildContext context) => GoogleFonts.merriweather(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: AppColors.primaryDark,
    height: 1.2,
  );

  static TextStyle subtitle(BuildContext context) => GoogleFonts.sourceSerif4(
    fontSize: 15,
    color: AppColors.textMuted,
    height: 1.5,
  );

  static TextStyle sectionTitle(BuildContext context) =>
      GoogleFonts.merriweather(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryDark,
        height: 1.3,
      );

  static TextStyle sectionDesc(BuildContext context) =>
      GoogleFonts.sourceSerif4(
        fontSize: 13,
        color: AppColors.textMuted,
        height: 1.4,
      );

  static TextStyle screenTitle(BuildContext context) =>
      GoogleFonts.merriweather(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryDark,
      );
}
