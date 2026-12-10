import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

enum LocationPromptChoice { detect, manual, later }

/// Shows a dismissible, non-blocking bottom sheet offering first-run location
/// setup. Returns the user's choice, or `null` if dismissed by tapping the
/// scrim / back gesture.
Future<LocationPromptChoice?> showLocationPromptSheet(BuildContext context) {
  return showModalBottomSheet<LocationPromptChoice>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => const _LocationPromptSheet(),
  );
}

class _LocationPromptSheet extends StatelessWidget {
  const _LocationPromptSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.locationPromptTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.locationPromptMessage,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed:
                  () => Navigator.of(context).pop(LocationPromptChoice.detect),
              icon: const Icon(Icons.my_location_outlined),
              label: Text(l10n.locationPromptDetect),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed:
                  () => Navigator.of(context).pop(LocationPromptChoice.manual),
              icon: const Icon(Icons.location_city_outlined),
              label: Text(l10n.locationPromptManual),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed:
                  () => Navigator.of(context).pop(LocationPromptChoice.later),
              child: Text(l10n.locationPromptLater),
            ),
          ],
        ),
      ),
    );
  }
}
