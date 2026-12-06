import 'package:flutter_test/flutter_test.dart';
import 'package:optical/features/auth/data/password_hasher.dart';

void main() {
  const hasher = PasswordHasher(iterations: 1000);

  test('verifies the right password and rejects a wrong one', () async {
    final h = await hasher.hash('secret1');
    expect(await hasher.verify('secret1', h), isTrue);
    expect(await hasher.verify('secret2', h), isFalse);
  });

  test('salts: same password hashes differently', () async {
    expect(await hasher.hash('secret1'), isNot(await hasher.hash('secret1')));
  });

  test('encodes as a self-describing four-part string', () async {
    final h = await hasher.hash('x');
    expect(h.split(r'$'), hasLength(4));
    expect(h, startsWith(r'pbkdf2-sha256$1000$'));
  });

  test('garbage hashes never verify', () async {
    expect(await hasher.verify('x', 'nonsense'), isFalse);
    expect(await hasher.verify('x', r'pbkdf2-sha256$abc$!!$!!'), isFalse);
  });
}
