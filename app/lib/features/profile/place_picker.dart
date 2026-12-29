import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Opens a list of [names] with a search box and gives back the one tapped,
/// or null. [labelOf] is what is shown; the English name stays under it and
/// can be searched too.
Future<String?> pickPlace(
  BuildContext context, {
  required String title,
  required List<String> names,
  String Function(String name)? labelOf,
}) => Navigator.of(context).push<String>(
  MaterialPageRoute(
    builder: (_) =>
        _PlacePicker(title: title, names: names, labelOf: labelOf ?? (n) => n),
  ),
);

class _PlacePicker extends StatefulWidget {
  const _PlacePicker({
    required this.title,
    required this.names,
    required this.labelOf,
  });

  final String title;
  final List<String> names;
  final String Function(String name) labelOf;

  @override
  State<_PlacePicker> createState() => _PlacePickerState();
}

class _PlacePickerState extends State<_PlacePicker> {
  String _typed = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wanted = _typed.trim().toLowerCase();
    final found = [
      for (final name in widget.names)
        if (name.toLowerCase().contains(wanted) ||
            widget.labelOf(name).toLowerCase().contains(wanted))
          name,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: TextField(
              key: const Key('place-search'),
              onChanged: (value) => setState(() => _typed = value),
              decoration: InputDecoration(
                labelText: l10n.profileSearch,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: found.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(l10n.profileSearchEmpty),
                  )
                : ListView.builder(
                    itemCount: found.length,
                    itemBuilder: (context, index) {
                      final name = found[index];
                      final label = widget.labelOf(name);
                      return ListTile(
                        title: Text(label),
                        subtitle: label == name ? null : Text(name),
                        onTap: () => Navigator.of(context).pop(name),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
