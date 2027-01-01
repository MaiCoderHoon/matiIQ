import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/title_band.dart';
import '../../shared/widgets/verdict_card.dart';
import '../schemes/scheme_widgets.dart';
import '../sell_smart/mandi_repository.dart';
import 'calendar_controller.dart';
import 'calendar_repository.dart';
import 'calendar_strings.dart';
import 'crop_calendar.dart';

/// Keys for the calendar screen, so tests reach rows in any language.
abstract final class CalendarKeys {
  static Key crop(Crop crop) => Key('calendar-crop-${crop.name}');
  static Key entry(Crop crop, CalendarTask task) =>
      Key('calendar-${crop.name}-${task.name}');
  static const note = Key('calendar-demo-note');
}

/// The crop calendar: for each of the farmer's crops, when to sow, care for
/// and harvest it. Jobs under way are marked, so the screen reads without
/// colour. The months are the government's for the farmer's district, or
/// samples in demo mode.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final calendar = ref.watch(farmCalendarProvider);
    final entries = ref.watch(calendarEntriesProvider);
    final text = Theme.of(context).textTheme;
    final quiet = text.bodyMedium?.copyWith(color: AppColors.inkSecondary);

    return Scaffold(
      appBar: const BrandAppBar(showBell: false),
      body: BandedList(
        band: TitleBand(
          title: l10n.calendarTitle,
          subtitle: l10n.calendarSubtitle,
          art: BandArt.none,
        ),
        children: [
          ...calendar.when(
            loading: () => [const Center(child: CircularProgressIndicator())],
            error: (_, _) => [
              Semantics(
                liveRegion: true,
                child: Text(l10n.calendarError, style: text.bodyLarge),
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton(
                onPressed: () => ref.invalidate(farmCalendarProvider),
                child: Text(l10n.retry),
              ),
            ],
            data: (data) => [
              for (final crop in Crop.fieldCrops)
                if (entries.any((e) => e.crop == crop))
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: SchemeSurface(
                      key: CalendarKeys.crop(crop),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              crop.label(l10n),
                              style: text.titleLarge,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          for (final task in CalendarTask.values)
                            for (final entry in entries)
                              if (entry.crop == crop && entry.task == task)
                                _EntryRow(entry: entry),
                        ],
                      ),
                    ),
                  ),
              Text(
                switch (data.level) {
                  CalendarLevel.sample => l10n.calendarDemoNote,
                  CalendarLevel.district => l10n.calendarDistrictNote,
                  CalendarLevel.state => l10n.calendarStateNote,
                  CalendarLevel.none => l10n.calendarNone,
                },
                key: CalendarKeys.note,
                style: quiet,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final CalendarEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final title = calendarTaskTitle(l10n, entry.task, entry.crop);
    final status = calendarStatusLabel(l10n, entry.status);
    final months = calendarMonthsText(l10n, entry.window);
    final now = entry.status == CalendarStatus.now;
    final icon = switch (entry.status) {
      CalendarStatus.now => Icons.check_circle,
      CalendarStatus.soon => Icons.schedule,
      CalendarStatus.later => Icons.radio_button_unchecked,
    };

    return Semantics(
      container: true,
      label: l10n.calendarEntrySemantics(title, status, months),
      excludeSemantics: true,
      child: ConstrainedBox(
        key: CalendarKeys.entry(entry.crop, entry.task),
        constraints: const BoxConstraints(minHeight: AppSizes.primaryControl),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              Icon(
                icon,
                color: now ? AppColors.primary : AppColors.inkSecondary,
                size: MediaQuery.textScalerOf(context).scale(24),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: text.bodyLarge?.copyWith(
                        fontWeight: now ? FontWeight.w700 : null,
                      ),
                    ),
                    Text(
                      '$status · $months',
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
