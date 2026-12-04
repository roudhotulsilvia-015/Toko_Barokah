import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/login_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'services/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://gchgyjauueuxgbjvmcgs.supabase.co',
    publishableKey: 'sb_publishable_kOTC2GbYcWFXsL7F37JSWQ_eKkW1skQ',
  );
  AppStore.mulaiRealtime();
  runApp(const TokoBarokahApp());
}

class TokoBarokahApp extends StatelessWidget {
  const TokoBarokahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toko Barokah POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(nextScreen: LoginScreen()),
    );
  }
}