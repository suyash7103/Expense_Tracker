import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'data/ledger_store.dart';
import 'screens/home_shell.dart';
import 'screens/setup_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: LedgerColors.bg,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  await initializeDateFormatting('en_IN');
  await LedgerStore.instance.init();
  runApp(const LedgerApp());
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ledger',
      debugShowCheckedModeBanner: false,
      theme: buildLedgerTheme(),
      darkTheme: buildLedgerTheme(),
      themeMode: ThemeMode.dark,
      home: const _Root(),
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  @override
  void initState() {
    super.initState();
    LedgerStore.instance.addListener(_refresh);
  }

  @override
  void dispose() {
    LedgerStore.instance.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    if (!LedgerStore.instance.setupComplete) {
      return const SetupScreen();
    }
    return const HomeShell();
  }
}

/// Splash used only if init were deferred; kept for symmetry with boot UX.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BrandMark(size: 40),
            SizedBox(height: 12),
            Text(
              'Opening local vault…',
              style: TextStyle(color: LedgerColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
