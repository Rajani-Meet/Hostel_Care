import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:hostel_care/models/complaint_model.dart';
import 'package:hostel_care/providers/theme_provider.dart';
import 'package:hostel_care/screens/login_screen.dart';
import 'package:hostel_care/screens/register_screen.dart';
import 'package:hostel_care/screens/home_screen.dart';
import 'package:hostel_care/screens/create_complaint_screen.dart';
import 'package:hostel_care/screens/admin_dashboard_screen.dart';
import 'package:hostel_care/screens/student_dashboard_screen.dart';
import 'package:hostel_care/screens/splash_screen.dart';
import 'package:hostel_care/screens/profile_screen.dart';
import 'package:hostel_care/screens/notifications_screen.dart';
import 'package:hostel_care/screens/manage_complaints_screen.dart';
import 'package:hostel_care/screens/manage_users_screen.dart';
import 'package:hostel_care/screens/reports_screen.dart';
import 'package:hostel_care/screens/complaint_detail_screen.dart';

// ─── Dynamic Design Tokens ───────────────────────────────────────
class AppColors {
  static bool _isDark = true;
  static void syncTheme(bool isDark) => _isDark = isDark;

  // Dynamic colors
  static Color get bg => _isDark ? const Color(0xFF060D1A) : const Color(0xFFF5F7FA);
  static Color get surface => _isDark ? const Color(0xFF0D1726) : const Color(0xFFFFFFFF);
  static Color get card => _isDark ? const Color(0xFF121E32) : const Color(0xFFFFFFFF);
  static Color get cardHover => _isDark ? const Color(0xFF182A44) : const Color(0xFFF0F2F5);
  static Color get inputFill => _isDark ? const Color(0xFF152035) : const Color(0xFFF0F2F5);
  static Color get accentDark => _isDark ? const Color(0xFF0A8FBD) : const Color(0xFF087AA3);
  static Color get textPrimary => _isDark ? const Color(0xFFF0F4F8) : const Color(0xFF1A1D26);
  static Color get textSecondary => _isDark ? const Color(0xFF8899AA) : const Color(0xFF5A6472);
  static Color get textMuted => _isDark ? const Color(0xFF5C6B7A) : const Color(0xFF9AA3AF);
  static Color get border => _isDark ? const Color(0xFF1C2D42) : const Color(0xFFE2E8F0);
  static Color get borderLight => _isDark ? const Color(0xFF243650) : const Color(0xFFCBD5E1);
  static LinearGradient get cardGradient => _isDark
      ? const LinearGradient(colors: [Color(0xFF141F33), Color(0xFF0F1926)], begin: Alignment.topLeft, end: Alignment.bottomRight)
      : const LinearGradient(colors: [Color(0xFFFFFFFF), Color(0xFFF8FAFC)], begin: Alignment.topLeft, end: Alignment.bottomRight);

  // Static constants (same in both themes)
  static const Color accent = Color(0xFF0DB9F2);
  static const Color accentGlow = Color(0x330DB9F2);
  static const Color open = Color(0xFF59B5F7);
  static const Color inProgress = Color(0xFFF7B955);
  static const Color resolved = Color(0xFF34D399);
  static const Color high = Color(0xFFEF6461);
  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFF0DB9F2), Color(0xFF0891D4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
}

class HostelCareApp extends StatelessWidget {
  const HostelCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isDark = themeProvider.isDarkMode;
        AppColors.syncTheme(isDark);

        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: AppColors.bg,
        ));

        return MaterialApp(
          title: 'Hostel Care',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          darkTheme: _buildTheme(Brightness.dark),
          theme: _buildTheme(Brightness.light),
          initialRoute: '/splash',
          routes: {
            '/splash': (_) => const SplashScreen(),
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/home': (_) => const HomeScreen(),
            '/admin-dashboard': (_) => const AdminDashboardScreen(),
            '/student-dashboard': (_) => const StudentDashboardScreen(),
            '/profile': (_) => const ProfileScreen(),
            '/notifications': (_) => const NotificationsScreen(),
            '/manage-complaints': (_) => const ManageComplaintsScreen(),
            '/manage-users': (_) => const ManageUsersScreen(),
            '/reports': (_) => const ReportsScreen(),
          },
          onGenerateRoute: (settings) {
            if (settings.name == '/create-complaint') {
              return MaterialPageRoute(builder: (_) => CreateComplaintScreen(complaint: settings.arguments as Complaint?));
            }
            if (settings.name == '/complaint-detail' && settings.arguments is Complaint) {
              return MaterialPageRoute(builder: (_) => ComplaintDetailScreen(complaint: settings.arguments as Complaint));
            }
            return null;
          },
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF060D1A) : const Color(0xFFF5F7FA);
    final surface = isDark ? const Color(0xFF0D1726) : const Color(0xFFFFFFFF);
    final card = isDark ? const Color(0xFF121E32) : const Color(0xFFFFFFFF);
    final textP = isDark ? const Color(0xFFF0F4F8) : const Color(0xFF1A1D26);
    final textM = isDark ? const Color(0xFF5C6B7A) : const Color(0xFF9AA3AF);
    final textS = isDark ? const Color(0xFF8899AA) : const Color(0xFF5A6472);
    final bdr = isDark ? const Color(0xFF1C2D42) : const Color(0xFFE2E8F0);
    final inp = isDark ? const Color(0xFF152035) : const Color(0xFFF0F2F5);
    const accent = Color(0xFF0DB9F2);
    final base = isDark ? ThemeData.dark() : ThemeData.light();

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: accent,
      colorScheme: ColorScheme(
        brightness: brightness, primary: accent, onPrimary: Colors.white,
        secondary: accent, onSecondary: Colors.white,
        surface: surface, onSurface: textP,
        error: const Color(0xFFEF6461), onError: Colors.white,
      ),
      cardTheme: CardThemeData(color: card, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg), side: BorderSide(color: bdr))),
      appBarTheme: AppBarTheme(
        backgroundColor: bg, elevation: 0, scrolledUnderElevation: 0, centerTitle: true,
        titleTextStyle: GoogleFonts.inter(color: textP, fontSize: 18, fontWeight: FontWeight.w700),
        iconTheme: IconThemeData(color: textP),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: inp,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: bdr)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide(color: bdr)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: const BorderSide(color: accent, width: 1.5)),
        hintStyle: GoogleFonts.inter(color: textM, fontSize: 14),
        prefixIconColor: textM, labelStyle: GoogleFonts.inter(color: textS),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: ElevatedButton.styleFrom(
        backgroundColor: accent, foregroundColor: Colors.white, elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.5),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(style: OutlinedButton.styleFrom(
        foregroundColor: textP, side: BorderSide(color: bdr),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        padding: const EdgeInsets.symmetric(vertical: 16),
      )),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: surface, selectedItemColor: accent, unselectedItemColor: textM, type: BottomNavigationBarType.fixed, elevation: 0,
      ),
      dialogTheme: DialogThemeData(backgroundColor: card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.xl))),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: card, contentTextStyle: GoogleFonts.inter(color: textP),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)), behavior: SnackBarBehavior.floating,
      ),
      textTheme: GoogleFonts.interTextTheme(base.textTheme).apply(bodyColor: textP, displayColor: textP),
      dividerColor: bdr,
      popupMenuTheme: PopupMenuThemeData(color: card, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md))),
    );
  }
}
