import 'package:material_ui/material_ui.dart';

import '../models/kurs_rate.dart';
import '../services/kurs_service.dart';
import '../theme/app_theme.dart';

/// Halaman Info Kurs USD live dari api.frankfurter.dev dengan preset nominal.
class KursPage extends StatefulWidget {
  final Future<KursResponse> Function()? loader;

  const KursPage({super.key, this.loader});

  @override
  State<KursPage> createState() => _KursPageState();
}

class _KursPageState extends State<KursPage> {
  static const List<int> _presets = [1, 10, 50, 100];
  static const Map<String, String> _currencyNames = {
    'IDR': 'Rupiah Indonesia',
    'EUR': 'Euro',
    'JPY': 'Yen Jepang',
    'MYR': 'Ringgit Malaysia',
    'SGD': 'Dolar Singapura',
  };

  final _usdController = TextEditingController(text: '10');
  double _usdAmount = 10;
  late Future<KursResponse> _future;

  @override
  void initState() {
    super.initState();
    _future = _fetch();
  }

  Future<KursResponse> _fetch() {
    return (widget.loader ?? KursService.fetchLatestRates)();
  }

  @override
  void dispose() {
    _usdController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _future = _fetch();
    });
  }

  void _selectPreset(int value) {
    setState(() {
      _usdAmount = value.toDouble();
      _usdController.text = value.toString();
      _usdController.selection =
          TextSelection.collapsed(offset: _usdController.text.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Info Kurs Mata Uang',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Muat ulang kurs',
                        constraints:
                            const BoxConstraints(minWidth: 44, minHeight: 44),
                        onPressed: _reload,
                        icon: const Icon(
                          Icons.refresh_rounded,
                          color: AppColors.brandPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: FutureBuilder<KursResponse>(
                    future: _future,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const _LoadingKursCard();
                      }
                      if (snapshot.hasError) {
                        return _ErrorKursCard(
                          message: snapshot.error.toString(),
                          onRetry: _reload,
                        );
                      }
                      final data = snapshot.data;
                      if (data == null || data.rates.isEmpty) {
                        return _EmptyKursCard(onRetry: _reload);
                      }

                      final idrRate = data.rates['IDR'] ?? 0;
                      final convertedIdr = (_usdAmount * idrRate).round();
                      final orderedKeys = [
                        'IDR',
                        'EUR',
                        'JPY',
                        'MYR',
                        'SGD',
                        ...data.rates.keys.where(
                          (k) => !_currencyNames.containsKey(k),
                        ),
                      ].where(data.rates.containsKey).toList();

                      final converterCard = Container(
                        padding: const EdgeInsets.all(16),
                        decoration: studioCardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Konverter USD ke Rupiah',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _usdController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Nominal USD',
                                prefixText: '\$ ',
                                prefixIcon: Icon(Icons.public_outlined),
                              ),
                              onChanged: (v) {
                                setState(() {
                                  _usdAmount =
                                      double.tryParse(v.replaceAll(',', '.')) ??
                                          0;
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _presets.map((val) {
                                final selected = _usdAmount == val.toDouble();
                                return ChoiceChip(
                                  label: Text('\$$val'),
                                  selected: selected,
                                  selectedColor: AppColors.brandPrimary,
                                  backgroundColor: AppColors.surfaceSubtle,
                                  checkmarkColor: Colors.white,
                                  side: BorderSide(
                                    color: selected
                                        ? AppColors.brandPrimary
                                        : AppColors.borderSubtle,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadii.chip,
                                    ),
                                  ),
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: selected
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                  onSelected: (_) => _selectPreset(val),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.brandSoft,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.control),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Estimasi Nilai Tukar (Update ${data.date})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.brandDark,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    formatRupiah(convertedIdr),
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.brandDark,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Sumber: api.frankfurter.dev',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      );

                      final ratesCard = Container(
                        padding: const EdgeInsets.all(16),
                        decoration: studioCardDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Nilai Tukar terhadap 1 USD',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            for (var i = 0; i < orderedKeys.length; i++) ...[
                              _RateRow(
                                code: orderedKeys[i],
                                name: _currencyNames[orderedKeys[i]] ??
                                    orderedKeys[i],
                                rate: data.rates[orderedKeys[i]] ?? 0,
                                date: data.date,
                              ),
                              if (i < orderedKeys.length - 1) const Divider(),
                            ],
                          ],
                        ),
                      );

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth >= 720) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(flex: 5, child: converterCard),
                                  const SizedBox(width: 16),
                                  Expanded(flex: 6, child: ratesCard),
                                ],
                              ),
                            );
                          }
                          return ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            children: [
                              converterCard,
                              const SizedBox(height: 12),
                              ratesCard,
                            ],
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RateRow extends StatelessWidget {
  final String code;
  final String name;
  final double rate;
  final String date;

  const _RateRow({
    required this.code,
    required this.name,
    required this.rate,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(AppRadii.chip),
            ),
            child: Text(
              code,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.brandDark,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Base USD · $date',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${formatRate(rate)} $code',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingKursCard extends StatelessWidget {
  const _LoadingKursCard();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: studioCardDecoration(),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text(
                'Mengambil kurs terbaru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 6),
              Text(
                'Menghubungkan ke layanan publik api.frankfurter.dev',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorKursCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorKursCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: studioCardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.expenseSoft,
                  borderRadius: BorderRadius.circular(AppRadii.card),
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.expense,
                  size: 26,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Gagal memuat data kurs',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Periksa koneksi internet Anda lalu tekan tombol Coba Lagi.\n($message)',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyKursCard extends StatelessWidget {
  final VoidCallback onRetry;

  const _EmptyKursCard({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(24),
          decoration: studioCardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.public_off_rounded,
                size: 40,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 12),
              const Text(
                'Data kurs belum tersedia',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: onRetry,
                child: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
