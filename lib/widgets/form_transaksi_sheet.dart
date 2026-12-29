import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaksi.dart';
import '../providers/transaksi_provider.dart';
import '../theme/app_theme.dart';

/// Menampilkan form tambah/ubah sebagai Bottom Sheet (<720px) atau Dialog (>=720px).
Future<void> tampilkanFormTransaksi(
  BuildContext context, {
  Transaksi? editItem,
}) {
  final isWide = MediaQuery.sizeOf(context).width >= 720;
  if (isWide) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: FormTransaksiSheet(editItem: editItem, isDialog: true),
        ),
      ),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.hero)),
    ),
    builder: (ctx) => FormTransaksiSheet(editItem: editItem),
  );
}

/// Form modal CRUD transaksi dengan pemilih jenis 2 segmen dan chip kategori kontras tinggi.
class FormTransaksiSheet extends StatefulWidget {
  final Transaksi? editItem;
  final bool isDialog;

  const FormTransaksiSheet({
    super.key,
    this.editItem,
    this.isDialog = false,
  });

  @override
  State<FormTransaksiSheet> createState() => _FormTransaksiSheetState();
}

class _FormTransaksiSheetState extends State<FormTransaksiSheet> {
  static const List<String> _presetCategories = [
    'Makan & Minum',
    'Kuliah',
    'Tempat Tinggal',
    'Transport',
    'Uang Saku',
    'Honor',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _nominalController;
  late final TextEditingController _kategoriController;
  late JenisTransaksi _jenis;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.editItem;
    _judulController = TextEditingController(text: item?.judul ?? '');
    _nominalController = TextEditingController(
      text: item != null ? item.nominal.toString() : '',
    );
    _kategoriController = TextEditingController(
      text: item?.kategori ?? _presetCategories.first,
    );
    _jenis = item?.jenis ?? JenisTransaksi.pengeluaran;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _nominalController.dispose();
    _kategoriController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final nominal = int.parse(_nominalController.text.trim());
    final prov = context.read<TransaksiProvider>();

    if (widget.editItem == null) {
      final now = DateTime.now();
      final tgl =
          '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
      await prov.tambah(
        judul: _judulController.text,
        nominal: nominal,
        jenis: _jenis,
        kategori: _kategoriController.text,
        tanggal: tgl,
      );
    } else {
      await prov.ubah(
        widget.editItem!.copyWith(
          judul: _judulController.text.trim(),
          nominal: nominal,
          jenis: _jenis,
          kategori: _kategoriController.text.trim(),
        ),
      );
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editItem != null;
    final bottomInset =
        widget.isDialog ? 20.0 : 20.0 + MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: widget.isDialog,
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.isDialog)
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: AppColors.borderSubtle,
                        borderRadius: BorderRadius.circular(AppRadii.chip),
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEdit ? 'Ubah Transaksi' : 'Tambah Transaksi',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup form',
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _JenisToggle(
                  selected: _jenis,
                  onChanged: (next) => setState(() => _jenis = next),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _judulController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Judul Transaksi',
                    hintText: 'Contoh: Beli Kuota Kuliah',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                  validator: (v) => (v ?? '').trim().isEmpty
                      ? 'Judul transaksi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nominalController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rp)',
                    hintText: '45000',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (v) {
                    final parsed = int.tryParse((v ?? '').trim()) ?? 0;
                    if (parsed <= 0) return 'Nominal harus lebih dari 0';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                const Text(
                  'Kategori',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _presetCategories.map((cat) {
                    final selected = _kategoriController.text.trim() == cat;
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selected,
                      selectedColor: AppColors.brandPrimary,
                      backgroundColor: AppColors.surfaceSubtle,
                      checkmarkColor: Colors.white,
                      showCheckmark: true,
                      side: BorderSide(
                        color: selected
                            ? AppColors.brandPrimary
                            : AppColors.borderSubtle,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadii.chip),
                      ),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color: selected ? Colors.white : AppColors.textPrimary,
                      ),
                      onSelected: (_) {
                        setState(() => _kategoriController.text = cat);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _saving ? null : _simpan,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEdit ? 'Simpan Perubahan' : 'Simpan Transaksi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JenisToggle extends StatelessWidget {
  final JenisTransaksi selected;
  final ValueChanged<JenisTransaksi> onChanged;

  const _JenisToggle({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget segment(JenisTransaksi value, String label, IconData icon) {
      final active = selected == value;
      final activeColor =
          value == JenisTransaksi.pemasukan ? AppColors.income : AppColors.expense;
      return Expanded(
        child: Material(
          color: active ? activeColor : AppColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(AppRadii.control),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadii.control),
            onTap: () => onChanged(value),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icon,
                      size: 16,
                      color: active ? Colors.white : AppColors.textPrimary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        segment(
          JenisTransaksi.pengeluaran,
          'Pengeluaran',
          Icons.arrow_upward_rounded,
        ),
        const SizedBox(width: 8),
        segment(
          JenisTransaksi.pemasukan,
          'Pemasukan',
          Icons.arrow_downward_rounded,
        ),
      ],
    );
  }
}
