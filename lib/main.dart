import 'package:flutter/material.dart';
import 'package:ghar_360_app/profile_screens/user_profile_screen.dart';
import 'package:ghar_360_app/properties_screens/properties_screen.dart';
import 'package:ghar_360_app/providers/property_provider.dart';
import 'package:ghar_360_app/providers/tour_provider.dart';
import 'package:ghar_360_app/providers/user_provider.dart';
import 'package:ghar_360_app/screens/auth/login_screen.dart';
import 'package:ghar_360_app/screens/home_screens/home_screen.dart';
import 'package:ghar_360_app/screens/splash_screen.dart';
import 'package:ghar_360_app/utils/app_colors.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final userProvider = UserProvider();
  await userProvider.initializeUser();
  runApp(
    MultiProvider(
      providers: [
        // Reuse the same instance that already loaded data from disk
        ChangeNotifierProvider.value(value: userProvider),
        ChangeNotifierProvider(create: (_) => PropertyProvider()),
        ChangeNotifierProvider(create: (_) => TourProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _showSplash = true;

  @override
  Widget build(BuildContext context) {
    final isAuthenticated = context.watch<UserProvider>().isAuthenticated;
    return MaterialApp(
      title: 'GHAR 360',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.secondary),
        // fontFamily: 'Montserrat',
        textTheme: GoogleFonts.playfairDisplayTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      home:
          _showSplash
              ? SplashScreen(
                onFinished: () => setState(() => _showSplash = false),
              )
              : (isAuthenticated ? const MyHomePage() : const LoginScreen()),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;

  // List of screens for the tabs
  final List<Widget> _pages = [
    const Center(child: HomeScreen()),
    const Center(child: PropertiesScreen()),
    const Center(child: UserProfileScreen()),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      // appBar: AppBar(
      //   backgroundColor: Colors.transparent,
      // elevation: 0,
      // centerTitle: true,
      // title: const Text(
      //   "GHAR 360",
      //   style: TextStyle(
      //     color: AppColors.secondary,
      //     fontWeight: FontWeight.bold,
      //     letterSpacing: 3,
      //   ),
      // ),
      // ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: _pages[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: AppColors.secondary.withOpacity(0.2),
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: AppColors.black,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          selectedItemColor: AppColors.secondary,
          unselectedItemColor: AppColors.textSecondary.withOpacity(0.5),
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'HOME',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.domain_outlined),
              activeIcon: Icon(Icons.domain),
              label: 'PROPERTIES',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'PROFILE',
            ),
          ],
        ),
      ),
    );
  }
}
