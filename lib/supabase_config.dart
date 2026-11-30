import 'package:flutter/foundation.dart';

/// GreenGrow client configuration.
/// Supply the new project's URL at build time:
/// flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co
/// The publishable key is public by design. Protect data with RLS policies.
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://psilxzyprefqdaiylpks.supabase.co',
  );
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_Zjd85jL0ZW4ruC7eKd-JDQ_zoylcgge',
  );

  static bool get isConfigured =>
      url.startsWith('https://') &&
      !url.contains('YOUR_NEW_PROJECT_ID') &&
      publishableKey.startsWith('sb_publishable_');

  static void validate() {
    if (!isConfigured) {
      throw StateError(
        'Supabase is not configured. Set SUPABASE_URL to your new project URL.',
      );
    }
    if (kDebugMode) debugPrint('GreenGrow Supabase configuration loaded.');
  }
}
