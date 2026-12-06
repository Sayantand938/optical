import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../../core/core.dart';

/// Salted PBKDF2-HMAC-SHA256. The result is a self-describing string
/// `pbkdf2-sha256$<iterations>$<salt b64>$<hash b64>`, so the iteration
/// count can be raised later without breaking existing hashes.
class PasswordHasher {
  const PasswordHasher({
    this.iterations = SecurityConfig.passwordHashIterations,
  });

  final int iterations;

  static const _saltLength = 16;
  static const _keyLength = 32;
  static const _prefix = 'pbkdf2-sha256';

  Future<String> hash(String password) {
    final iters = iterations;
    final salt = _randomBytes(_saltLength);
    // Runs off the UI isolate: 100k+ HMAC rounds in Dart takes a moment.
    return Isolate.run(() {
      final key = _pbkdf2(utf8.encode(password), salt, iters, _keyLength);
      return '$_prefix\$$iters\$${base64.encode(salt)}\$${base64.encode(key)}';
    });
  }

  Future<bool> verify(String password, String encoded) {
    final parts = encoded.split(r'$');
    if (parts.length != 4 || parts[0] != _prefix) return Future.value(false);
    final iters = int.tryParse(parts[1]);
    if (iters == null || iters < 1) return Future.value(false);
    final Uint8List salt, expected;
    try {
      salt = base64.decode(parts[2]);
      expected = base64.decode(parts[3]);
    } on FormatException {
      return Future.value(false);
    }
    return Isolate.run(() {
      final actual = _pbkdf2(
        utf8.encode(password),
        salt,
        iters,
        expected.length,
      );
      return _constantTimeEquals(actual, expected);
    });
  }

  static Uint8List _randomBytes(int n) {
    final rnd = Random.secure();
    return Uint8List.fromList(List.generate(n, (_) => rnd.nextInt(256)));
  }
}

bool _constantTimeEquals(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a[i] ^ b[i];
  }
  return diff == 0;
}

Uint8List _pbkdf2(List<int> password, List<int> salt, int iterations, int len) {
  final hmac = Hmac(sha256, password);
  const blockSize = 32; // SHA-256 output
  final blocks = (len + blockSize - 1) ~/ blockSize;
  final out = BytesBuilder();
  for (var block = 1; block <= blocks; block++) {
    var u = hmac.convert([
      ...salt,
      (block >> 24) & 0xff,
      (block >> 16) & 0xff,
      (block >> 8) & 0xff,
      block & 0xff,
    ]).bytes;
    final t = List<int>.from(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < t.length; j++) {
        t[j] ^= u[j];
      }
    }
    out.add(t);
  }
  return Uint8List.fromList(out.toBytes().sublist(0, len));
}
