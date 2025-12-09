import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_config.dart';
import '../models/apartment.dart';
import '../models/room.dart';
import '../models/guest.dart';
import 'document_repository.dart';

class DataRepository {
  static final DataRepository _instance = DataRepository._internal();
  factory DataRepository() => _instance;
  DataRepository._internal();

  // Document repository for cascade deletion
  final DocumentRepository _documentRepository = DocumentRepository();

  SupabaseClient? get _client => SupabaseConfig.client;

  // Stream controllers for real-time updates
  final _apartmentsController = StreamController<List<Apartment>>.broadcast();
  final _roomsController = StreamController<List<Room>>.broadcast();
  final _guestsController = StreamController<List<Guest>>.broadcast();

  // Cached data
  List<Apartment> _apartments = [];
  List<Room> _rooms = [];
  List<Guest> _guests = [];

  // Subscriptions for real-time updates
  RealtimeChannel? _apartmentsSubscription;
  RealtimeChannel? _roomsSubscription;
  RealtimeChannel? _guestsSubscription;

  // Getters for streams that immediately emit cached data
  Stream<List<Apartment>> get apartmentsStream {
    return Stream.multi((controller) {
      // Immediately emit cached data
      controller.add(_apartments);
      
      // Then listen to broadcast stream for updates
      final subscription = _apartmentsController.stream.listen(
        (data) => controller.add(data),
        onError: (error) => controller.addError(error),
        onDone: () => controller.close(),
      );
      
      controller.onCancel = () => subscription.cancel();
    });
  }

  Stream<List<Room>> get roomsStream {
    return Stream.multi((controller) {
      // Immediately emit cached data
      controller.add(_rooms);
      
      // Then listen to broadcast stream for updates
      final subscription = _roomsController.stream.listen(
        (data) => controller.add(data),
        onError: (error) => controller.addError(error),
        onDone: () => controller.close(),
      );
      
      controller.onCancel = () => subscription.cancel();
    });
  }

  Stream<List<Guest>> get guestsStream {
    return Stream.multi((controller) {
      // Immediately emit cached data
      controller.add(_guests);
      
      // Then listen to broadcast stream for updates
      final subscription = _guestsController.stream.listen(
        (data) => controller.add(data),
        onError: (error) => controller.addError(error),
        onDone: () => controller.close(),
      );
      
      controller.onCancel = () => subscription.cancel();
    });
  }

  // Getters for cached data
  List<Apartment> get apartments => List.unmodifiable(_apartments);
  List<Room> get rooms => List.unmodifiable(_rooms);
  List<Guest> get guests => List.unmodifiable(_guests);

  /// Initialize the repository and set up real-time subscriptions
  Future<void> initialize() async {
    await _loadInitialData();
    _setupRealtimeSubscriptions();
  }

