import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/datasources/local_auth_source.dart';
import 'data/datasources/local_favorite_source.dart';
import 'data/datasources/local_food_source.dart';
import 'data/models/food_model.dart';
import 'logic/auth_provider.dart';
import 'logic/favorite_provider.dart';
import 'logic/food_provider.dart';
import 'logic/search_provider.dart';
import 'logic/theme_provider.dart';
import 'presentation/navigation/main_navigation_bar.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/detail/food_detail_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NusaFoodApp());
}

/// Root widget configuring providers, dynamic theme, and static route definitions.
class NusaFoodApp extends StatelessWidget {
  final AuthProvider? authProvider;
  final FoodProvider? foodProvider;
  final FavoriteProvider? favoriteProvider;
  final SearchProvider? searchProvider;
  final ThemeProvider? themeProvider;

  const NusaFoodApp({
    super.key,
    this.authProvider,
    this.foodProvider,
    this.favoriteProvider,
    this.searchProvider,
    this.themeProvider,
  });

  @override
  Widget build(BuildContext context) {
    final foodSource = LocalFoodSource();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => themeProvider ?? ThemeProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => authProvider ?? AuthProvider(
            localAuthSource: LocalAuthSource(),
          ),
        ),
        ChangeNotifierProvider<FoodProvider>(
          create: (_) => foodProvider ?? (FoodProvider(
            foodSource: foodSource,
          )..loadFoods()),
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (_) => favoriteProvider ?? FavoriteProvider(
            favoriteSource: LocalFavoriteSource(),
            foodSource: foodSource,
          ),
        ),
        ChangeNotifierProvider<SearchProvider>(
          create: (_) => searchProvider ?? SearchProvider(
            foodSource: foodSource,
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp(
            title: 'Nusa Food',
            debugShowCheckedModeBanner: false,
            themeMode: theme.themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            initialRoute: '/splash',
            routes: {
              '/splash': (context) => const SplashScreen(),
              '/onboarding': (context) => const OnboardingScreen(),
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/main': (context) => const MainNavigationScaffold(),
              '/home': (context) => const MainNavigationScaffold(),
            },
            onGenerateRoute: (settings) {
              if (settings.name == '/detail') {
                final food = settings.arguments as FoodModel?;
                return MaterialPageRoute(
                  builder: (context) => FoodDetailScreen(food: food),
                );
              }
              return null;
            },
          );
        },
      ),
    );
  }
}

/// Legacy smoke test widget preserved for existing test harness.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _counter = 0;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(child: Text('$_counter')),
        floatingActionButton: FloatingActionButton(
          onPressed: () => setState(() => _counter++),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
