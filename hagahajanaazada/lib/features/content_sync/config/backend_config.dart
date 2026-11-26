/// Backend settings, injected at build time with `--dart-define` (see
/// `.env.example` and docs/DEPLOYMENT.md). Only the public anon key belongs
/// here — never the service-role key.
class BackendConfig {
  const BackendConfig({
    required this.url,
    required this.anonKey,
    this.signingPublicKey,
    this.requestTimeout = const Duration(seconds: 20),
    this.maxDownloadBytes = 20 * 1024 * 1024,
    this.maxAttempts = 3,
    this.initialBackoff = const Duration(seconds: 2),
  });

  final String url;
  final String anonKey;

  /// Base64 Ed25519 public key that release packages must be signed with.
  final String? signingPublicKey;

  final Duration requestTimeout;
  final int maxDownloadBytes;
  final int maxAttempts;
  final Duration initialBackoff;

  static const String _url = String.fromEnvironment('SUPABASE_URL');
  static const String _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _signingKey = String.fromEnvironment('CONTENT_SIGNING_PUBLIC_KEY');

  /// `null` when the build has no backend configured: the app then works
  /// entirely from the bundled content and shows "updates not configured".
  static BackendConfig? get fromEnvironment {
    if (_url.isEmpty || _anonKey.isEmpty || !_url.startsWith('https://')) return null;
    return const BackendConfig(
      url: _url,
      anonKey: _anonKey,
      signingPublicKey: _signingKey == '' ? null : _signingKey,
    );
  }
}
