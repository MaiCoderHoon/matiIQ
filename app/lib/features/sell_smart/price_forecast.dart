import 'dart:math' as math;

/// Days ahead the forecast looks.
const int forecastHorizonDays = 7;

/// Where the price at the district's main mandi is expected to be in
/// [horizonDays] days, with a low and a high bound, in rupees per quintal.
class PriceForecast {
  const PriceForecast({
    required this.expected,
    required this.low,
    required this.high,
    this.horizonDays = forecastHorizonDays,
  }) : assert(low <= expected && expected <= high);

  final int expected;

  /// The price is expected to stay above this about nine times in ten.
  final int low;

  /// The price is expected to stay below this about nine times in ten.
  final int high;

  final int horizonDays;

  Map<String, Object?> toJson() => {
    'expected': expected,
    'low': low,
    'high': high,
    'horizonDays': horizonDays,
  };

  factory PriceForecast.fromJson(Map<String, dynamic> json) => PriceForecast(
    expected: json['expected'] as int,
    low: json['low'] as int,
    high: json['high'] as int,
    horizonDays: (json['horizonDays'] as int?) ?? forecastHorizonDays,
  );
}

/// How many days of history a forecast needs.
const int _minHistory = 8;

/// z for a 90% two-sided band on a normal spread.
const double _z90 = 1.645;

/// A simple, honest forecast from daily prices (oldest first, today last).
///
/// The expected price continues the last week's straight-line trend. The
/// bounds come from how much the price jumped from day to day: that spread
/// grows with the square root of the days ahead. It is a rough range for
/// choosing between "sell now" and "wait", not a promise. Returns null when
/// there are fewer than 8 days of prices.
PriceForecast? forecastFromHistory(
  List<int> history, {
  int horizonDays = forecastHorizonDays,
}) {
  if (history.length < _minHistory || horizonDays <= 0) return null;
  final recent = history.sublist(history.length - _minHistory);
  final today = history.last;

  // Least-squares slope over the last week, in rupees a day.
  final n = recent.length;
  final meanX = (n - 1) / 2;
  final meanY = recent.reduce((a, b) => a + b) / n;
  var num = 0.0;
  var den = 0.0;
  for (var i = 0; i < n; i++) {
    num += (i - meanX) * (recent[i] - meanY);
    den += (i - meanX) * (i - meanX);
  }
  final slope = num / den;

  // Spread of the daily changes over the last 30 days around their mean.
  final window = history.length > 30
      ? history.sublist(history.length - 31)
      : history;
  final changes = [
    for (var i = 1; i < window.length; i++) window[i] - window[i - 1],
  ];
  final meanChange = changes.reduce((a, b) => a + b) / changes.length;
  final variance =
      changes.fold<double>(0, (sum, c) => sum + math.pow(c - meanChange, 2)) /
      changes.length;
  final spread = _z90 * math.sqrt(variance * horizonDays);

  final expected = (today + slope * horizonDays).round();
  return PriceForecast(
    expected: expected,
    low: (expected - spread).floor(),
    high: (expected + spread).ceil(),
    horizonDays: horizonDays,
  );
}

enum WaitAdvice { sellNow, wait }

/// Whether waiting is worth it. Wait only when the expected rise beats the
/// cost of keeping the crop by at least 1% of today's price, and the low
/// bound is not more than 2% under today: the crop is not put at much risk
/// for a small gain.
WaitAdvice waitAdvice(
  PriceForecast forecast, {
  required int today,
  required double holdCostPerQuintal,
}) {
  final gain = forecast.expected - today - holdCostPerQuintal;
  final safe = forecast.low * 100 >= today * 98;
  return gain * 100 >= today && safe ? WaitAdvice.wait : WaitAdvice.sellNow;
}
