import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/coupon_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home/main_shell_screen.dart';
import 'package:pandeglangtrip_mobile/screens/pengelola/dashboard_pengelola_page.dart';
import 'services/api_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiService = ApiService();
  runApp(PandeglangTripApp(apiService: apiService));
}

class PandeglangTripApp extends StatelessWidget {
  final ApiService apiService;
  const PandeglangTripApp({super.key, required this.apiService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: apiService),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(apiService)..bootstrap(),
        ),
        ChangeNotifierProvider(create: (_) => CatalogProvider(apiService)),
        ChangeNotifierProvider(create: (_) => BookingProvider(apiService)),
        ChangeNotifierProvider(create: (_) => CouponProvider(apiService)),
      ],
      child: MaterialApp(
        title: 'PandeglangTrip · Perjalanan yang berkesan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.initialized) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = auth.user;

    if (user == null) {
      return const LoginScreen();
    }

    if (user.isPengelola) {
      return const DashboardPengelolaPage();
    }

    if (user.isWisatawan) {
      return const MainShellScreen();
    }

    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => auth.logout(),
          child: const Text('Akun tidak didukung. Keluar'),
        ),
      ),
    );
  }
}
