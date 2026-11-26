import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

import '../../../core/localization/app_language.dart';
import '../../content/domain/content_enums.dart';
import 'content_package.dart';

/// Why a package was rejected. Shown in logs only; the user sees a short
/// localized message.
class IntegrityIssue {
  const IntegrityIssue(this.code, this.detail);
  final String code;
  final String detail;

  @override
  String toString() => '$code: $detail';
}

class IntegrityException implements Exception {
  IntegrityException(this.issues);
  final List<IntegrityIssue> issues;

  @override
  String toString() => 'IntegrityException(${issues.take(5).join('; ')})';
}

/// Checks a content package before it may be installed:
/// * bytes match the published sha-256 checksum,
/// * the release is signed with the publisher's Ed25519 key,
/// * the package parses with no invalid item,
/// * every item and asset is approved (release builds),
/// * every item has its required translations and references resolve,
/// * every illustration is listed with a checksum.
class ContentIntegrityValidator {
  const ContentIntegrityValidator({required this.requireApproved, this.signingPublicKey});

  /// `true` in release builds: drafts are never installed.
  final bool requireApproved;

  /// Base64 Ed25519 public key. When `null`, remote packages are refused.
  final String? signingPublicKey;

  static String sha256Hex(List<int> bytes) => crypto.sha256.convert(bytes).toString();

  /// Message the release tool signs.
  static List<int> signedMessage(int version, String checksum) =>
      utf8.encode('hagaha-content:v$version:$checksum');

  /// Verifies checksum and signature of downloaded bytes.
  Future<void> verifyRelease({
    required Uint8List bytes,
    required int version,
    required String checksum,
    required String? signature,
  }) async {
    final issues = <IntegrityIssue>[];
    final actual = sha256Hex(bytes);
    if (actual != checksum) {
      issues.add(IntegrityIssue('checksum', 'expected $checksum, got $actual'));
    }
    final key = signingPublicKey;
    if (key == null || key.isEmpty) {
      issues.add(const IntegrityIssue('signature', 'no signing key configured in this build'));
    } else if (signature == null || signature.isEmpty) {
      issues.add(const IntegrityIssue('signature', 'release is not signed'));
    } else {
      bool ok;
      try {
        ok = await Ed25519().verify(
          signedMessage(version, checksum),
          signature: Signature(
            base64.decode(signature),
            publicKey: SimplePublicKey(base64.decode(key), type: KeyPairType.ed25519),
          ),
        );
      } on FormatException {
        ok = false;
      }
      if (!ok) issues.add(const IntegrityIssue('signature', 'invalid signature'));
    }
    if (issues.isNotEmpty) throw IntegrityException(issues);
  }

  /// Validates the parsed package content. Throws [IntegrityException].
  void validatePackage(ContentPackage package, {int? expectedVersion}) {
    final issues = <IntegrityIssue>[];
    void add(String code, String detail) => issues.add(IntegrityIssue(code, detail));

    if (expectedVersion != null && package.version != expectedVersion) {
      add('version', 'package says ${package.version}, release says $expectedVersion');
    }

    // No invalid items: an update is installed completely or not at all.
    for (final e in package.library.errors) {
      add('parse', 'content ${e.itemId}: ${e.message}');
    }
    for (final m in package.modules.values) {
      for (final e in m.errors) {
        add('parse', '${m.kind.key} ${e.itemId}: ${e.message}');
      }
    }

    final mediaIds = <String>{};
    for (final media in package.media) {
      if (!mediaIds.add(media.id)) add('media', 'duplicate media id ${media.id}');
    }

    final ids = <String>{};
    for (final item in package.allItems) {
      if (!ids.add(item.id)) add('duplicate', item.id);
      for (final lang in AppLanguage.values) {
        if (!item.title.has(lang)) add('translation', '${item.id}: title.${lang.code} missing');
        if (!item.explanation.has(lang)) {
          add('translation', '${item.id}: explanation.${lang.code} missing');
        }
      }
      if (item.arabicOriginal != null) {
        for (final lang in [AppLanguage.somali, AppLanguage.english]) {
          if (!item.translation.has(lang)) {
            add('translation', '${item.id}: translation.${lang.code} missing');
          }
        }
      }
      for (final ref in item.references) {
        if (ref.source.availableLanguages.isEmpty) add('reference', '${item.id}: empty source');
      }
      final ill = item.illustrationAsset;
      if (ill != null && !mediaIds.contains(ill)) add('media', '${item.id}: $ill not in package');
      if (requireApproved && item.verification != VerificationStatus.approved) {
        add('approval', '${item.id} is ${item.verification.key}');
      }
    }

    for (final m in package.modules.values) {
      if (requireApproved && !m.productionReady) {
        add('approval', '${m.kind.key} not productionReady');
      }
      for (final e in m.equipment) {
        for (final lang in AppLanguage.values) {
          if (!e.name.has(lang)) add('translation', '${e.id}: name.${lang.code} missing');
        }
        final ill = e.illustrationAsset;
        if (ill != null && !mediaIds.contains(ill)) add('media', '${e.id}: $ill not in package');
        if (requireApproved && e.verification != VerificationStatus.approved) {
          add('approval', '${e.id} is ${e.verification.key}');
        }
      }
    }

    if (issues.isNotEmpty) throw IntegrityException(issues);
  }
}
