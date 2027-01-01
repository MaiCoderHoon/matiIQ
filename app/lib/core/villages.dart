import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api/api_client.dart';
import 'places.dart';

/// A village from the government's Local Government Directory.
class Village {
  const Village({required this.code, required this.name, this.block = ''});

  factory Village.fromJson(Map<String, dynamic> json) => Village(
    code: json['code'] as int,
    name: json['name'] as String,
    block: json['block'] as String,
  );

  /// The village's number in the directory.
  final int code;
  final String name;

  /// The tehsil or block, which tells two villages of one name apart.
  final String block;
}

/// Every village of a district, by name. Empty in demo mode, and for a
/// district the backend has no villages for.
final villagesProvider = FutureProvider.autoDispose
    .family<List<Village>, FarmerPlace>((ref, place) async {
      final api = ref.watch(apiClientProvider);
      if (api == null) return const [];
      return [
        for (final json in await api.getList('/villages', place.query))
          Village.fromJson(json),
      ];
    });
