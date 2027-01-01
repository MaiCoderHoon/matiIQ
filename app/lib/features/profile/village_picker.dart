import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/places.dart';
import '../../core/theme/tokens.dart';
import '../../core/villages.dart';
import '../../l10n/app_localizations.dart';

/// A village by name. [code] is null when the farmer typed a name that is not
/// in the government's list.
typedef PickedVillage = ({String name, int? code});

/// Opens the villages of [place] with a search box and gives back the one
/// tapped, the name typed, or null.
Future<PickedVillage?> pickVillage(BuildContext context, FarmerPlace place) =>
    Navigator.of(context).push<PickedVillage>(
      MaterialPageRoute(builder: (_) => _VillagePicker(place: place)),
    );

class _VillagePicker extends ConsumerStatefulWidget {
  const _VillagePicker({required this.place});

  final FarmerPlace place;

  @override
  ConsumerState<_VillagePicker> createState() => _VillagePickerState();
}

class _VillagePickerState extends ConsumerState<_VillagePicker> {
  String _typed = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final villages = ref.watch(villagesProvider(widget.place));
    final name = _typed.trim().replaceAll(RegExp(r'\s+'), ' ');
    final wanted = name.toLowerCase();
    final known = villages.valueOrNull ?? const <Village>[];
    final found = [
      for (final village in known)
        if (village.name.toLowerCase().contains(wanted)) village,
    ];
    // Names that start with the typed letters are the likelier ones.
    if (wanted.isNotEmpty) {
      final starts = found.where(
        (v) => v.name.toLowerCase().startsWith(wanted),
      );
      final others = found.where(
        (v) => !v.name.toLowerCase().startsWith(wanted),
      );
      found.setAll(0, [...starts, ...others]);
    }
    final listed = known.any((v) => v.name.toLowerCase() == wanted);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileVillage)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                key: const Key('village-search'),
                maxLength: 60,
                onChanged: (value) => setState(() => _typed = value),
                decoration: InputDecoration(
                  labelText: l10n.profileSearch,
                  prefixIcon: const Icon(Icons.search),
                  counterText: '',
                ),
              ),
            ),
            Expanded(
              child: villages.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : known.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(l10n.villageListMissing),
                    )
                  : found.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(l10n.profileSearchEmpty),
                    )
                  : ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (context, index) {
                        final village = found[index];
                        return ListTile(
                          title: Text(village.name),
                          subtitle: village.block.isEmpty
                              ? null
                              : Text(village.block),
                          onTap: () => Navigator.of(
                            context,
                          ).pop((name: village.name, code: village.code)),
                        );
                      },
                    ),
            ),
            if (name.length > 1 && !listed && !villages.isLoading)
              ListTile(
                key: const Key('village-typed'),
                leading: const Icon(Icons.edit_outlined),
                title: Text(l10n.villageUseTyped(name)),
                subtitle: Text(l10n.villageNotVerified),
                onTap: () =>
                    Navigator.of(context).pop((name: name, code: null)),
              ),
          ],
        ),
      ),
    );
  }
}
