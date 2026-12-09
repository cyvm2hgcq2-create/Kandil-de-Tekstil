import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'providers/production_provider.dart';
import 'theme/app_theme.dart';
import 'views/login_screen.dart';
import 'views/home_screen.dart';
import 'views/staff_home_screen.dart';
import 'views/intro_splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR', null);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  runApp(const KandilUretimTakipApp());
}

class KandilUretimTakipApp extends StatefulWidget {
  const KandilUretimTakipApp({super.key});

  @override
  State<KandilUretimTakipApp> createState() => _KandilUretimTakipAppState();
}

class _KandilUretimTakipAppState extends State<KandilUretimTakipApp> {
  bool _showIntro = true;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductionProvider()),
      ],
      child: Consumer<ProductionProvider>(
        builder: (context, provider, child) {
          Widget currentScreen;
          if (_showIntro) {
            currentScreen = IntroSplashScreen(
              onFinished: () {
                setState(() {
                  _showIntro = false;
                });
              },
            );
          } else if (provider.userRole == UserRole.manager) {
            currentScreen = const HomeScreen();
          } else if (provider.userRole == UserRole.staff) {
            currentScreen = const StaffHomeScreen();
          } else {
            currentScreen = const LoginScreen();
          }

          return MaterialApp(
            title: 'Kandil Çocuk Giyim - Üretim Takip',
            debugShowCheckedModeBanner: false,
            themeMode: provider.themeMode, // Dinamik Tema Modu
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            builder: (context, child) {
              return CupertinoTheme(
                data: AppTheme.cupertinoTheme,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: currentScreen,
          );
        },
      ),
    );
  }
}