  /// Load initial data from Supabase
  Future<void> _loadInitialData() async {
    // Check if Supabase is initialized
    if (_client == null) {
      print('Supabase client not available. Starting with empty data.');
      _apartments = [];
      _rooms = [];
      _guests = [];
      _apartmentsController.add(_apartments);
      _roomsController.add(_rooms);
      _guestsController.add(_guests);
      return;
    }

    try {
      // Load apartments
      final apartmentsResponse = await _client!
          .from('apartments')
          .select()
          .order('name')
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException(
                'Failed to connect to Supabase. Please check your internet connection and verify your Supabase project is active.'),
          );

      _apartments = (apartmentsResponse as List)
          .map((json) => Apartment.fromJson(json))
          .toList();
      _apartmentsController.add(_apartments);

      // Load rooms
      final roomsResponse = await _client!
          .from('rooms')
          .select()
          .order('name')
          .timeout(const Duration(seconds: 10));

      _rooms =
          (roomsResponse as List).map((json) => Room.fromJson(json)).toList();
      _roomsController.add(_rooms);

      // Load guests with their documents and payments
      final guestsResponse = await _client!
          .from('guests')
          .select('''
            *,
            guest_documents(*),
            guest_payments(*)
          ''')
          .order('full_name')
          .timeout(const Duration(seconds: 10));

      _guests =
          (guestsResponse as List).map((json) => Guest.fromJson(json)).toList();
      _guestsController.add(_guests);
    } on TimeoutException catch (e) {
      print('Connection timeout: $e');
      // Initialize with empty data
      _apartments = [];
      _rooms = [];
      _guests = [];
      _apartmentsController.add(_apartments);
      _roomsController.add(_rooms);
      _guestsController.add(_guests);
      rethrow;
    } catch (e) {
      print('Error loading initial data: $e');
      print(
          'Please verify:\n1. Your internet connection is active\n2. Supabase project URL is correct\n3. Supabase project is not paused');
      // Initialize with empty data
      _apartments = [];
      _rooms = [];
      _guests = [];
      _apartmentsController.add(_apartments);
      _roomsController.add(_rooms);
      _guestsController.add(_guests);
      rethrow;
    }
  }

  /// Set up real-time subscriptions for all tables
  void _setupRealtimeSubscriptions() {
    // Check if Supabase is initialized
    if (_client == null) {
      print('Supabase client not available. Real-time subscriptions disabled.');
      return;
    }

    // Apartments subscription
    _apartmentsSubscription = _client!
        .channel('apartments_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'apartments',
          callback: (payload) => _handleApartmentChange(payload),
        )
        .subscribe();

    // Rooms subscription
    _roomsSubscription = _client!
        .channel('rooms_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'rooms',
          callback: (payload) => _handleRoomChange(payload),
        )
        .subscribe();

    // Guests subscription
    _guestsSubscription = _client!
        .channel('guests_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'guests',
          callback: (payload) => _handleGuestChange(payload),
        )
        .subscribe();
  }

  /// Handle apartment changes from real-time subscription
  void _handleApartmentChange(PostgresChangePayload payload) {
    final eventType = payload.eventType;
    final newRecord = payload.newRecord;
    final oldRecord = payload.oldRecord;

    switch (eventType) {
      case PostgresChangeEvent.insert:
        final apartment = Apartment.fromJson(newRecord);
        _apartments.add(apartment);
        _apartments.sort((a, b) => a.name.compareTo(b.name));
        _apartmentsController.add(_apartments);
        break;
      case PostgresChangeEvent.update:
        final apartment = Apartment.fromJson(newRecord);
        final index = _apartments.indexWhere((a) => a.id == apartment.id);
        if (index != -1) {
          _apartments[index] = apartment;
          _apartmentsController.add(_apartments);
        }
        break;
      case PostgresChangeEvent.delete:
        _apartments.removeWhere((a) => a.id == oldRecord['id']);
        _apartmentsController.add(_apartments);
        break;
      default:
        break;
    }
  }

  /// Handle room changes from real-time subscription
  void _handleRoomChange(PostgresChangePayload payload) {
    final eventType = payload.eventType;
    final newRecord = payload.newRecord;
    final oldRecord = payload.oldRecord;

    switch (eventType) {
      case PostgresChangeEvent.insert:
        final room = Room.fromJson(newRecord);
        _rooms.add(room);
        _rooms.sort((a, b) => a.name.compareTo(b.name));
        _roomsController.add(_rooms);
        break;
      case PostgresChangeEvent.update:
        final room = Room.fromJson(newRecord);
        final index = _rooms.indexWhere((r) => r.id == room.id);
        if (index != -1) {
          _rooms[index] = room;
          _roomsController.add(_rooms);
        }
        break;
      case PostgresChangeEvent.delete:
        _rooms.removeWhere((r) => r.id == oldRecord['id']);
        _roomsController.add(_rooms);
        break;
      default:
        break;
    }
  }

  /// Handle guest changes from real-time subscription
  void _handleGuestChange(PostgresChangePayload payload) {
    final eventType = payload.eventType;
    final newRecord = payload.newRecord;
    final oldRecord = payload.oldRecord;

    switch (eventType) {
      case PostgresChangeEvent.insert:
        _loadGuestWithRelations(newRecord['id']);
        break;
      case PostgresChangeEvent.update:
        _loadGuestWithRelations(newRecord['id']);
        break;
      case PostgresChangeEvent.delete:
        _guests.removeWhere((g) => g.id == oldRecord['id']);
        _guestsController.add(_guests);
        break;
      default:
        break;
    }
  }

  /// Load a specific guest with their relations
  Future<void> _loadGuestWithRelations(String guestId) async {
    if (_client == null) return;
    
    try {
      final response = await _client!.from('guests').select('''
            *,
            guest_documents(*),
            guest_payments(*)
          ''').eq('id', guestId).single();

      final guest = Guest.fromJson(response);
      final index = _guests.indexWhere((g) => g.id == guest.id);

      if (index != -1) {
        _guests[index] = guest;
      } else {
        _guests.add(guest);
        _guests.sort((a, b) => a.fullName.compareTo(b.fullName));
      }

      _guestsController.add(_guests);
    } catch (e) {
      print('Error loading guest with relations: $e');
    }
  }

  // CRUD Operations for Apartments
  Future<Apartment> createApartment(Apartment apartment) async {
    if (_client == null) throw Exception('Supabase not initialized');
    
    final response = await _client!
        .from('apartments')
        .insert(apartment.toJson())
        .select()
        .single();

    return Apartment.fromJson(response);
  }

  Future<Apartment> updateApartment(Apartment apartment) async {
    if (_client == null) throw Exception('Supabase not initialized');
    
    final response = await _client!
        .from('apartments')
        .update(apartment.toJson())
        .eq('id', apartment.id)
        .select()
        .single();

    return Apartment.fromJson(response);
  }

  Future<void> deleteApartment(String apartmentId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    
    // Check for dependent rooms before deletion
    final dependentRooms = getRoomsForApartment(apartmentId);
    if (dependentRooms.isNotEmpty) {
      throw Exception(
        'Cannot delete apartment: ${dependentRooms.length} room(s) are associated with this apartment. '
        'Please delete or reassign the rooms first.',
      );
    }
    
    // Delete associated documents before deleting the apartment
    await _documentRepository.deleteDocumentsForEntity(apartmentId: apartmentId);
    
    await _client!.from('apartments').delete().eq('id', apartmentId);
  }

  // CRUD Operations for Rooms
  Future<Room> createRoom(Room room) async {
    // Validate that the apartment exists (before checking Supabase)
    final existingApartmentIds = _apartments.map((a) => a.id).toList();
    if (!room.validateApartmentExists(existingApartmentIds)) {
      throw Exception(
        'Cannot create room: Apartment with ID ${room.apartmentId} does not exist. '
        'Please select a valid apartment.',
      );
    }
    
    if (_client == null) throw Exception('Supabase not initialized');
    
    final response =
        await _client!.from('rooms').insert(room.toJson()).select().single();

    return Room.fromJson(response);
  }

  Future<Room> updateRoom(Room room) async {
    if (_client == null) throw Exception('Supabase not initialized');
    
    final response = await _client!
        .from('rooms')
        .update(room.toJson())
        .eq('id', room.id)
        .select()
        .single();

    return Room.fromJson(response);
  }

  Future<void> deleteRoom(String roomId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    
    // Check for dependent guests before deletion
    final dependentGuests = getGuestsForRoom(roomId);
    if (dependentGuests.isNotEmpty) {
      throw Exception(
        'Cannot delete room: ${dependentGuests.length} guest(s) are assigned to this room. '
        'Please delete or reassign the guests first.',
      );
    }
    
    // Delete associated documents before deleting the room
    await _documentRepository.deleteDocumentsForEntity(roomId: roomId);
    
    await _client!.from('rooms').delete().eq('id', roomId);
  }

  // CRUD Operations for Guests
  Future<Guest> createGuest(Guest guest) async {
    // Validate that the apartment and room exist (if provided) before checking Supabase
    final existingApartmentIds = _apartments.map((a) => a.id).toList();
    final existingRoomIds = _rooms.map((r) => r.id).toList();
    
    if (!guest.validateParentEntitiesExist(
      existingApartmentIds: existingApartmentIds,
      existingRoomIds: existingRoomIds,
    )) {
      // Determine which validation failed
      if (guest.apartmentId != null && 
          !guest.validateApartmentExists(existingApartmentIds)) {
        throw Exception(
          'Cannot create guest: Apartment with ID ${guest.apartmentId} does not exist. '
          'Please select a valid apartment.',
        );
      }
      if (guest.roomId != null && 
          !guest.validateRoomExists(existingRoomIds)) {
        throw Exception(
          'Cannot create guest: Room with ID ${guest.roomId} does not exist. '
          'Please select a valid room.',
        );
      }
    }
    
    if (_client == null) throw Exception('Supabase not initialized');
    
    final response =
        await _client!.from('guests').insert(guest.toJson()).select().single();

    return Guest.fromJson(response);
  }

  Future<Guest> updateGuest(Guest guest) async {
    if (_client == null) throw Exception('Supabase not initialized');
    
    final response = await _client!
        .from('guests')
        .update(guest.toJson())
        .eq('id', guest.id)
        .select()
        .single();

    return Guest.fromJson(response);
  }

  Future<void> deleteGuest(String guestId) async {
    if (_client == null) throw Exception('Supabase not initialized');
    
    // Delete associated documents before deleting the guest
    await _documentRepository.deleteDocumentsForEntity(guestId: guestId);
    
    await _client!.from('guests').delete().eq('id', guestId);
  }

  // Helper methods for relationships
  List<Room> getRoomsForApartment(String apartmentId) {
    return _rooms.where((room) => room.apartmentId == apartmentId).toList();
  }

  List<Guest> getGuestsForApartment(String apartmentId) {
    return _guests.where((guest) => guest.apartmentId == apartmentId).toList();
  }

  List<Guest> getGuestsForRoom(String roomId) {
    return _guests.where((guest) => guest.roomId == roomId).toList();
  }

  Apartment? getApartmentById(String apartmentId) {
    try {
      return _apartments.firstWhere((apt) => apt.id == apartmentId);
    } catch (e) {
      return null;
    }
  }

  Room? getRoomById(String roomId) {
    try {
      return _rooms.firstWhere((room) => room.id == roomId);
    } catch (e) {
      return null;
    }
  }

  /// Manually refresh apartments data from the database
  Future<void> refreshApartments() async {
    if (_client == null) {
      throw Exception('Supabase not initialized');
    }

    try {
      final apartmentsResponse = await _client!
          .from('apartments')
          .select()
          .order('name')
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException(
                'Failed to connect to Supabase. Please check your internet connection.'),
          );

      _apartments = (apartmentsResponse as List)
          .map((json) => Apartment.fromJson(json))
          .toList();
      _apartmentsController.add(_apartments);
    } catch (e) {
      print('Error refreshing apartments: $e');
      rethrow;
    }
  }

  /// Manually refresh rooms data from the database
  Future<void> refreshRooms() async {
    if (_client == null) {
      throw Exception('Supabase not initialized');
    }

    try {
      final roomsResponse = await _client!
          .from('rooms')
          .select()
          .order('name')
          .timeout(const Duration(seconds: 10));

      _rooms =
          (roomsResponse as List).map((json) => Room.fromJson(json)).toList();
      _roomsController.add(_rooms);
    } catch (e) {
      print('Error refreshing rooms: $e');
      rethrow;
    }
  }

  /// Manually refresh guests data from the database
  Future<void> refreshGuests() async {
    if (_client == null) {
      throw Exception('Supabase not initialized');
    }

    try {
      final guestsResponse = await _client!
          .from('guests')
          .select('''
            *,
            guest_documents(*),
            guest_payments(*)
          ''')
          .order('full_name')
          .timeout(const Duration(seconds: 10));

      _guests =
          (guestsResponse as List).map((json) => Guest.fromJson(json)).toList();
      _guestsController.add(_guests);
    } catch (e) {
      print('Error refreshing guests: $e');
      rethrow;
    }
  }

  /// Dispose of resources
  void dispose() {
    _apartmentsSubscription?.unsubscribe();
    _roomsSubscription?.unsubscribe();
    _guestsSubscription?.unsubscribe();

    _apartmentsController.close();
    _roomsController.close();
    _guestsController.close();
  }
}
