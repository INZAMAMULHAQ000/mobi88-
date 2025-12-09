import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/room.dart';
import '../models/apartment.dart';
import '../models/guest.dart';
import '../repositories/data_repository.dart';

class RoomController extends ChangeNotifier {
  final DataRepository _repository = DataRepository();

  List<Room> _rooms = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Room> get rooms => _rooms;
  bool get isLoading => _isLoading;
  String? get error => _error;

  StreamSubscription<List<Room>>? _subscription;

  RoomController() {
    _initialize();
  }

  void _initialize() {
    _subscription = _repository.roomsStream.listen(
      (rooms) {
        _rooms = rooms;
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

  /// Get rooms for a specific apartment
  List<Room> getRoomsForApartment(String apartmentId) {
    return _repository.getRoomsForApartment(apartmentId);
  }

  /// Get guests for a specific room
  List<Guest> getGuestsForRoom(String roomId) {
    return _repository.getGuestsForRoom(roomId);
  }

  /// Get apartment for a room
  Apartment? getApartmentForRoom(String roomId) {
    final room = _repository.getRoomById(roomId);
    if (room != null) {
      return _repository.getApartmentById(room.apartmentId);
    }
    return null;
  }

  /// Create a new room
  Future<void> createRoom(Room room) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.createRoom(room);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Update an existing room
  Future<void> updateRoom(Room room) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.updateRoom(room);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Delete a room
  Future<void> deleteRoom(String roomId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.deleteRoom(roomId);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Get room by ID
  Room? getRoomById(String roomId) {
    return _repository.getRoomById(roomId);
  }

  /// Manually refresh data from the repository
  Future<void> refresh() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // The stream subscription will automatically update when new data arrives
      // We just need to trigger a re-fetch from the repository
      await _repository.refreshRooms();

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
