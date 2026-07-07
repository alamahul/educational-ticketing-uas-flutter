import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'core/api_client.dart';
import 'core/app_router.dart';
import 'providers/auth_provider.dart';

import 'services/catalogue_service.dart';
import 'services/order_service.dart';
import 'services/ticket_service.dart';
import 'services/payment_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final apiClient = ApiClient();
  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<CatalogueService>(create: (context) => CatalogueService(context.read<ApiClient>())),
        Provider<OrderService>(create: (context) => OrderService(context.read<ApiClient>())),
        Provider<TicketService>(create: (context) => TicketService(context.read<ApiClient>())),
        Provider<PaymentService>(create: (context) => PaymentService(context.read<ApiClient>())),
        ChangeNotifierProvider(
          create: (context) => AuthProvider(context.read<ApiClient>()),
        ),
      ],
      child: const TiketingApp(),
    ),
  );
}

class TiketingApp extends StatelessWidget {
  const TiketingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: appRouter,
      title: 'Educational Ticketing',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<AuthProvider>();
    await auth.checkAuth();
    if (!mounted) return;
    if (auth.isAuthenticated) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

