import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/guest.dart';
import '../models/apartment.dart';
import '../models/room.dart';
import '../repositories/data_repository.dart';

class GuestController extends ChangeNotifier {
  final DataRepository _repository = DataRepository();

  List<Guest> _guests = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Guest> get guests => _guests;
  bool get isLoading => _isLoading;
  String? get error => _error;

  StreamSubscription<List<Guest>>? _subscription;

  GuestController() {
    _initialize();
  }

  void _initialize() {
    _subscription = _repository.guestsStream.listen(
      (guests) {
        _guests = guests;
        _isLoading = false;
        _error = null;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Get guests for a specific apartment
  List<Guest> getGuestsForApartment(String apartmentId) {
    return _repository.getGuestsForApartment(apartmentId);
  }

  /// Get guests for a specific room
  List<Guest> getGuestsForRoom(String roomId) {
    return _repository.getGuestsForRoom(roomId);
  }

  /// Get apartment for a guest
  Apartment? getApartmentForGuest(String guestId) {
    final guest = _guests.firstWhere((g) => g.id == guestId);
    if (guest.apartmentId != null) {
      return _repository.getApartmentById(guest.apartmentId!);
    }
    return null;
  }

  /// Get room for a guest
  Room? getRoomForGuest(String guestId) {
    final guest = _guests.firstWhere((g) => g.id == guestId);
    if (guest.roomId != null) {
      return _repository.getRoomById(guest.roomId!);
    }
    return null;
  }

  /// Get available apartments for guest assignment
  List<Apartment> getAvailableApartments() {
    return _repository.apartments
        .where((apt) =>
            apt.status == ApartmentStatus.available ||
            apt.status == ApartmentStatus.occupied)
        .toList();
  }

  /// Get available rooms for guest assignment
  List<Room> getAvailableRooms([String? apartmentId]) {
    var availableRooms = _repository.rooms
        .where((room) =>
            room.status == RoomStatus.ready ||
            room.status == RoomStatus.occupied)
        .toList();

    if (apartmentId != null) {
      availableRooms = availableRooms
          .where((room) => room.apartmentId == apartmentId)
          .toList();
    }

    return availableRooms;
  }

  /// Create a new guest
  Future<void> createGuest(Guest guest) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.createGuest(guest);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Update an existing guest
  Future<void> updateGuest(Guest guest) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.updateGuest(guest);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Delete a guest
  Future<void> deleteGuest(String guestId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.deleteGuest(guestId);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Manually refresh data from the repository
  Future<void> refresh() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // The stream subscription will automatically update when new data arrives
      // We just need to trigger a re-fetch from the repository
      await _repository.refreshGuests();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
