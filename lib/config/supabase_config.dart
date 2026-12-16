/// Public Supabase configuration for the My Buz client apps (Android & Windows).
/// Only the publishable key belongs here — never place a secret/service_role key
/// in client code.
class SupabaseConfig {
  SupabaseConfig._();

  static const String defaultUrl = 'https://abtdetqtrvdfcoodmtbe.supabase.co';
  static const String defaultPublishableKey =
      'sb_publishable_kk-9CQ0hycr5Ra9Yu5gNiA_38YkKEsN';

  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: defaultUrl,
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: defaultPublishableKey,
  );

  static const String regionLabel = 'Mumbai (ap-south-1)';
}
