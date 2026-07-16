import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'package:provider/provider.dart';
import 'core/providers/user_provider.dart';
import 'core/providers/favorites_provider.dart';
import 'core/providers/property_provider.dart';
import 'core/providers/tenant_provider.dart';
import 'core/providers/subscription_provider.dart';
import 'core/providers/notifications_provider.dart';
import 'core/services/api_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load the stored JWT into the API client before anything renders.
  await ApiClient.instance.loadToken();

  final prefs = await SharedPreferences.getInstance();
  final hasCompletedOnboarding =
      prefs.getBool(AppConstants.onboardingKey) ?? false;
  final isLoggedIn = prefs.getString('user_token') != null;

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => FavoritesProvider()),
        ChangeNotifierProvider(create: (_) => PropertyProvider()),
        ChangeNotifierProvider(create: (_) => TenantProvider()),
        ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
        ChangeNotifierProvider(create: (_) => NotificationsProvider()),
      ],
      child: BRGPrimeApp(
        hasCompletedOnboarding: hasCompletedOnboarding,
        isLoggedIn: isLoggedIn,
      ),
    ),
  );
}

class BRGPrimeApp extends StatelessWidget {
  final bool hasCompletedOnboarding;
  final bool isLoggedIn;

  const BRGPrimeApp({
    super.key,
    required this.hasCompletedOnboarding,
    required this.isLoggedIn,
  });

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.createRouter(hasCompletedOnboarding, isLoggedIn);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
