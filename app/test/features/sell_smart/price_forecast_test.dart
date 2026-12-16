import 'package:bhoomiiq/features/sell_smart/mandi_repository.dart';
import 'package:bhoomiiq/features/sell_smart/price_forecast.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('forecastFromHistory', () {
    test('needs eight days of prices', () {
      expect(forecastFromHistory([2000, 2010, 2020]), isNull);
      expect(forecastFromHistory(List.filled(8, 2000)), isNotNull);
    });

    test('a flat price is expected to stay flat, with no spread', () {
      final f = forecastFromHistory(List.filled(31, 2000))!;
      expect((f.low, f.expected, f.high), (2000, 2000, 2000));
    });

    test('a steady climb continues, one trend step a day', () {
      final f = forecastFromHistory([for (var i = 0; i < 31; i++) 2000 + 10 * i])!;
      expect(f.expected, 2300 + 70);
      expect(f.horizonDays, 7);
    });

    test('a falling price is expected to keep falling', () {
      final f = forecastFromHistory([for (var i = 0; i < 31; i++) 2000 - 5 * i])!;
      expect(f.expected, 1850 - 35);
    });

    test('the range always holds the expected price and widens with jumpy prices', () {
      final calm = forecastFromHistory([
        for (var i = 0; i < 31; i++) 2000 + (i.isEven ? 2 : -2),
      ])!;
      final jumpy = forecastFromHistory([
        for (var i = 0; i < 31; i++) 2000 + (i.isEven ? 40 : -40),
      ])!;
      for (final f in [calm, jumpy]) {
        expect(f.low <= f.expected && f.expected <= f.high, isTrue);
      }
      expect(jumpy.high - jumpy.low, greaterThan(calm.high - calm.low));
    });

    test('survives being saved and read back', () {
      const f = PriceForecast(expected: 2100, low: 2050, high: 2160);
      final back = PriceForecast.fromJson(f.toJson());
      expect((back.low, back.expected, back.high), (2050, 2100, 2160));
    });
  });

  group('waitAdvice', () {
    const rising = PriceForecast(expected: 2100, low: 2040, high: 2160);

    test('waits when the rise beats the cost of keeping the crop', () {
      expect(
        waitAdvice(rising, today: 2000, holdCostPerQuintal: 5),
        WaitAdvice.wait,
      );
    });

    test('sells when the cost of waiting eats the rise', () {
      expect(
        waitAdvice(rising, today: 2000, holdCostPerQuintal: 90),
        WaitAdvice.sellNow,
      );
    });

    test('sells when the low bound is far under today, even if the rise is big', () {
      const risky = PriceForecast(expected: 2200, low: 1900, high: 2500);
      expect(
        waitAdvice(risky, today: 2000, holdCostPerQuintal: 5),
        WaitAdvice.sellNow,
      );
    });

    test('sells when little change is expected', () {
      const flat = PriceForecast(expected: 2005, low: 1990, high: 2020);
      expect(
        waitAdvice(flat, today: 2000, holdCostPerQuintal: 0),
        WaitAdvice.sellNow,
      );
    });
  });

  group('demo crops', () {
    const repository = ScriptedMandiRepository();

    test('give the same call as the verdict card', () async {
      for (final crop in Crop.values) {
        final advice = adviseSale(await repository.market(crop));
        final hold = advice.verdict!.action == VerdictAction.hold;
        expect(
          advice.wait,
          hold ? WaitAdvice.wait : WaitAdvice.sellNow,
          reason: crop.name,
        );
      }
    });

    test('keep the expected price inside the range', () async {
      for (final crop in Crop.values) {
        final f = adviseSale(await repository.market(crop)).forecast!;
        expect(f.low < f.expected && f.expected < f.high, isTrue, reason: crop.name);
      }
    });
  });
}
