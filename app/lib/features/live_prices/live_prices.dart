import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/places.dart';

/// One line of today's prices at a market, from the backend's
/// `GET /mandis/live`. A price the market did not report is null.
class LivePrice {
  const LivePrice({
    required this.market,
    required this.district,
    required this.commodity,
    required this.variety,
    required this.arrivalDate,
    this.minPrice,
    this.maxPrice,
    this.modalPrice,
  });

  factory LivePrice.fromJson(Map<String, dynamic> json) => LivePrice(
    market: json['market'] as String? ?? '',
    district: json['district'] as String? ?? '',
    commodity: json['commodity'] as String? ?? '',
    variety: json['variety'] as String? ?? '',
    arrivalDate: json['arrivalDate'] as String? ?? '',
    minPrice: (json['minPrice'] as num?)?.round(),
    maxPrice: (json['maxPrice'] as num?)?.round(),
    modalPrice: (json['modalPrice'] as num?)?.round(),
  );

  final String market;
  final String district;
  final String commodity;
  final String variety;

  /// The day of the price, as the source writes it (`21/12/2026`).
  final String arrivalDate;
  final int? minPrice;
  final int? maxPrice;

  /// The price most deals were made at, rupees per quintal.
  final int? modalPrice;
}

/// What the live prices are searched for. [commodity] null means every crop.
class LivePriceQuery {
  const LivePriceQuery({this.commodity});

  /// The name the source uses, such as `Paddy(Common)`.
  final String? commodity;

  @override
  bool operator ==(Object other) =>
      other is LivePriceQuery && other.commodity == commodity;

  @override
  int get hashCode => commodity.hashCode;
}

/// Today's prices for [query] in the farmer's state, their own district first.
/// Only read when there is a backend; in demo mode
/// it fails, and the screen says live prices need the server.
final livePricesProvider = FutureProvider.autoDispose
    .family<List<LivePrice>, LivePriceQuery>((ref, query) {
      final api = ref.watch(apiClientProvider);
      if (api == null) return Future.error(StateError('demo mode'));
      final place = ref.watch(farmerPlaceProvider);
      return readLive(ref, () async {
        final body = await api.getMap('/mandis/live', {
          'state': place.stateOrHome,
          if (place.district.isNotEmpty) 'near': place.district,
          'commodity': ?query.commodity,
          'limit': 100,
        });
        return [
          for (final json
              in (body['prices'] as List).cast<Map<String, dynamic>>())
            LivePrice.fromJson(json),
        ];
      });
    });
