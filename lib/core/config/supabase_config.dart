/// Shared Supabase project of the team.
///
/// P1 creates the project and pastes the real values here (Project Settings ->
/// API). Until then the app runs fully offline: every repository falls back to
/// the local sqflite cache when a Supabase call fails.
class SupabaseConfig {
  SupabaseConfig._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project-ref.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'public-anon-key-placeholder',
  );

  /// True once real credentials have been configured.
  static bool get isConfigured => !supabaseUrl.contains('your-project-ref');
}
