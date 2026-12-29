import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaksi.dart';
import '../providers/auth_provider.dart';
import '../providers/transaksi_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/form_transaksi_sheet.dart';

/// Halaman beranda SakuKu: saldo aktif, rasio belanja nyata, ringkasan kas, dan aktivitas terbaru.
class DashboardPage extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const DashboardPage({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final trx = context.watch<TransaksiProvider>();
    final terbaru = trx.semua.take(4).toList();
    final namaUser = user?.nama ?? 'Mahasiswa';

    final header = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, $namaUser',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              const Text(
                'Ringkasan Keuangan',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: 'Profil & Pembuat',
          child: InkWell(
            onTap: () => onNavigateTab(3),
            borderRadius: BorderRadius.circular(AppRadii.control),
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.brandSoft,
                borderRadius: BorderRadius.circular(AppRadii.control),
                border: Border.all(color: AppColors.borderSubtle),
              ),
              child: Text(
                initialsFromName(namaUser),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandDark,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final heroCard = _HeroBalanceCard(
      namaUser: namaUser,
      saldo: trx.saldo,
      rasioBelanja: trx.rasioBelanja,
      onCatat: () => tampilkanFormTransaksi(context),
    );

    final cashflowStrip = Row(
      children: [
        Expanded(
          child: _CashflowTile(
            label: 'Pemasukan',
            nominal: trx.totalPemasukan,
            isIncome: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _CashflowTile(
            label: 'Pengeluaran',
            nominal: trx.totalPengeluaran,
            isIncome: false,
          ),
        ),
      ],
    );

    final quickJump = _QuickJumpRow(
      onTransaksi: () => onNavigateTab(1),
      onKurs: () => onNavigateTab(2),
    );

    final recentCard = _RecentCard(
      items: terbaru,
      onLihatSemua: () => onNavigateTab(1),
      onCatatPertama: () => tampilkanFormTransaksi(context),
    );

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 900) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: 20),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  heroCard,
                                  const SizedBox(height: 16),
                                  cashflowStrip,
                                  const SizedBox(height: 16),
                                  quickJump,
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(child: recentCard),
                          ],
                        ),
                      ],
                    ),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    header,
                    const SizedBox(height: 16),
                    heroCard,
                    const SizedBox(height: 12),
                    cashflowStrip,
                    const SizedBox(height: 12),
                    quickJump,
                    const SizedBox(height: 12),
                    recentCard,
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroBalanceCard extends StatelessWidget {
  final String namaUser;
  final int saldo;
  final double rasioBelanja;
  final VoidCallback onCatat;

  const _HeroBalanceCard({
    required this.namaUser,
    required this.saldo,
    required this.rasioBelanja,
    required this.onCatat,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (rasioBelanja * 100).round();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.brandDark,
        borderRadius: BorderRadius.circular(AppRadii.hero),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo Aktif · $namaUser',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.heroMuted,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        formatRupiah(saldo),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.brandDark,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed: onCatat,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Catat'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.heroInset,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Rasio Belanja',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.heroMuted,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.chip),
                  child: LinearProgressIndicator(
                    value: rasioBelanja,
                    minHeight: 8,
                    backgroundColor: AppColors.brandPrimary,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.amberBorder,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CashflowTile extends StatelessWidget {
  final String label;
  final int nominal;
  final bool isIncome;

  const _CashflowTile({
    required this.label,
    required this.nominal,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isIncome ? AppColors.income : AppColors.expense;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: studioCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                size: 16,
                color: accent,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRupiah(nominal),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: accent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickJumpRow extends StatelessWidget {
  final VoidCallback onTransaksi;
  final VoidCallback onKurs;

  const _QuickJumpRow({required this.onTransaksi, required this.onKurs});

  @override
  Widget build(BuildContext context) {
    Widget jumpCard({
      required String label,
      required IconData icon,
      required Color iconColor,
      required Color iconBg,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.card),
            child: Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: studioCardDecoration(),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(AppRadii.control),
                    ),
                    child: Icon(icon, size: 16, color: iconColor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        jumpCard(
          label: 'Kelola Catatan',
          icon: Icons.receipt_long_outlined,
          iconColor: AppColors.brandPrimary,
          iconBg: AppColors.brandSoft,
          onTap: onTransaksi,
        ),
        const SizedBox(width: 12),
        jumpCard(
          label: 'Cek Kurs USD',
          icon: Icons.public_outlined,
          iconColor: AppColors.amberAccent,
          iconBg: AppColors.amberSoft,
          onTap: onKurs,
        ),
      ],
    );
  }
}

class _RecentCard extends StatelessWidget {
  final List<Transaksi> items;
  final VoidCallback onLihatSemua;
  final VoidCallback onCatatPertama;

  const _RecentCard({
    required this.items,
    required this.onLihatSemua,
    required this.onCatatPertama,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: studioCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Aktivitas Terbaru',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: onLihatSemua,
                child: const Text('Lihat Semua'),
              ),
            ],
          ),
          if (items.isEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'Belum ada transaksi tercatat',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: FilledButton(
                onPressed: onCatatPertama,
                child: const Text('Catat Transaksi'),
              ),
            ),
            const SizedBox(height: 8),
          ] else
            for (var i = 0; i < items.length; i++) ...[
              _RecentRow(item: items[i]),
              if (i < items.length - 1) const Divider(),
            ],
        ],
      ),
    );
  }
}

class _RecentRow extends StatelessWidget {
  final Transaksi item;

  const _RecentRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final isIn = item.isPemasukan;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isIn ? AppColors.incomeSoft : AppColors.expenseSoft,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Icon(
              isIn ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              size: 16,
              color: isIn ? AppColors.income : AppColors.expense,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.judul,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.kategori} · ${item.tanggal}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isIn ? '+' : '-'} ${formatRupiah(item.nominal)}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isIn ? AppColors.income : AppColors.expense,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
