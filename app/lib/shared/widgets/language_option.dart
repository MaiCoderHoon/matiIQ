import 'package:flutter/material.dart';

import '../../core/app_language.dart';
import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../motion/motion.dart';
import '../motion/pressable.dart';

/// One language in a pick list: the native name, the English name under it
/// and a radio mark. Used by the language screen and the language sheet.
class LanguageOption extends StatelessWidget {
  const LanguageOption({
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      selected: selected,
      button: true,
      child: Pressable(
        pressed: 0.97,
        child: AnimatedScale(
          scale: selected && !Motion.reduced(context) ? 1.02 : 1,
          duration: Motion.medium,
          curve: Motion.overshoot,
          child: Material(
            color: selected ? AppColors.sageSoft : AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.input),
              side: BorderSide(
                color: selected ? AppColors.primary : AppColors.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: InkWell(
              customBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSizes.primaryControl,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              language.nativeName,
                              style: theme.textTheme.titleMedium,
                            ),
                            if (language.englishName != language.nativeName)
                              Text(
                                language.englishName,
                                style: theme.textTheme.bodySmall,
                              ),
                            // A language no native speaker has reviewed yet.
                            if (language.isDraft)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.xs,
                                ),
                                child: Text(
                                  AppLocalizations.of(
                                    context,
                                  ).languageDraftLabel,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.soil,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        selected ? Icons.check_circle : Icons.circle_outlined,
                        color: selected ? AppColors.primary : AppColors.control,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
