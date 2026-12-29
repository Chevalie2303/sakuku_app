/// Model respons kurs mata uang dari API publik Frankfurter.
class KursResponse {
  final String base;
  final String date;
  final Map<String, double> rates;

  const KursResponse({
    required this.base,
    required this.date,
    required this.rates,
  });

  factory KursResponse.fromJson(Map<String, dynamic> json) {
    final rawRates = (json['rates'] as Map<String, dynamic>?) ?? {};
    final parsed = <String, double>{};
    for (final entry in rawRates.entries) {
      final v = entry.value;
      if (v is num) parsed[entry.key] = v.toDouble();
    }
    return KursResponse(
      base: (json['base'] as String?) ?? 'USD',
      date: (json['date'] as String?) ?? '-',
      rates: parsed,
    );
  }
}
