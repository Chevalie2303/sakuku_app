import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaksi.dart';
import '../providers/transaksi_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/form_transaksi_sheet.dart';

/// Halaman CRUD transaksi lengkap dengan ringkasan terfilter, pencarian, dan state UI.
class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<TransaksiProvider>().query,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, Transaksi item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Transaksi?'),
        content: Text(
          'Catatan "${item.judul}" senilai ${formatRupiah(item.nominal)} akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed == true && item.id != null && context.mounted) {
      await context.read<TransaksiProvider>().hapus(item.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<TransaksiProvider>();
    final daftar = prov.terfilter;

    if (_searchController.text != prov.query) {
      _searchController.value = TextEditingValue(
        text: prov.query,
        selection: TextSelection.collapsed(offset: prov.query.length),
      );
    }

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
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Kelola Transaksi',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        onPressed: () => tampilkanFormTransaksi(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Catat'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(AppRadii.control),
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Masuk: ${formatRupiah(prov.totalPemasukanTerfilter)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.income,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '${daftar.length} catatan',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          'Keluar: ${formatRupiah(prov.totalPengeluaranTerfilter)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.expense,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: prov.setQuery,
                    decoration: InputDecoration(
                      hintText: 'Cari judul atau kategori',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: prov.query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: () {
                                _searchController.clear();
                                prov.setQuery('');
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: _FilterChips(
                    active: prov.filter,
                    onSelected: prov.setFilter,
                  ),
                ),
                Expanded(child: _buildBody(context, prov, daftar)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    TransaksiProvider prov,
    List<Transaksi> daftar,
  ) {
    if (prov.isLoading && prov.semua.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 12),
              Text(
                'Memuat catatan transaksi...',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      );
    }

    if (prov.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: studioCardDecoration(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.expense,
                  size: 40,
                ),
                const SizedBox(height: 12),
                Text(
                  prov.errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () =>
                      context.read<TransaksiProvider>().loadAll(),
                  child: const Text('Muat Ulang'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (prov.semua.isEmpty) {
      return Center(
        child: SingleChildScrollView(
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
                    color: AppColors.brandSoft,
                    borderRadius: BorderRadius.circular(AppRadii.card),
                  ),
                  child: const Icon(
                    Icons.receipt_long_outlined,
                    color: AppColors.brandPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Belum ada catatan transaksi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Akun ini masih kosong. Catat pemasukan atau pengeluaran pertama',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => tampilkanFormTransaksi(context),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Catat Transaksi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (daftar.isEmpty) {
      return Center(
        child: SingleChildScrollView(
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
                  Icons.search_off_rounded,
                  size: 40,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Tidak ada transaksi yang cocok',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ubah kata kunci pencarian atau tampilkan semua jenis transaksi',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.brandPrimary),
                  ),
                  onPressed: () {
                    _searchController.clear();
                    prov.resetFilter();
                  },
                  child: const Text('Reset Filter'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        Container(
          decoration: studioCardDecoration(),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < daftar.length; i++) ...[
                _CrudRow(
                  item: daftar[i],
                  onEdit: () =>
                      tampilkanFormTransaksi(context, editItem: daftar[i]),
                  onDelete: () => _confirmDelete(context, daftar[i]),
                ),
                if (i < daftar.length - 1) const Divider(),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChips extends StatelessWidget {
  final FilterTransaksi active;
  final ValueChanged<FilterTransaksi> onSelected;

  const _FilterChips({required this.active, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    Widget chip(FilterTransaksi value, String label) {
      final selected = active == value;
      return Expanded(
        child: Material(
          color: selected ? AppColors.brandPrimary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.chip),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.chip),
            onTap: () => onSelected(value),
            child: Container(
              height: 40,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.chip),
                border: Border.all(
                  color: selected
                      ? AppColors.brandPrimary
                      : AppColors.borderSubtle,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        chip(FilterTransaksi.semua, 'Semua'),
        const SizedBox(width: 8),
        chip(FilterTransaksi.pemasukan, 'Masuk'),
        const SizedBox(width: 8),
        chip(FilterTransaksi.pengeluaran, 'Keluar'),
      ],
    );
  }
}

class _CrudRow extends StatelessWidget {
  final Transaksi item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CrudRow({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIn = item.isPemasukan;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isIn ? AppColors.incomeSoft : AppColors.expenseSoft,
              borderRadius: BorderRadius.circular(AppRadii.control),
            ),
            child: Icon(
              isIn ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
              color: isIn ? AppColors.income : AppColors.expense,
              size: 18,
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
                const SizedBox(height: 2),
                Text(
                  '${isIn ? '+' : '-'} ${formatRupiah(item.nominal)}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isIn ? AppColors.income : AppColors.expense,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Ubah ${item.judul}',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: onEdit,
            icon: const Icon(
              Icons.edit_outlined,
              size: 20,
              color: AppColors.brandPrimary,
            ),
          ),
          IconButton(
            tooltip: 'Hapus ${item.judul}',
            constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline_rounded,
              size: 20,
              color: AppColors.expense,
            ),
          ),
        ],
      ),
    );
  }
}
