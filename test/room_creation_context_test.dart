import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_mgmt/models/room.dart';

void main() {
  group('Room creation with apartment context', () {
    test('Room should be created with provided apartmentId', () {
      // Arrange
      const apartmentId = 'apt-123';
      const roomName = 'Room 101';
      const floor = '1';
      const capacity = 2;
      const nightlyRate = 100.0;
      const status = RoomStatus.ready;

      // Act
      final room = Room(
        id: 'room-1',
        name: roomName,
        apartmentId: apartmentId,
        floor: floor,
        capacity: capacity,
        nightlyRate: nightlyRate,
        status: status,
        notes: null,
      );

      // Assert
      expect(room.apartmentId, equals(apartmentId));
      expect(room.name, equals(roomName));
      expect(room.floor, equals(floor));
      expect(room.capacity, equals(capacity));
      expect(room.nightlyRate, equals(nightlyRate));
      expect(room.status, equals(status));
    });

    test('Room creation requires apartmentId to be non-null', () {
      // Arrange
      const apartmentId = 'apt-456';

      // Act
      final room = Room(
        id: 'room-2',
        name: 'Room 202',
        apartmentId: apartmentId,
        floor: '2',
        capacity: 1,
        nightlyRate: 150.0,
        status: RoomStatus.ready,
        notes: null,
      );

      // Assert
      expect(room.apartmentId, isNotNull);
      expect(room.apartmentId, equals(apartmentId));
    });
  });
}
