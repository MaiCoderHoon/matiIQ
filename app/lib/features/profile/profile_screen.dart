import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/app_language.dart';
import '../../core/places.dart';
import '../../core/profile.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/tokens.dart';
import '../../features/sell_smart/mandi_repository.dart' show Crop;
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/brand_app_bar.dart';
import '../../shared/widgets/choice_pill.dart';
import '../../shared/widgets/title_band.dart';
import '../../shared/widgets/verdict_card.dart' show CropLabel;
import 'place_picker.dart';
import 'village_picker.dart';

/// The farmer's name, village, state, district, land and crops. Only the name is needed to
/// save; everything can be skipped. It is kept on the phone.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _village;
  late final TextEditingController _land;
  late final Set<String> _crops;
  int? _villageCode;
  late String _state;
  late String _district;
  bool _nameMissing = false;
  bool _districtMissing = false;

  @override
  void initState() {
    super.initState();
    final saved = ref.read(farmerProfileProvider);
    _name = TextEditingController(text: saved?.name);
    _village = TextEditingController(text: saved?.village);
    _villageCode = saved?.villageCode;
    _district = saved?.district ?? '';
    // An older version asked only for the district, and only knew Odisha's.
    _state = saved == null || saved.state.isNotEmpty || _district.isEmpty
        ? saved?.state ?? ''
        : homeState;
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
    for (final c in [_name, _village, _land]) {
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
    final districtMissing = _state.isNotEmpty && _district.isEmpty;
    if (name.isEmpty || districtMissing) {
      setState(() {
        _nameMissing = name.isEmpty;
        _districtMissing = districtMissing;
      });
      return;
    }
    ref.read(farmerProfileProvider.notifier).state = FarmerProfile(
      name: name,
      village: _village.text.trim(),
      villageCode: _villageCode,
      district: _district,
      state: _state,
      landAcres: double.tryParse(_land.text),
      crops: {..._crops},
    );
    _leave();
  }

  Future<void> _pickState(AppLocalizations l10n, AppLanguage language) async {
    final places = await ref.read(indiaPlacesProvider.future);
    if (!mounted) return;
    final state = await pickPlace(
      context,
      title: l10n.profileState,
      names: places.states,
      labelOf: (name) => stateNameIn(name, language),
    );
    if (state == null || !mounted || state == _state) return;
    setState(() {
      _state = state;
      _district = '';
      _clearVillage();
    });
    await _pickDistrict(l10n);
  }

  Future<void> _pickDistrict(AppLocalizations l10n) async {
    final places = await ref.read(indiaPlacesProvider.future);
    if (!mounted) return;
    final district = await pickPlace(
      context,
      title: l10n.profileDistrict,
      names: places.districtsOf(_state),
    );
    if (district == null || !mounted) return;
    setState(() {
      if (district != _district) _clearVillage();
      _district = district;
      _districtMissing = false;
    });
  }

  /// A village belongs to its district. In demo mode it is only typed, and
  /// kept.
  void _clearVillage() {
    if (ref.read(apiClientProvider) == null) return;
    _village.clear();
    _villageCode = null;
  }

  /// The villages depend on the district, so that is asked first.
  Future<void> _pickVillage(AppLocalizations l10n, AppLanguage language) async {
    if (_state.isEmpty) {
      await _pickState(l10n, language);
    } else if (_district.isEmpty) {
      await _pickDistrict(l10n);
    }
    if (!mounted || _district.isEmpty) return;
    final village = await pickVillage(context, (
      state: _state,
      district: _district,
    ));
    if (village == null || !mounted) return;
    setState(() {
      _village.text = village.name;
      _villageCode = village.code;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final language =
        ref.watch(selectedLanguageProvider) ?? AppLanguage.defaultLanguage;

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

    Widget choice(
      String value,
      String label, {
      required Key key,
      required VoidCallback onTap,
      String? error,
      String? helper,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Semantics(
        button: true,
        child: InkWell(
          key: key,
          onTap: onTap,
          child: InputDecorator(
            isEmpty: value.isEmpty,
            decoration: InputDecoration(
              labelText: label,
              errorText: error,
              helperText: helper,
              helperMaxLines: 2,
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ),
            child: value.isEmpty ? null : Text(value, style: text.bodyLarge),
          ),
        ),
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
          choice(
            stateNameIn(_state, language),
            l10n.profileState,
            key: const Key('profile-state'),
            onTap: () => _pickState(l10n, language),
          ),
          choice(
            _district,
            l10n.profileDistrict,
            key: const Key('profile-district'),
            error: _districtMissing ? l10n.profileDistrictError : null,
            // The districts depend on the state, so that is asked first.
            onTap: () => _state.isEmpty
                ? _pickState(l10n, language)
                : _pickDistrict(l10n),
          ),
          if (ref.watch(apiClientProvider) == null)
            field(
              _village,
              l10n.profileVillage,
              key: const Key('profile-village'),
            )
          else
            choice(
              _village.text,
              l10n.profileVillage,
              key: const Key('profile-village'),
              helper: _village.text.isNotEmpty && _villageCode == null
                  ? l10n.villageNotVerified
                  : null,
              onTap: () => _pickVillage(l10n, language),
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
              for (final crop in Crop.fieldCrops)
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
