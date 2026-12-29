/// Jenis arus kas transaksi mahasiswa.
enum JenisTransaksi {
  pemasukan('Pemasukan'),
  pengeluaran('Pengeluaran');

  final String label;
  const JenisTransaksi(this.label);
}

/// Model transaksi keuangan yang terisolasi berdasarkan userEmail.
class Transaksi {
  final int? id;
  final String userEmail;
  final String judul;
  final int nominal;
  final JenisTransaksi jenis;
  final String kategori;
  final String tanggal;

  const Transaksi({
    this.id,
    this.userEmail = '',
    required this.judul,
    required this.nominal,
    required this.jenis,
    required this.kategori,
    required this.tanggal,
  });

  bool get isPemasukan => jenis == JenisTransaksi.pemasukan;

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'user_email': userEmail.trim().toLowerCase(),
        'judul': judul.trim(),
        'nominal': nominal,
        'jenis': jenis.name,
        'kategori': kategori.trim(),
        'tanggal': tanggal.trim(),
      };

  factory Transaksi.fromMap(Map<String, Object?> map) {
    final jenisStr = (map['jenis'] as String?) ?? 'pengeluaran';
    final jenis = jenisStr == JenisTransaksi.pemasukan.name
        ? JenisTransaksi.pemasukan
        : JenisTransaksi.pengeluaran;
    return Transaksi(
      id: map['id'] as int?,
      userEmail: ((map['user_email'] as String?) ?? '').trim().toLowerCase(),
      judul: (map['judul'] as String?) ?? '',
      nominal: (map['nominal'] as num?)?.toInt() ?? 0,
      jenis: jenis,
      kategori: (map['kategori'] as String?) ?? 'Lainnya',
      tanggal: (map['tanggal'] as String?) ?? '',
    );
  }

  Transaksi copyWith({
    int? id,
    String? userEmail,
    String? judul,
    int? nominal,
    JenisTransaksi? jenis,
    String? kategori,
    String? tanggal,
  }) {
    return Transaksi(
      id: id ?? this.id,
      userEmail: userEmail ?? this.userEmail,
      judul: judul ?? this.judul,
      nominal: nominal ?? this.nominal,
      jenis: jenis ?? this.jenis,
      kategori: kategori ?? this.kategori,
      tanggal: tanggal ?? this.tanggal,
    );
  }
}
