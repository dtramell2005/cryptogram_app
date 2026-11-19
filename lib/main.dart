import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:cryptogram_app/screens/learn_fba_page.dart';
import 'package:cryptogram_app/screens/welcome_screen.dart';
import 'package:cryptogram_app/screens/achievements_page.dart';
import 'package:cryptogram_app/screens/profile_screen.dart';
import 'package:cryptogram_app/screens/user_list_screen.dart';
import 'package:cryptogram_app/screens/login_screen.dart';
import 'package:cryptogram_app/screens/register_screen.dart';
import 'package:cryptogram_app/screens/auth_wrapper.dart';
import 'package:cryptogram_app/screens/home_screen.dart';
import 'package:cryptogram_app/screens/puzzle_screen.dart' as puzzle;
import 'package:cryptogram_app/screens/puzzle_selection_screen.dart';
import 'package:cryptogram_app/services/puzzle_service.dart';
import 'package:cryptogram_app/services/payment_service.dart';
import 'package:cryptogram_app/services/ad_service.dart';
import 'package:provider/provider.dart';
import 'package:cryptogram_app/core/data/user.dart';
import 'package:cryptogram_app/core/provider/user_provider.dart';
import 'package:cryptogram_app/services/navigation_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  MobileAds.instance.initialize();

  try {
    await PaymentService.initialize();
    debugPrint('✅ Payment service initialized successfully');
  } catch (e) {
    debugPrint('⚠️ Payment service initialization failed: $e');
  }

  try {
    await AdService.instance.initialize();
    debugPrint('✅ Ad service initialized successfully');
  } catch (e) {
    debugPrint('⚠️ Ad service initialization failed: $e');
  }

  _initializePlatformSpecificFeatures();

  final achievementService = AchievementService();
  await achievementService.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => achievementService), // Use create, not value, for dynamic ChangeNotifier
      ],
      child: const CryptogramApp(),
    ),
  );
}

void _initializePlatformSpecificFeatures() {
  // Add platform-specific initialization code here if needed.
}

class CryptogramApp extends StatelessWidget {
  const CryptogramApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: NavigationService.navigatorKey,
      title: 'CRYPTOGRAM: THE FBA EDITION',
      theme: _buildAppTheme(),
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.mouse,
          PointerDeviceKind.touch,
          PointerDeviceKind.stylus,
          PointerDeviceKind.unknown,
        },
      ),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final userTextScale = mediaQuery.textScaler.scale(1.0);
        final finalScaleFactor = 1.0 * userTextScale;

        // Use const for static fallback container
        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(finalScaleFactor),
            boldText: mediaQuery.boldText,
            accessibleNavigation: mediaQuery.accessibleNavigation,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const AuthWrapper(),
      onGenerateRoute: (settings) => _generateRoute(settings),
    );
  }

  ThemeData _buildAppTheme() {
    return ThemeData(
      primarySwatch: Colors.green,
      fontFamily: 'Roboto',
      scaffoldBackgroundColor: Colors.grey[100],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.green[900],
        titleTextStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green[800],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
        bodyLarge: TextStyle(
          fontSize: 14,
          color: Colors.black87,
        ),
      ),
    );
  }

  Route _fadeTransitionRoute(Widget child, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, animation, secondaryAnimation) => child,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }

  Route _slideTransitionRoute(Widget child, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (_, animation, secondaryAnimation) => child,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.ease;

        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }

  Route<dynamic>? _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _fadeTransitionRoute(const AuthWrapper(), settings);
      case '/welcome':
        return _fadeTransitionRoute(const WelcomeScreen(), settings);
      case '/home':
        return _fadeTransitionRoute(const HomeScreen(), settings);
      case '/login':
        return _slideTransitionRoute(const LoginScreen(), settings);
      case '/register':
        return _slideTransitionRoute(const RegisterScreen(), settings);
      case '/profile':
        return _fadeTransitionRoute(const ProfileScreen(), settings);
      case '/achievements':
        return _fadeTransitionRoute(const AchievementsPage(), settings);
      case '/learn':
        return _fadeTransitionRoute(const LearnFBAPage(), settings);
      case '/learn-fba':
        return _fadeTransitionRoute(const LearnFBAPage(), settings);
      case '/puzzles':
        return _fadeTransitionRoute(const PuzzleSelectionScreen(), settings);
      case '/puzzle-selection':
        return _fadeTransitionRoute(const PuzzleSelectionScreen(), settings);
      case '/puzzle':
        debugPrint('🚀 MAIN.DART: /puzzle route called');
        final args = settings.arguments;
        debugPrint('🚀 MAIN.DART: arguments = $args');
        if (args is Map<String, dynamic>) {
          debugPrint('🚀 MAIN.DART: Valid arguments map');
          debugPrint('🚀 MAIN.DART: category = ${args['category']}');
          debugPrint('🚀 MAIN.DART: difficulty = ${args['difficulty']}');
          debugPrint('🚀 MAIN.DART: puzzleData = ${args['puzzleData']}');
          return _fadeTransitionRoute(
            puzzle.PuzzleScreen(
              category: args['category'] as String?,
              difficulty: args['difficulty'] as String? ?? 'Medium',
              puzzleData: args['puzzleData'] as PuzzleData?,
            ),
            settings,
          );
        }
        debugPrint('🚀 MAIN.DART: No arguments, using default PuzzleScreen');
        return _fadeTransitionRoute(const puzzle.PuzzleScreen(), settings);
      case '/user-list':
        return _fadeTransitionRoute(UserListScreen(username: '', gender: '', user: User.empty()), settings);
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
          settings: settings,
        );
    }
  }
}