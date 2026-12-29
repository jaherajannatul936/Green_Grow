import 'package:flutter/material.dart';
import 'package:green_grow/admin/admin_home.dart';
import 'package:green_grow/screens/login.dart';
import 'package:green_grow/user/home.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RoleBasedHome extends StatefulWidget {
  const RoleBasedHome({super.key});

  @override
  State<RoleBasedHome> createState() => _RoleBasedHomeState();
}

class _RoleBasedHomeState extends State<RoleBasedHome> {
  late Future<Widget> _destination;
  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _destination = _loadDestination();
  }

  Future<Widget> _loadDestination() async {
    final user = supabase.auth.currentUser;
    if (user == null) return const LoginScreen();

    final userRecord = await supabase
        .from('users')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();

    final role = userRecord?['role'];
    if (role == 'admin') return const AdminHomeScreen();
    if (role == 'user') return const HomeScreen();
    throw StateError('No valid role is configured for this account.');
  }

  void _retry() {
    setState(() => _destination = _loadDestination());
  }

  Future<void> _signOut() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    setState(() => _destination = Future.value(const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _destination,
      builder: (context, snapshot) {
        if (snapshot.hasData) return snapshot.data!;
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Could not determine your account role. Check your connection and try again.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextButton(onPressed: _retry, child: const Text('Retry')),
                    TextButton(
                      onPressed: _signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
