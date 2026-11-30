import 'package:flutter_test/flutter_test.dart';
import 'package:green_grow/supabase_config.dart';

void main() {
  test('Supabase client configuration points to the GreenGrow project', () {
    expect(SupabaseConfig.isConfigured, isTrue);
    expect(SupabaseConfig.url, 'https://psilxzyprefqdaiylpks.supabase.co');
    expect(SupabaseConfig.publishableKey, startsWith('sb_publishable_'));
  });
}
