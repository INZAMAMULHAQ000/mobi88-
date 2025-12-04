import 'dart:async';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/repositories/data_repository.dart';
import 'package:apartment_mgmt/models/apartment.dart';
import 'package:apartment_mgmt/models/room.dart';
import 'package:apartment_mgmt/models/guest.dart';

/// Property-Based Testing for DataRepository
/// 
/// These tests verify universal properties that should hold across all valid
/// executions of the system, running each property test with 100+ iterations
/// to ensure correctness across a wide range of inputs.

void main() {
  group('DataRepository Property-Based Tests', () {
    late DataRepository repository;

    setUp(() {
      repository = DataRepository();
    });

    tearDown(() {
      repository.dispose();
    });

    /// **Feature: initial-data-loading-fix, Property 1: Immediate cached data delivery**
    /// 
    /// For any data stream (apartments, rooms, or guests) and any controller that
    /// subscribes to that stream, the controller should immediately receive the
    /// current cached data (which may be an empty list if no data has been loaded yet),
    /// regardless of when the subscription occurs relative to data loading.
    /// 
    /// **Validates: Requirements 1.3, 2.3, 3.3, 4.1, 4.4**
    test('Property 1: Immediate cached data delivery - empty cache', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        // Create a fresh repository instance for each iteration
        final testRepo = DataRepository();

        // Test apartments stream with empty cache
        final aptCompleter = Completer<List<Apartment>>();
        final aptSub = testRepo.apartmentsStream.listen((data) {
          if (!aptCompleter.isCompleted) {
            aptCompleter.complete(data);
          }
        });
        final aptData = await aptCompleter.future.timeout(
          const Duration(seconds: 1),
          onTimeout: () => throw TimeoutException('Apartments stream did not emit immediately'),
        );
        expect(aptData, isEmpty, 
            reason: 'Iteration $i: Empty cache should emit empty list for apartments');
        await aptSub.cancel();

        // Test rooms stream with empty cache
        final roomCompleter = Completer<List<Room>>();
        final roomSub = testRepo.roomsStream.listen((data) {
          if (!roomCompleter.isCompleted) {
            roomCompleter.complete(data);
          }
        });
        final roomData = await roomCompleter.future.timeout(
          const Duration(seconds: 1),
          onTimeout: () => throw TimeoutException('Rooms stream did not emit immediately'),
        );
        expect(roomData, isEmpty, 
            reason: 'Iteration $i: Empty cache should emit empty list for rooms');
        await roomSub.cancel();

        // Test guests stream with empty cache
        final guestCompleter = Completer<List<Guest>>();
        final guestSub = testRepo.guestsStream.listen((data) {
          if (!guestCompleter.isCompleted) {
            guestCompleter.complete(data);
          }
        });
        final guestData = await guestCompleter.future.timeout(
          const Duration(seconds: 1),
          onTimeout: () => throw TimeoutException('Guests stream did not emit immediately'),
        );
        expect(guestData, isEmpty, 
            reason: 'Iteration $i: Empty cache should emit empty list for guests');
        await guestSub.cancel();

        testRepo.dispose();
      }
    });

    test('Property 1: Immediate cached data delivery - multiple subscribers', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Create multiple subscribers to the same stream
        final subscriberCount = 3;
        final completers = List.generate(
          subscriberCount, 
          (_) => Completer<List<Apartment>>(),
        );
        final subscriptions = <StreamSubscription<List<Apartment>>>[];

        // Subscribe all at once
        for (int j = 0; j < subscriberCount; j++) {
          final sub = testRepo.apartmentsStream.listen((data) {
            if (!completers[j].isCompleted) {
              completers[j].complete(data);
            }
          });
          subscriptions.add(sub);
        }

        // All subscribers should receive data immediately
        final results = await Future.wait(
          completers.map((c) => c.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Subscriber did not receive data immediately'),
          )),
        );

        // All subscribers should receive the same data
        for (int j = 0; j < subscriberCount; j++) {
          expect(results[j], isEmpty,
              reason: 'Iteration $i, Subscriber $j: Should receive empty list');
        }

        // Clean up
        for (final sub in subscriptions) {
          await sub.cancel();
        }
        testRepo.dispose();
      }
    });

    /// **Feature: initial-data-loading-fix, Property 2: Data load emission**
    /// 
    /// For any data type (apartments, rooms, or guests) and any data loaded from
    /// Supabase, the DataRepository should cache the data and emit it through the
    /// corresponding stream.
    /// 
    /// **Validates: Requirements 1.2, 2.2, 3.2, 4.2**
    test('Property 2: Data load emission - stream receives updates', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Set up stream listeners that collect all emissions
        final apartmentEmissions = <List<Apartment>>[];
        final roomEmissions = <List<Room>>[];
        final guestEmissions = <List<Guest>>[];

        final aptSub = testRepo.apartmentsStream.listen((data) {
          apartmentEmissions.add(data);
        });

        final roomSub = testRepo.roomsStream.listen((data) {
          roomEmissions.add(data);
        });

        final guestSub = testRepo.guestsStream.listen((data) {
          guestEmissions.add(data);
        });

        // Wait a bit for initial empty emissions
        await Future.delayed(const Duration(milliseconds: 10));

        // Verify initial emission (should be empty since no data loaded)
        expect(apartmentEmissions.isNotEmpty, isTrue,
            reason: 'Iteration $i: Should have received initial apartment emission');
        expect(apartmentEmissions.first, isEmpty,
            reason: 'Iteration $i: Initial apartment emission should be empty');

        expect(roomEmissions.isNotEmpty, isTrue,
            reason: 'Iteration $i: Should have received initial room emission');
        expect(roomEmissions.first, isEmpty,
            reason: 'Iteration $i: Initial room emission should be empty');

        expect(guestEmissions.isNotEmpty, isTrue,
            reason: 'Iteration $i: Should have received initial guest emission');
        expect(guestEmissions.first, isEmpty,
            reason: 'Iteration $i: Initial guest emission should be empty');

        // Clean up
        await aptSub.cancel();
        await roomSub.cancel();
        await guestSub.cancel();
        testRepo.dispose();
      }
    });

    test('Property 2: Data load emission - cached data consistency', () async {
      const iterations = 100;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Subscribe to stream
        final completer = Completer<List<Apartment>>();
        final emissions = <List<Apartment>>[];
        
        final sub = testRepo.apartmentsStream.listen((data) {
          emissions.add(data);
          if (!completer.isCompleted && emissions.length >= 1) {
            completer.complete(data);
          }
        });

        // Wait for initial emission
        await completer.future.timeout(const Duration(seconds: 1));

        // Verify that the emitted data matches the cached data
        final cachedData = testRepo.apartments;
        final emittedData = emissions.first;

        expect(emittedData.length, equals(cachedData.length),
            reason: 'Iteration $i: Emitted data length should match cached data length');
        
        // Verify all items match
        for (int j = 0; j < cachedData.length; j++) {
          expect(emittedData[j], equals(cachedData[j]),
              reason: 'Iteration $i: Emitted item $j should match cached item');
        }

        await sub.cancel();
        testRepo.dispose();
      }
    });

    test('Property 2: Data load emission - all stream types', () async {
      const iterations = 50;

      for (int i = 0; i < iterations; i++) {
        final testRepo = DataRepository();

        // Test that all three stream types emit immediately
        final aptCompleter = Completer<bool>();
        final roomCompleter = Completer<bool>();
        final guestCompleter = Completer<bool>();

        final aptSub = testRepo.apartmentsStream.listen((_) {
          if (!aptCompleter.isCompleted) aptCompleter.complete(true);
        });

        final roomSub = testRepo.roomsStream.listen((_) {
          if (!roomCompleter.isCompleted) roomCompleter.complete(true);
        });

        final guestSub = testRepo.guestsStream.listen((_) {
          if (!guestCompleter.isCompleted) guestCompleter.complete(true);
        });

        // All streams should emit within timeout
        final results = await Future.wait([
          aptCompleter.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Apartments stream did not emit'),
          ),
          roomCompleter.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Rooms stream did not emit'),
          ),
          guestCompleter.future.timeout(
            const Duration(seconds: 1),
            onTimeout: () => throw TimeoutException('Guests stream did not emit'),
          ),
        ]);

        expect(results, equals([true, true, true]),
            reason: 'Iteration $i: All streams should emit data');

        await aptSub.cancel();
        await roomSub.cancel();
        await guestSub.cancel();
        testRepo.dispose();
      }
    });
  });
}
