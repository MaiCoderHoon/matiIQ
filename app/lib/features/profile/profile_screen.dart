import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/profile.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../features/sell_smart/mandi_repository.dart' show Crop;
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/title_band.dart';
import '../../shared/widgets/verdict_card.dart' show CropLabel;

/// The farmer's name, village, land and crops. Only the name is needed to
/// save; everything can be skipped. Demo mode keeps it in memory.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _village;
  late final TextEditingController _district;
  late final TextEditingController _land;
  late final Set<String> _crops;
  bool _nameMissing = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(farmerProfileProvider);
    _name = TextEditingController(text: saved?.name);
    _village = TextEditingController(text: saved?.village);
    _district = TextEditingController(text: saved?.district);
    final acres = saved?.landAcres;
    _land = TextEditingController(
      text: acres == null
          ? null
          : (acres == acres.roundToDouble()
                ? acres.toInt().toString()
                : acres.toString()),
    );
    _crops = {...?saved?.crops};
  }

  @override
  void dispose() {
    for (final c in [_name, _village, _district, _land]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Back to Settings when opened from there, otherwise on to Home.
  void _leave() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    ref.read(farmerProfileProvider.notifier).state = FarmerProfile(
      name: name,
      village: _village.text.trim(),
      district: _district.text.trim(),
      landAcres: double.tryParse(_land.text),
      crops: {..._crops},
    );
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    Widget field(
      TextEditingController controller,
      String label, {
      Key? key,
      String? error,
      TextInputType? keyboard,
      List<TextInputFormatter>? formatters,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextField(
        key: key,
        controller: controller,
        keyboardType: keyboard,
        inputFormatters: formatters,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: label, errorText: error),
      ),
    );

    return Scaffold(
      appBar: const BrandAppBar(showBell: false),
      body: BandedList(
        band: TitleBand(
          title: l10n.profileTitle,
          subtitle: l10n.profileSubtitle,
        ),
        children: [
          field(
            _name,
            l10n.profileName,
            key: const Key('profile-name'),
            error: _nameMissing ? l10n.profileNameError : null,
          ),
          field(
            _village,
            l10n.profileVillage,
            key: const Key('profile-village'),
          ),
          field(
            _district,
            l10n.profileDistrict,
            key: const Key('profile-district'),
          ),
          field(
            _land,
            l10n.profileLand,
            key: const Key('profile-land'),
            keyboard: const TextInputType.numberWithOptions(decimal: true),
            formatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'^\d{0,4}(\.\d{0,2})?'),
              ),
            ],
          ),
          Semantics(
            header: true,
            child: Text(l10n.profileCrops, style: text.titleSmall),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final crop in Crop.values)
                ChoicePill(
                  label: crop.label(l10n),
                  selected: _crops.contains(crop.name),
                  exclusive: false,
                  onTap: () => setState(
                    () => _crops.contains(crop.name)
                        ? _crops.remove(crop.name)
                        : _crops.add(crop.name),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            key: const Key('profile-save'),
            onPressed: _save,
            child: Text(l10n.profileSave),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            key: const Key('profile-skip'),
            onPressed: _leave,
            child: Text(l10n.profileSkip),
          ),
        ],
      ),
    );
  }
}
