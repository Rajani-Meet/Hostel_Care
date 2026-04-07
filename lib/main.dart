import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_care/app.dart';
import 'package:hostel_care/providers/auth_provider.dart';
import 'package:hostel_care/providers/complaint_provider.dart';
import 'package:hostel_care/providers/notification_provider.dart';
import 'package:hostel_care/providers/theme_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase with error handling
  try {
    await Supabase.initialize(
      url: 'https://ebrqnaxtnfeywobnyofk.supabase.co',
      anonKey: 'sb_publishable_zlvME36j_3v4KftRhh941w_BHkp32LO',
    );
  } catch (e) {
    debugPrint('Supabase initialization failed: $e');
  }

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ComplaintProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const HostelCareApp(),
    ),
  );
}
