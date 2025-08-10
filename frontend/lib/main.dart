import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/complaint_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SachetApp());
}

class SachetApp extends StatelessWidget {
  const SachetApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
      ],
      child: MaterialApp(
        title: 'Sachet - Government Complaint Portal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF1A1A2E), // Deep Navy
          fontFamily: 'SF Pro Display', // iOS system font
          scaffoldBackgroundColor: const Color(0xFFF8F9FA), // Clean Off-White
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A1A2E),
            primary: const Color(0xFF1A1A2E), // Deep Navy
            secondary: const Color(0xFFD4AF37), // Elegant Gold
            tertiary: const Color(0xFF2E5266), // Slate Blue
            surface: const Color(0xFFFFFFFF), // Pure White
            error: const Color(0xFFDC3545), // Professional Red
            onPrimary: Colors.white,
            onSecondary: Colors.white,
            onSurface: const Color(0xFF2C2C2E), // Charcoal
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1A1A2E), // Deep Navy
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              fontFamily: 'SF Pro Display',
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          textTheme: const TextTheme(
            headlineLarge: TextStyle(
              fontFamily: 'SF Pro Display',
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A2E),
              letterSpacing: -0.5,
            ),
            headlineMedium: TextStyle(
              fontFamily: 'SF Pro Display',
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1A1A2E),
              letterSpacing: -0.3,
            ),
            bodyLarge: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: Color(0xFF2C2C2E),
              letterSpacing: -0.2,
            ),
            bodyMedium: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: 15,
              fontWeight: FontWeight.w400,
              color: Color(0xFF48484A),
              letterSpacing: -0.1,
            ),
            labelLarge: TextStyle(
              fontFamily: 'SF Pro Text',
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: Color(0xFF2C2C2E),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF1A1A2E),
              foregroundColor: Colors.white,
              elevation: 2,
              shadowColor: Color(0xFF1A1A2E).withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: TextStyle(
                fontFamily: 'SF Pro Text',
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ),
          cardTheme: const CardThemeData(
            elevation: 4,
            color: Color(0xFFFFFFFF), // Pure White
            shadowColor: Color(0x1A000000), // Subtle shadow
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFFE5E5EA)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFFE5E5EA)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Color(0xFF1A1A2E), width: 2),
            ),
            filled: true,
            fillColor: Color(0xFFFFFFFF),
            labelStyle: TextStyle(
              fontFamily: 'SF Pro Text',
              color: Color(0xFF48484A),
              fontSize: 17,
            ),
            hintStyle: TextStyle(
              fontFamily: 'SF Pro Text',
              color: Color(0xFF8E8E93),
              fontSize: 17,
            ),
          ),
        ),
        home: const SplashScreen(),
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
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    // Use post frame callback to avoid setState during build
    await Future.delayed(const Duration(milliseconds: 100));

    if (!mounted) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.checkAuthStatus();

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => authProvider.isLoggedIn
              ? const HomeScreen()
              : const LoginScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E), // Deep Navy
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Logo
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(
                Icons.location_city,
                size: 60,
                color: Colors.blueGrey.shade700,
              ),
            ),

            const SizedBox(height: 32),

            // App Name
            const Text(
              'Sachet',
              style: TextStyle(
                fontFamily: 'SF Pro Display',
                fontSize: 40,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -1.0,
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Government Complaint Portal',
              style: TextStyle(
                fontFamily: 'SF Pro Text',
                fontSize: 18,
                fontWeight: FontWeight.w400,
                color: Color(0xFFD4AF37), // Elegant Gold
                letterSpacing: 0.2,
              ),
            ),

            const SizedBox(height: 40),

            // Loading Indicator
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
