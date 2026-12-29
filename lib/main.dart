import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/transaksi_provider.dart';
import 'pages/login_page.dart';
import 'pages/main_shell_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final autoDemo = kIsWeb && Uri.base.queryParameters['demo'] == '1';
  final auth = AuthProvider();
  await auth.init(autoDemo: autoDemo);
  final trx = TransaksiProvider();
  await trx.syncUser(auth.currentUser?.email);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: trx),
      ],
      child: const SakuKuApp(),
    ),
  );
}

class SakuKuApp extends StatelessWidget {
  const SakuKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<AuthProvider>().isLoggedIn;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SakuKu',
      theme: buildSakuKuTheme(),
      home: isLoggedIn ? const MainShellPage() : const LoginPage(),
    );
  }
}
