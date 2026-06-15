import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// ROUTES
import 'core/constants/routes_name.dart';

/// STORAGE
import 'core/storage/app_preferences.dart';

/// SERVICES
import 'core/services/notification_service.dart';

/// THEME
import 'core/theme/app_theme.dart';

/// PROVIDERS
import 'core/provider/progress_provider.dart';
import 'core/provider/theme_provider.dart';

/// ONBOARDING
import 'features/onboarding/screens/splash.dart';
import 'features/onboarding/screens/onboarding.dart';

/// AUTH
import 'features/registration/screens/login.dart';
import 'features/registration/screens/signup.dart';
import 'features/registration/screens/forget.dart';

/// COLLECT DATA
import 'features/collect_data/screens/collect_data_screen.dart';

/// MAIN NAVIGATION
import 'features/navigation/screens/main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppPreferences.init();
  await NotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ProgressProvider()),
      ],
      child: const NutriPulse(),
    ),
  );
}

class NutriPulse extends StatelessWidget {
  const NutriPulse({super.key});

  @override
  Widget build(BuildContext context) {
    // context.watch rebuilds MaterialApp whenever ThemeProvider notifies,
    // which is the only correct way to switch themes at runtime.
    final themeMode = context.watch<ThemeProvider>().themeMode;

    return MaterialApp(
      debugShowCheckedModeBanner: false,

      // Both themes are always registered; Flutter picks the right one
      // based on themeMode (and falls back to the system setting for .system).
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,

      initialRoute: RoutesName.splash,

      routes: {
        RoutesName.splash:         (context) => const SplashScreen(),
        RoutesName.onboarding:     (context) => const OnboardingScreen(),
        RoutesName.login:          (context) => const LoginScreen(),
        RoutesName.signup:         (context) => const SignupScreen(),
        RoutesName.forgotPassword: (context) => const ForgotPasswordScreen(),
        RoutesName.collectData:    (context) => const CollectDataScreen(),
        RoutesName.home:           (context) => const MainScreen(),
      },
    );
  }
}
