import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/sync/hlc.dart';

void main() {
  group('HlcTimestamp serialization and ordering', () {
    test('round-trips cleanly and sorts lexicographically matching compareTo', () {
      final a = HlcTimestamp(physicalMs: 1700000000000, counter: 0, nodeId: 'dev_a');
      final b = HlcTimestamp(physicalMs: 1700000000000, counter: 1, nodeId: 'dev_a');
      final c = HlcTimestamp(physicalMs: 1700000000000, counter: 1, nodeId: 'dev_b');
      final d = HlcTimestamp(physicalMs: 1700000000001, counter: 0, nodeId: 'dev_a');

      for (final ts in [a, b, c, d]) {
        expect(HlcTimestamp.parse(ts.serialize()), ts);
      }

      final ordered = [d, b, c, a]..sort();
      expect(ordered, [a, b, c, d]);

      final orderedStrings = [d, b, c, a].map((e) => e.serialize()).toList()
        ..sort();
      expect(
        orderedStrings,
        ordered.map((e) => e.serialize()).toList(),
      );
    });

    test('rejects invalid serialized timestamps and node IDs', () {
      expect(HlcTimestamp.tryParse('invalid'), isNull);
      expect(HlcTimestamp.tryParse('2026-12-24T00:00:00.000Z-000g-dev'), isNull);
      expect(
        () => HlcTimestamp(physicalMs: 100, counter: 0, nodeId: 'bad id!'),
        throwsArgumentError,
      );
    });
  });

  group('HlcClock', () {
    test('ticks monotonically across advancing, stalled, and backward clocks', () {
      var now = 1000;
      final clock = HlcClock(nodeId: 'phone-1', nowMs: () => now);

      final t1 = clock.tick();
      expect(t1.physicalMs, 1000);
      expect(t1.counter, 0);

      // Stalled wall clock increments counter.
      final t2 = clock.tick();
      expect(t2.physicalMs, 1000);
      expect(t2.counter, 1);

      // Backward wall clock keeps previous physicalMs and increments counter.
      now = 500;
      final t3 = clock.tick();
      expect(t3.physicalMs, 1000);
      expect(t3.counter, 2);

      // Advancing wall clock resets counter to 0.
      now = 1200;
      final t4 = clock.tick();
      expect(t4.physicalMs, 1200);
      expect(t4.counter, 0);

      expect(t1 < t2 && t2 < t3 && t3 < t4, isTrue);
    });

    test('merges remote timestamps according to Kulkarni HLC rules', () {
      var now = 1000;
      final clock = HlcClock(
        nodeId: 'phone-1',
        maxDriftMs: 5000,
        nowMs: () => now,
      );

      final local = clock.tick(); // 1000, 0
      final remoteAhead = HlcTimestamp(
        physicalMs: 1500,
        counter: 4,
        nodeId: 'desktop-1',
      );
      final merged1 = clock.receive(remoteAhead);
      expect(merged1.physicalMs, 1500);
      expect(merged1.counter, 5);
      expect(merged1.nodeId, 'phone-1');
      expect(merged1 > local && merged1 > remoteAhead, isTrue);

      final remoteTie = HlcTimestamp(
        physicalMs: 1500,
        counter: 9,
        nodeId: 'desktop-1',
      );
      final merged2 = clock.receive(remoteTie);
      expect(merged2.physicalMs, 1500);
      expect(merged2.counter, 10);

      now = 2000;
      final remoteBehind = HlcTimestamp(
        physicalMs: 1200,
        counter: 99,
        nodeId: 'desktop-1',
      );
      final merged3 = clock.receive(remoteBehind);
      expect(merged3.physicalMs, 2000);
      expect(merged3.counter, 0);
    });

    test('throws HlcDriftException when remote clock exceeds maxDriftMs', () {
      final clock = HlcClock(
        nodeId: 'phone-1',
        maxDriftMs: 1000,
        nowMs: () => 5000,
      );

      final tooFarAhead = HlcTimestamp(
        physicalMs: 6001,
        counter: 0,
        nodeId: 'remote-bad',
      );
      expect(
        () => clock.receive(tooFarAhead),
        throwsA(isA<HlcDriftException>()),
      );
    });
  });
}
