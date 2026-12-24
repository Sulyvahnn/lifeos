import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/sync/uuid_v7.dart';

void main() {
  group('UuidV7', () {
    test('produces valid RFC 9562 version 7 UUIDs with embedded timestamp', () {
      const fixedNow = 1766581200123;
      final generator = UuidV7(
        nowMs: () => fixedNow,
        random: Random(42),
      );

      final id = generator.generate();
      expect(UuidV7.isValid(id), isTrue);
      expect(id[14], '7');
      expect('89ab'.contains(id[19]), isTrue);
      expect(UuidV7.extractTimestampMs(id), fixedNow);
    });

    test('stays strictly lexicographically monotonic across 5000 same-ms IDs', () {
      const fixedNow = 1766581200999;
      final generator = UuidV7(
        nowMs: () => fixedNow,
        random: Random(1234),
      );

      final seen = <String>{};
      String? previous;
      for (var i = 0; i < 5000; i++) {
        final next = generator.generate();
        expect(UuidV7.isValid(next), isTrue);
        expect(seen.add(next), isTrue, reason: 'Duplicate UUIDv7 at i=$i');
        if (previous != null) {
          expect(
            next.compareTo(previous),
            greaterThan(0),
            reason: 'UUIDv7 broke monotonicity at i=$i: $previous -> $next',
          );
        }
        previous = next;
      }
    });

    test('rejects non-v7 or malformed strings', () {
      expect(UuidV7.isValid('550e8400-e29b-41d4-a716-446655440000'), isFalse);
      expect(UuidV7.isValid('not-a-uuid'), isFalse);
      expect(
        () => UuidV7.extractTimestampMs('550e8400-e29b-41d4-a716-446655440000'),
        throwsFormatException,
      );
    });
  });
}
