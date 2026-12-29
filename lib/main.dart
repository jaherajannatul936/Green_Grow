import 'package:flutter/material.dart';
import 'package:green_grow/screens/login.dart';
import 'package:green_grow/screens/role_based_home.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SupabaseConfig.validate();
  await Supabase.initialize(
    url: SupabaseConfig.url,
    // supabase_flutter 2.12 names this parameter `anonKey`; Supabase's
    // publishable client keys are passed through the same public-key slot.
    anonKey: SupabaseConfig.publishableKey,
  );

  // Older builds could save a valid Auth session but fail while creating the
  // matching public profile. Repair it on restored sessions as well as login.
  final client = Supabase.instance.client;
  if (client.auth.currentSession != null) {
    try {
      await client.rpc('ensure_my_profile').timeout(const Duration(seconds: 8));
    } catch (error) {
      // Do not prevent the app from opening if the database is temporarily
      // offline. The failure is logged for diagnosis.
      debugPrint('Startup profile repair skipped: $error');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenGrow',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00A844)),
        useMaterial3: true,
      ),
      // Restore the correct interface for the signed-in account's role.
      home: Supabase.instance.client.auth.currentSession == null
          ? const LoginScreen()
          : const RoleBasedHome(),
    );
  }
}
