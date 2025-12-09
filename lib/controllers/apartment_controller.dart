import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/apartment.dart';
import '../models/room.dart';
import '../models/guest.dart';
import '../repositories/data_repository.dart';

class ApartmentController extends ChangeNotifier {
  final DataRepository _repository = DataRepository();

  List<Apartment> _apartments = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Apartment> get apartments => _apartments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  StreamSubscription<List<Apartment>>? _subscription;

  ApartmentController() {
    _initialize();
  }

  void _initialize() {
    _subscription = _repository.apartmentsStream.listen(
      (apartments) {
        _apartments = apartments;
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

  /// Get guests for a specific apartment
  List<Guest> getGuestsForApartment(String apartmentId) {
    return _repository.getGuestsForApartment(apartmentId);
  }

  /// Create a new apartment
  Future<void> createApartment(Apartment apartment) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.createApartment(apartment);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Update an existing apartment
  Future<void> updateApartment(Apartment apartment) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.updateApartment(apartment);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Delete an apartment
  Future<void> deleteApartment(String apartmentId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.deleteApartment(apartmentId);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Get apartment by ID
  Apartment? getApartmentById(String apartmentId) {
    return _repository.getApartmentById(apartmentId);
  }

  /// Manually refresh data from the repository
  Future<void> refresh() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // The stream subscription will automatically update when new data arrives
      // We just need to trigger a re-fetch from the repository
      await _repository.refreshApartments();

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
