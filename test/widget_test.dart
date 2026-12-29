import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sakuku_app/main.dart';
import 'package:sakuku_app/models/kurs_rate.dart';
import 'package:sakuku_app/models/transaksi.dart';
import 'package:sakuku_app/pages/kurs_page.dart';
import 'package:sakuku_app/pages/main_shell_page.dart';
import 'package:sakuku_app/pages/profile_creator_page.dart';
import 'package:sakuku_app/pages/transaksi_page.dart';
import 'package:sakuku_app/providers/auth_provider.dart';
import 'package:sakuku_app/providers/transaksi_provider.dart';
import 'package:sakuku_app/services/db_helper.dart';
import 'package:sakuku_app/theme/app_theme.dart';

Widget _wrapApp(AuthProvider auth, TransaksiProvider trx) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: auth),
      ChangeNotifierProvider.value(value: trx),
    ],
    child: const SakuKuApp(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    DbHelper.instance.enableMemoryModeForTest();
  });

  test('1. Model, formatter Rupiah/kurs, dan initialsFromName bekerja benar', () {
    expect(formatRupiah(730000), 'Rp 730.000');
    expect(formatRupiah(-45000), '-Rp 45.000');
    expect(formatRate(18448), '18.448,00');
    expect(formatRate(0.94), '0,94');
    expect(initialsFromName('Iqbal Viandra Putra'), 'IV');
    expect(initialsFromName('Mahasiswa'), 'MA');
    expect(initialsFromName(''), 'SK');

    const trx = Transaksi(
      id: 7,
      userEmail: 'IQBAL@UNIKU.AC.ID',
      judul: 'Beli Kuota',
      nominal: 45000,
      jenis: JenisTransaksi.pengeluaran,
      kategori: 'Kuliah',
      tanggal: '29/12/2026',
    );
    final map = trx.toMap();
    expect(map['user_email'], 'iqbal@uniku.ac.id');
    final restored = Transaksi.fromMap(map);
    expect(restored.userEmail, 'iqbal@uniku.ac.id');
    expect(restored.copyWith(nominal: 50000).nominal, 50000);

    final kurs = KursResponse.fromJson({
      'base': 'USD',
      'date': '2026-12-28',
      'rates': {'IDR': 18448, 'EUR': 0.94},
    });
    expect(kurs.base, 'USD');
    expect(kurs.date, '2026-12-28');
    expect(kurs.rates['IDR'], 18448.0);
  });

  test('2. AuthProvider lifecycle & TransaksiProvider CRUD + filter', () async {
    final auth = AuthProvider();
    await auth.init();
    final trx = TransaksiProvider();

    expect(await auth.login('iqbal@uniku.ac.id', 'salah'), isNotNull);
    expect(await auth.login(DbHelper.demoEmail, 'password123'), isNull);
    await trx.syncUser(auth.currentUser?.email);

    expect(trx.semua.length, 3);
    expect(trx.saldo, 730000);

    await trx.tambah(
      judul: 'Honor Asisten Lab',
      nominal: 200000,
      jenis: JenisTransaksi.pemasukan,
      kategori: 'Uang Saku',
      tanggal: '29/12/2026',
    );
    expect(trx.semua.length, 4);
    expect(trx.saldo, 930000);

    trx.setFilter(FilterTransaksi.pengeluaran);
    expect(trx.terfilter.length, 2);

    trx.setQuery('buku');
    expect(trx.terfilter.length, 1);

    trx.resetFilter();
    expect(trx.terfilter.length, 4);

    final added = trx.semua.first;
    await trx.ubah(added.copyWith(nominal: 250000));
    expect(trx.saldo, 980000);

    await trx.hapus(added.id!);
    expect(trx.semua.length, 3);
    expect(trx.saldo, 730000);
  });

  test('3. Isolasi data per pengguna: akun demo dan akun baru terpisah penuh',
      () async {
    final auth = AuthProvider();
    await auth.init();
    final trx = TransaksiProvider();

    await auth.login(DbHelper.demoEmail, 'password123');
    await trx.syncUser(auth.currentUser?.email);
    expect(trx.semua.length, 3);
    expect(trx.saldo, 730000);

    await trx.syncUser(null);
    await auth.logout();
    expect(trx.semua, isEmpty);
    expect(trx.saldo, 0);

    expect(
      await auth.register(
        nama: 'Mahasiswa Baru',
        email: 'mahasiswa.baru@uniku.ac.id',
        password: 'password123',
      ),
      isNull,
    );
    await trx.syncUser(auth.currentUser?.email);
    expect(trx.semua, isEmpty);
    expect(trx.saldo, 0);

    await trx.tambah(
      judul: 'Uang Saku Pekan Ini',
      nominal: 600000,
      jenis: JenisTransaksi.pemasukan,
      kategori: 'Uang Saku',
      tanggal: '29/12/2026',
    );
    expect(trx.semua.length, 1);
    expect(trx.saldo, 600000);

    await trx.syncUser(null);
    await auth.logout();
    await auth.login(DbHelper.demoEmail, 'password123');
    await trx.syncUser(auth.currentUser?.email);
    expect(trx.semua.length, 3);
    expect(trx.saldo, 730000);
    expect(trx.semua.any((t) => t.judul == 'Uang Saku Pekan Ini'), isFalse);

    await trx.syncUser(null);
    await auth.logout();
    await auth.login('mahasiswa.baru@uniku.ac.id', 'password123');
    await trx.syncUser(auth.currentUser?.email);
    expect(trx.semua.length, 1);
    expect(trx.saldo, 600000);
  });

  testWidgets('4. Alur Login, Register (Rp 0), dan Logout interaktif',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthProvider();
    await auth.init();
    final trx = TransaksiProvider();

    await tester.pumpWidget(_wrapApp(auth, trx));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke SakuKu'), findsWidgets);
    expect(find.text('Gunakan akun demo'), findsOneWidget);

    await tester.tap(find.text('Belum punya akun? Buat Akun'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Lengkap'),
      'Budi Mahasiswa',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email Mahasiswa'),
      'budi@uniku.ac.id',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Kata Sandi'),
      'password123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Konfirmasi Kata Sandi'),
      'password123',
    );
    await tester.tap(find.text('Daftar & Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(MainShellPage), findsOneWidget);
    expect(find.text('Rp 0'), findsWidgets);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Keluar'));
    await tester.pumpAndSettle();

    expect(find.text('Gunakan akun demo'), findsOneWidget);
  });

  testWidgets('5. CRUD, pencarian, filter, Reset Filter, dan hapus transaksi',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final auth = AuthProvider();
    await auth.init(autoDemo: true);
    final trx = TransaksiProvider();
    await trx.syncUser(auth.currentUser?.email);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: trx),
        ],
        child: MaterialApp(
          theme: buildSakuKuTheme(),
          home: const TransaksiPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beli Buku Flutter'), findsOneWidget);

    await tester.tap(find.text('Catat'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Judul Transaksi'),
      'Beli Kuota Kuliah',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nominal (Rp)'),
      '45000',
    );
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Beli Kuota Kuliah'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Kiriman Orang Tua'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'tidakada123');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada transaksi yang cocok'), findsOneWidget);

    await tester.tap(find.text('Reset Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Kiriman Orang Tua'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus Beli Kuota Kuliah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Beli Kuota Kuliah'), findsNothing);
  });

  testWidgets('6. KursPage state Loading, Error, Coba Lagi, Data, dan konversi USD',
      (tester) async {
    var fail = true;
    Future<KursResponse> fakeLoader() async {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (fail) throw Exception('Offline');
      return const KursResponse(
        base: 'USD',
        date: '2026-12-28',
        rates: {'IDR': 18448, 'EUR': 0.94, 'SGD': 1.30},
      );
    }

    await tester.pumpWidget(
      MaterialApp(
        theme: buildSakuKuTheme(),
        home: KursPage(loader: fakeLoader),
      ),
    );
    await tester.pump();
    expect(find.text('Mengambil kurs terbaru'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat data kurs'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Kurs 1 USD · 2026-12-28'), findsOneWidget);
    expect(find.text('Rp 184.480'), findsOneWidget);
    expect(find.text('18.448,00'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '50');
    await tester.pumpAndSettle();
    expect(find.text('Rp 922.400'), findsOneWidget);
  });

  testWidgets('7. ProfileCreatorPage menampilkan akun aktif dan 4 baris pembuat',
      (tester) async {
    final auth = AuthProvider();
    await auth.init(autoDemo: true);
    final trx = TransaksiProvider();
    await trx.syncUser(auth.currentUser?.email);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: trx),
        ],
        child: MaterialApp(
          theme: buildSakuKuTheme(),
          home: const ProfileCreatorPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Iqbal Viandra Putra'), findsWidgets);
    expect(find.text('20240810088'), findsOneWidget);
    expect(find.text('S1 Teknik Informatika'), findsOneWidget);
    expect(find.text('Universitas Kuningan'), findsOneWidget);
    expect(find.text('Mata Kuliah'), findsNothing);
    expect(find.text('Versi Aplikasi'), findsNothing);
    expect(find.text('Repositori'), findsNothing);
  });

  testWidgets('8. Responsif 3 rentang: Mobile (390), Tablet (768), Desktop (1280)',
      (tester) async {
    final auth = AuthProvider();
    await auth.init(autoDemo: true);
    final trx = TransaksiProvider();
    await trx.syncUser(auth.currentUser?.email);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_wrapApp(auth, trx));
    await tester.pumpAndSettle();

    expect(find.byType(MainShellPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(768, 1024));
    await tester.pumpAndSettle();

    final tabletRail =
        tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(tabletRail.extended, isFalse);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.binding.setSurfaceSize(const Size(1280, 800));
    await tester.pumpAndSettle();

    final desktopRail =
        tester.widget<NavigationRail>(find.byType(NavigationRail));
    expect(desktopRail.extended, isTrue);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
