import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/backend_config.dart';

/// A published release as listed by `published_content_versions`.
class RemoteRelease {
  const RemoteRelease({
    required this.version,
    required this.packagePath,
    required this.checksum,
    required this.signature,
    required this.minAppVersion,
    required this.withdrawn,
  });

  final int version;
  final String packagePath;
  final String checksum;
  final String? signature;
  final String minAppVersion;
  final bool withdrawn;

  static RemoteRelease fromJson(Map<String, dynamic> json) => RemoteRelease(
    version: json['version_number'] as int,
    packagePath: json['package_path'] as String,
    checksum: json['checksum'] as String,
    signature: json['signature'] as String?,
    minAppVersion: json['min_app_version'] as String? ?? '1.0.0',
    withdrawn: json['publication_status'] == 'withdrawn',
  );
}

class RemoteException implements Exception {
  RemoteException(this.message, {this.retryable = true});
  final String message;
  final bool retryable;

  @override
  String toString() => 'RemoteException($message)';
}

/// Read-only access to published releases. Never sees drafts: the public
/// key can only read the published view and the public bucket (RLS).
abstract interface class RemoteDataSource {
  /// All published and withdrawn releases, newest first.
  Future<List<RemoteRelease>> releases();

  /// Downloads a public Storage object. [onProgress] gets 0..1.
  Future<Uint8List> download(String path, {void Function(double)? onProgress});

  /// Cheap request proving the backend (not just the network) is reachable.
  Future<bool> ping();
}

class SupabaseRemoteDataSource implements RemoteDataSource {
  SupabaseRemoteDataSource(this.config, {http.Client? client}) : _client = client ?? http.Client();

  final BackendConfig config;
  final http.Client _client;

  static const String bucket = 'content-releases';

  Map<String, String> get _headers => {
    'apikey': config.anonKey,
    'Authorization': 'Bearer ${config.anonKey}',
  };

  Uri _rest(String query) => Uri.parse('${config.url}/rest/v1/$query');
  Uri _object(String path) => Uri.parse('${config.url}/storage/v1/object/public/$bucket/$path');

  @override
  Future<bool> ping() async {
    try {
      final res = await _client
          .get(_rest('published_content_versions?select=version_number&limit=1'), headers: _headers)
          .timeout(config.requestTimeout);
      return res.statusCode == 200;
    } on Exception {
      return false;
    }
  }

  @override
  Future<List<RemoteRelease>> releases() async {
    final http.Response res;
    try {
      res = await _client
          .get(
            _rest(
              'published_content_versions?select=version_number,package_path,checksum,'
              'signature,min_app_version,publication_status&order=version_number.desc&limit=20',
            ),
            headers: _headers,
          )
          .timeout(config.requestTimeout);
    } on TimeoutException {
      throw RemoteException('timeout');
    } on Exception catch (e) {
      throw RemoteException('network: $e');
    }
    if (res.statusCode != 200) {
      throw RemoteException('HTTP ${res.statusCode}', retryable: res.statusCode >= 500);
    }
    final decoded = jsonDecode(res.body);
    if (decoded is! List) throw RemoteException('unexpected response', retryable: false);
    return [for (final r in decoded.cast<Map<String, dynamic>>()) RemoteRelease.fromJson(r)];
  }

  @override
  Future<Uint8List> download(String path, {void Function(double)? onProgress}) async {
    final request = http.Request('GET', _object(path))..headers.addAll(_headers);
    final http.StreamedResponse res;
    try {
      res = await _client.send(request).timeout(config.requestTimeout);
    } on TimeoutException {
      throw RemoteException('timeout');
    } on Exception catch (e) {
      throw RemoteException('network: $e');
    }
    if (res.statusCode != 200) {
      throw RemoteException('HTTP ${res.statusCode} for $path', retryable: res.statusCode >= 500);
    }
    final total = res.contentLength;
    if (total != null && total > config.maxDownloadBytes) {
      throw RemoteException('file too large', retryable: false);
    }
    final builder = BytesBuilder(copy: false);
    try {
      // Stalls longer than the timeout abort the download (slow networks
      // are fine as long as data keeps arriving).
      await for (final chunk in res.stream.timeout(config.requestTimeout)) {
        builder.add(chunk);
        if (builder.length > config.maxDownloadBytes) {
          throw RemoteException('file too large', retryable: false);
        }
        if (total != null && total > 0) onProgress?.call(builder.length / total);
      }
    } on TimeoutException {
      throw RemoteException('download stalled');
    }
    if (total != null && builder.length != total) throw RemoteException('incomplete download');
    return builder.takeBytes();
  }
}
