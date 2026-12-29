import 'package:flutter/foundation.dart';

import '../models/transaksi.dart';
import '../services/db_helper.dart';

/// Filter tampilan jenis arus kas pada halaman Transaksi.
enum FilterTransaksi { semua, pemasukan, pengeluaran }

/// Provider transaksi yang selalu disinkronkan dan diisolasi ke userEmail aktif.
class TransaksiProvider extends ChangeNotifier {
  String? _activeUserEmail;
  List<Transaksi> _items = [];
  FilterTransaksi _filter = FilterTransaksi.semua;
  String _query = '';
  bool _isLoading = false;
  String? _errorMessage;

  String? get activeUserEmail => _activeUserEmail;
  FilterTransaksi get filter => _filter;
  String get query => _query;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Transaksi> get semua => List.unmodifiable(_items);

  List<Transaksi> get terfilter {
    final q = _query.trim().toLowerCase();
    return _items.where((t) {
      final matchFilter = switch (_filter) {
        FilterTransaksi.semua => true,
        FilterTransaksi.pemasukan => t.isPemasukan,
        FilterTransaksi.pengeluaran => !t.isPemasukan,
      };
      if (!matchFilter) return false;
      if (q.isEmpty) return true;
      return t.judul.toLowerCase().contains(q) ||
          t.kategori.toLowerCase().contains(q);
    }).toList();
  }

  int get totalPemasukan => _items
      .where((t) => t.isPemasukan)
      .fold(0, (sum, item) => sum + item.nominal);

  int get totalPengeluaran => _items
      .where((t) => !t.isPemasukan)
      .fold(0, (sum, item) => sum + item.nominal);

  int get saldo => totalPemasukan - totalPengeluaran;

  /// Rasio pengeluaran terhadap pemasukan dalam rentang 0.0 sampai 1.0.
  double get rasioBelanja {
    if (totalPemasukan <= 0) {
      return totalPengeluaran > 0 ? 1.0 : 0.0;
    }
    final raw = totalPengeluaran / totalPemasukan;
    return raw.clamp(0.0, 1.0);
  }

  int get totalPemasukanTerfilter => terfilter
      .where((t) => t.isPemasukan)
      .fold(0, (sum, item) => sum + item.nominal);

  int get totalPengeluaranTerfilter => terfilter
      .where((t) => !t.isPemasukan)
      .fold(0, (sum, item) => sum + item.nominal);

  Future<void> syncUser(String? userEmail) async {
    final clean = (userEmail ?? '').trim().toLowerCase();
    if (clean.isEmpty) {
      _activeUserEmail = null;
      _items = [];
      _filter = FilterTransaksi.semua;
      _query = '';
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }
    final switched = _activeUserEmail != clean;
    _activeUserEmail = clean;
    if (switched) {
      _filter = FilterTransaksi.semua;
      _query = '';
    }
    await loadAll();
  }

  Future<void> loadAll() async {
    final email = _activeUserEmail;
    if (email == null || email.isEmpty) {
      _items = [];
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _items = await DbHelper.instance.getAllTransaksi(email);
    } catch (e) {
      _errorMessage = 'Gagal memuat transaksi lokal: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(FilterTransaksi next) {
    if (_filter == next) return;
    _filter = next;
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void resetFilter() {
    _filter = FilterTransaksi.semua;
    _query = '';
    notifyListeners();
  }

  Future<void> tambah({
    required String judul,
    required int nominal,
    required JenisTransaksi jenis,
    required String kategori,
    required String tanggal,
  }) async {
    final email = _activeUserEmail;
    if (email == null || email.isEmpty) return;
    await DbHelper.instance.insertTransaksi(
      Transaksi(
        userEmail: email,
        judul: judul,
        nominal: nominal,
        jenis: jenis,
        kategori: kategori,
        tanggal: tanggal,
      ),
    );
    await loadAll();
  }

  Future<void> ubah(Transaksi item) async {
    final email = _activeUserEmail;
    if (email == null || email.isEmpty) return;
    await DbHelper.instance.updateTransaksi(item.copyWith(userEmail: email));
    await loadAll();
  }

  Future<void> hapus(int id) async {
    final email = _activeUserEmail;
    if (email == null || email.isEmpty) return;
    await DbHelper.instance.deleteTransaksi(id, email);
    await loadAll();
  }
}
