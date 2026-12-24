import 'dart:math';

import 'package:meta/meta.dart';

/// Thrown when a remote HLC timestamp is ahead of local wall clock beyond the
/// allowed drift tolerance.
class HlcDriftException implements Exception {
  const HlcDriftException({
    required this.localPhysicalMs,
    required this.remotePhysicalMs,
    required this.maxDriftMs,
  });

  final int localPhysicalMs;
  final int remotePhysicalMs;
  final int maxDriftMs;

  @override
  String toString() =>
      'HlcDriftException: remote clock ($remotePhysicalMs ms) exceeds local '
      'clock ($localPhysicalMs ms) by more than $maxDriftMs ms.';
}

/// Thrown when the 16-bit logical counter overflows inside a single millisecond.
class HlcOverflowException implements Exception {
  const HlcOverflowException(this.physicalMs);

  final int physicalMs;

  @override
  String toString() =>
      'HlcOverflowException: logical counter overflow at $physicalMs ms.';
}

/// Immutable Hybrid Logical Clock timestamp formatted for deterministic
/// lexicographical sorting in SQLite `TEXT` columns:
/// `<YYYY-MM-DDTHH:MM:SS.mmmZ>-<4 uppercase hex counter>-<nodeId>`.
@immutable
class HlcTimestamp implements Comparable<HlcTimestamp> {
  HlcTimestamp({
    required this.physicalMs,
    required this.counter,
    required this.nodeId,
  }) {
    if (physicalMs < 0 || physicalMs > maxPhysicalMs) {
      throw RangeError.range(physicalMs, 0, maxPhysicalMs, 'physicalMs');
    }
    if (counter < 0 || counter > maxCounter) {
      throw RangeError.range(counter, 0, maxCounter, 'counter');
    }
    if (!_nodeIdPattern.hasMatch(nodeId)) {
      throw ArgumentError.value(
        nodeId,
        'nodeId',
        'Must match ^[A-Za-z0-9_-]{1,64}\$.',
      );
    }
  }

  factory HlcTimestamp.parse(String raw) {
    final parsed = tryParse(raw);
    if (parsed == null) {
      throw FormatException('Invalid HLC timestamp string.', raw);
    }
    return parsed;
  }

  static const int maxCounter = 0xFFFF;

  /// `9999-12-31T23:59:59.999Z` in epoch milliseconds.
  static const int maxPhysicalMs = 253402300799999;

  static final RegExp _nodeIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');
  static final RegExp _serializedPattern = RegExp(
    r'^(\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}\.\d{3}Z)-([0-9A-F]{4})-([A-Za-z0-9_-]{1,64})$',
  );

  final int physicalMs;
  final int counter;
  final String nodeId;

  static HlcTimestamp? tryParse(String raw) {
    final match = _serializedPattern.firstMatch(raw);
    if (match == null) {
      return null;
    }
    final iso = match.group(1)!;
    final parsedUtc = DateTime.tryParse(iso);
    if (parsedUtc == null || parsedUtc.toUtc().toIso8601String() != iso) {
      return null;
    }
    final counter = int.parse(match.group(2)!, radix: 16);
    final nodeId = match.group(3)!;
    return HlcTimestamp(
      physicalMs: parsedUtc.millisecondsSinceEpoch,
      counter: counter,
      nodeId: nodeId,
    );
  }

  String serialize() {
    final iso = DateTime.fromMillisecondsSinceEpoch(
      physicalMs,
      isUtc: true,
    ).toIso8601String();
    final hexCounter = counter.toRadixString(16).toUpperCase().padLeft(4, '0');
    return '$iso-$hexCounter-$nodeId';
  }

  @override
  int compareTo(HlcTimestamp other) {
    if (physicalMs != other.physicalMs) {
      return physicalMs.compareTo(other.physicalMs);
    }
    if (counter != other.counter) {
      return counter.compareTo(other.counter);
    }
    return nodeId.compareTo(other.nodeId);
  }

  bool operator <(HlcTimestamp other) => compareTo(other) < 0;
  bool operator <=(HlcTimestamp other) => compareTo(other) <= 0;
  bool operator >(HlcTimestamp other) => compareTo(other) > 0;
  bool operator >=(HlcTimestamp other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is HlcTimestamp &&
            other.physicalMs == physicalMs &&
            other.counter == counter &&
            other.nodeId == nodeId;
  }

  @override
  int get hashCode => Object.hash(physicalMs, counter, nodeId);

  @override
  String toString() => serialize();
}

/// Kulkarni Hybrid Logical Clock for deterministic offline-first sync ordering.
class HlcClock {
  HlcClock({
    required this.nodeId,
    HlcTimestamp? initial,
    this.maxDriftMs = 60000,
    int Function()? nowMs,
  }) : _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch),
       _last = initial ?? HlcTimestamp(physicalMs: 0, counter: 0, nodeId: nodeId);

  final String nodeId;
  final int maxDriftMs;
  final int Function() _nowMs;

  HlcTimestamp _last;

  HlcTimestamp get current => _last;

  /// Advances the clock for a local mutation event.
  HlcTimestamp tick() {
    final pt = _nowMs();
    final prevPhysical = _last.physicalMs;
    final nextPhysical = max(prevPhysical, pt);
    final nextCounter = nextPhysical == prevPhysical ? _last.counter + 1 : 0;
    if (nextCounter > HlcTimestamp.maxCounter) {
      throw HlcOverflowException(nextPhysical);
    }
    _last = HlcTimestamp(
      physicalMs: nextPhysical,
      counter: nextCounter,
      nodeId: nodeId,
    );
    return _last;
  }

  /// Merges a received [remote] timestamp into the local clock state.
  HlcTimestamp receive(HlcTimestamp remote) {
    final pt = _nowMs();
    if (remote.physicalMs - pt > maxDriftMs) {
      throw HlcDriftException(
        localPhysicalMs: pt,
        remotePhysicalMs: remote.physicalMs,
        maxDriftMs: maxDriftMs,
      );
    }

    final prevPhysical = _last.physicalMs;
    final nextPhysical = max(max(pt, prevPhysical), remote.physicalMs);

    final int nextCounter;
    if (nextPhysical == prevPhysical && nextPhysical == remote.physicalMs) {
      nextCounter = max(_last.counter, remote.counter) + 1;
    } else if (nextPhysical == prevPhysical) {
      nextCounter = _last.counter + 1;
    } else if (nextPhysical == remote.physicalMs) {
      nextCounter = remote.counter + 1;
    } else {
      nextCounter = 0;
    }

    if (nextCounter > HlcTimestamp.maxCounter) {
      throw HlcOverflowException(nextPhysical);
    }

    _last = HlcTimestamp(
      physicalMs: nextPhysical,
      counter: nextCounter,
      nodeId: nodeId,
    );
    return _last;
  }
}
