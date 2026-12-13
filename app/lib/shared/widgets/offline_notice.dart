import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Keys for the notice, so tests find it in any language.
const offlineNoticeKey = Key('offline-notice');

/// Says that what is on screen is the last saved copy, and when it was saved.
/// Shown in place of an error when a lost connection falls back to saved data.
class OfflineNotice extends StatelessWidget {
  const OfflineNotice({super.key, required this.savedAt});

  /// When the data on screen was saved.
  final DateTime savedAt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final when = DateFormat.MMMd(locale).add_jm().format(savedAt);
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        key: offlineNoticeKey,
        decoration: BoxDecoration(
          color: AppColors.sage,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.cloud_off_outlined,
                  color: AppColors.secondary,
                  size: MediaQuery.textScalerOf(context).scale(24),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.offlineNotice(when),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
