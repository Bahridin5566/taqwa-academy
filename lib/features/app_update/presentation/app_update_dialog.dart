import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taqwa_academy/core/theme/app_palette.dart';
import 'package:taqwa_academy/features/app_update/domain/app_update_check_result.dart';

Future<bool?> showAppUpdateDialog(
  BuildContext context, {
  required AppUpdateCheckResult result,
}) {
  final l10n = AppLocalizations.of(context)!;
  final force = result.kind == AppUpdateKind.force;

  return showDialog<bool>(
    context: context,
    barrierDismissible: !force,
    builder: (context) {
      final palette = context.palette;
      return AlertDialog(
        backgroundColor: palette.surface,
        title: Text(
          force ? l10n.updateRequiredTitle : l10n.updateAvailableTitle,
          style: GoogleFonts.merriweather(
            color: palette.primaryDark,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        content: Text(
          force ? l10n.updateRequiredMessage : l10n.updateAvailableMessage,
          style: GoogleFonts.sourceSerif4(
            color: palette.text,
            fontSize: 15,
            height: 1.45,
          ),
        ),
        actions: [
          if (!force)
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.updateLater),
            ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.updateNow),
          ),
        ],
      );
    },
  );
}
