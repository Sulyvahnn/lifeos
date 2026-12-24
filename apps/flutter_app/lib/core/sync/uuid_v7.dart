import 'dart:math';

/// Stateful monotonic RFC 9562 UUIDv7 generator.
///
/// IDs are time-ordered and strictly monotonically increasing even when
/// thousands of IDs are generated inside the same millisecond.
class UuidV7 {
  UuidV7({
    int Function()? nowMs,
    Random? random,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch),
       _random = random ?? Random.secure();

  static final RegExp _uuidV7Pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  static const int _maxSeq = 0x0FFF;

  final int Function() _nowMs;
  final Random _random;

  int _lastTimestampMs = -1;
  int _seq = 0;

  /// Generates the next canonical lowercase UUIDv7 string.
  String generate() {
    final now = _nowMs();
    if (now > _lastTimestampMs) {
      _lastTimestampMs = now;
      // Leave headroom in the 12-bit monotonic sequence field for bursts.
      _seq = _random.nextInt(1 << 10);
    } else {
      _seq += 1;
      if (_seq > _maxSeq) {
        _lastTimestampMs += 1;
        _seq = 0;
      }
    }

    final ts = _lastTimestampMs;
    final bytes = List<int>.filled(16, 0);

    // 48-bit big-endian Unix timestamp in milliseconds. Uses integer division
    // and modulo instead of bitwise shifts so dart2js never truncates past 32 bits.
    bytes[0] = (ts ~/ 0x10000000000) % 0x100;
    bytes[1] = (ts ~/ 0x100000000) % 0x100;
    bytes[2] = (ts ~/ 0x1000000) % 0x100;
    bytes[3] = (ts ~/ 0x10000) % 0x100;
    bytes[4] = (ts ~/ 0x100) % 0x100;
    bytes[5] = ts % 0x100;

    // Version 7 (0111) + high 4 bits of monotonic 12-bit rand_a counter.
    bytes[6] = 0x70 | ((_seq >> 8) & 0x0F);
    bytes[7] = _seq & 0xFF;

    // Variant 10xx + 62 bits of randomness.
    bytes[8] = 0x80 | _random.nextInt(0x40);
    for (var i = 9; i < 16; i++) {
      bytes[i] = _random.nextInt(256);
    }

    return _format(bytes);
  }

  /// Validates canonical lowercase RFC 9562 UUIDv7 syntax.
  static bool isValid(String value) => _uuidV7Pattern.hasMatch(value);

  /// Extracts the embedded 48-bit Unix epoch millisecond timestamp.
  static int extractTimestampMs(String uuid) {
    if (!isValid(uuid)) {
      throw FormatException('Invalid UUIDv7 string.', uuid);
    }
    final hex = uuid.substring(0, 8) + uuid.substring(9, 13);
    return int.parse(hex, radix: 16);
  }

  static String _format(List<int> bytes) {
    final buffer = StringBuffer();
    for (var i = 0; i < bytes.length; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) {
        buffer.write('-');
      }
      buffer.write(bytes[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
