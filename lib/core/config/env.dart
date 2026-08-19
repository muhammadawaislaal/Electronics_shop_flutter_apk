/// Supabase project configuration.
///
/// Values are compiled in directly since this is a mobile/desktop app
/// using the public anon/publishable key, which is safe to ship client-side
/// (access is enforced by RLS policies, not by hiding this key).
class Env {
  static const String supabaseUrl = 'https://jbhipygbbwqbdgvurdou.supabase.co';
  static const String supabaseAnonKey =
      'sb_publishable_RGxgCn7jonoPTU1zEKjHvg_WsyFTxgI';
}
