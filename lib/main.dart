import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/user_data_provider.dart';
import 'providers/chatbot_provider.dart';
import 'providers/user_activity_provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/dashboard_provider.dart';
import 'utils/theme.dart';
import 'screens/auth/auth_splash.dart';
import 'screens/main_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/reports_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => UserDataProvider()),
        ChangeNotifierProvider(create: (_) => ChatbotProvider()),
        ChangeNotifierProvider(create: (_) => UserActivityProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ],
      child: MaterialApp(
        title: 'FinSight',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        themeMode: ThemeMode.light,
        home: const AuthSplash(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/main':
              return MaterialPageRoute(
                builder: (context) => const MainScreen(),
                settings: settings,
              );
            case '/profile-settings':
              return MaterialPageRoute(
                builder: (context) => const ProfileSettingsScreen(),
                settings: settings,
              );
            case '/settings':
              return MaterialPageRoute(
                builder: (context) => const SettingsScreen(),
                settings: settings,
              );
            case '/reports':
              return MaterialPageRoute(
                builder: (context) => const ReportsScreen(),
                settings: settings,
              );
            default:
              return MaterialPageRoute(
                builder: (context) => const AuthSplash(),
                settings: settings,
              );
          }
        },
      ),
    );
  }
}
