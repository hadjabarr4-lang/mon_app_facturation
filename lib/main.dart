import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/accueil/accueil_screen.dart';
import 'screens/stock/stock_screen.dart';
import 'screens/finance/finance_screen.dart';
import 'screens/admin_dashboard.dart';

import 'services/langue_service.dart';
import 'l10n/app_fr.dart';
import 'l10n/app_pt.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LangueService.chargerLangue();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LangueService.localeNotifier,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'Mon App Facturation',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(primarySwatch: Colors.blue),
          locale: locale,
          supportedLocales: const [
            Locale('fr'),
            Locale('pt'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const MainNav(),
        );
      },
    );
  }
}

class MainNav extends StatefulWidget {
  const MainNav({Key? key}) : super(key: key);

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _index = 0;
  final _screens = const [
    AccueilScreen(),
    StockScreen(),
    FinanceScreen(),
    AdminDashboard(),
  ];

  @override
  Widget build(BuildContext context) {
    final tAccueil = LangueService.estFrancais ? AppFr.accueil : AppPt.accueil;
    final tStock = LangueService.estFrancais ? AppFr.stock : AppPt.stock;
    final tFinance = LangueService.estFrancais ? AppFr.finance : AppPt.finance;
    final tAdmin = LangueService.estFrancais ? AppFr.admin : AppPt.admin;

    return Scaffold(
      body: _screens[_index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF3B82F6),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: tAccueil,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.inventory_2),
            label: tStock,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart),
            label: tFinance,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.admin_panel_settings),
            label: tAdmin,
          ),
        ],
      ),
    );
  }
}