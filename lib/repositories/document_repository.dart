import 'dart:async';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_config.dart';
import '../models/document.dart';

class DocumentRepository {
  static final DocumentRepository _instance = DocumentRepository._internal();
  factory DocumentRepository() => _instance;
  DocumentRepository._internal();

  SupabaseClient? get _client => SupabaseConfig.client;

  // Stream controllers for real-time updates
  final _documentsController = StreamController<List<Document>>.broadcast();

  // Cached data
  List<Document> _documents = [];

  // Subscription for real-time updates
  RealtimeChannel? _documentsSubscription;

  // Reconnection state
  Timer? _reconnectionTimer;
  int _reconnectionAttempts = 0;
  static const int _maxReconnectionAttempts = 5;
  static const Duration _initialReconnectionDelay = Duration(seconds: 1);

  // Storage bucket name
  static const String _bucketName = 'documents';

  // Getter for stream that immediately emits cached data
  Stream<List<Document>> get documentsStream {
    return Stream.multi((controller) {
      // Immediately emit cached data
      controller.add(_documents);

      // Then listen to broadcast stream for updates
      final subscription = _documentsController.stream.listen(
        (data) => controller.add(data),
        onError: (error) => controller.addError(error),
        onDone: () => controller.close(),
      );

      controller.onCancel = () => subscription.cancel();
    });
  }

  // Getter for cached data
  List<Document> get documents => List.unmodifiable(_documents);

  /// Get documents filtered by entity
  Stream<List<Document>> getDocumentsForEntity({
    String? apartmentId,
    String? roomId,
    String? guestId,
  }) {
    return documentsStream.map((docs) {
      return docs.where((doc) {
        if (apartmentId != null && doc.apartmentId == apartmentId) return true;
        if (roomId != null && doc.roomId == roomId) return true;
        if (guestId != null && doc.guestId == guestId) return true;
        return false;
      }).toList();
    });
  }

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
      _documents = [];
      _documentsController.add(_documents);
      return;
    }

    try {
      // Load documents
      final documentsResponse = await _client!
          .from('documents')
          .select()
          .order('uploaded_at', ascending: false)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException(
                'Failed to connect to Supabase. Please check your internet connection.'),
          );

      _documents = (documentsResponse as List)
          .map((json) => Document.fromJson(json))
          .toList();
      _documentsController.add(_documents);
    } on TimeoutException catch (e) {
      print('Connection timeout: $e');
      _documents = [];
      _documentsController.add(_documents);
      rethrow;
    } catch (e) {
      print('Error loading initial data: $e');
      _documents = [];
      _documentsController.add(_documents);
      rethrow;
    }
  }

  /// Set up real-time subscriptions for documents table
  void _setupRealtimeSubscriptions() {
    // Check if Supabase is initialized
    if (_client == null) {
      print('Supabase client not available. Real-time subscriptions disabled.');
      return;
    }

    // Cancel any existing subscription
    _documentsSubscription?.unsubscribe();
    _reconnectionTimer?.cancel();

    // Documents subscription with error handling
    _documentsSubscription = _client!
        .channel('documents_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'documents',
          callback: (payload) => _handleDocumentChange(payload),
        )
        .subscribe((status, error) {
          if (status == RealtimeSubscribeStatus.subscribed) {
            print('Real-time subscription established');
            _reconnectionAttempts = 0; // Reset reconnection attempts on success
          } else if (status == RealtimeSubscribeStatus.closed) {
            print('Real-time subscription closed, attempting reconnection...');
            _attemptReconnection();
          } else if (error != null) {
            print('Real-time subscription error: $error');
            _attemptReconnection();
          }
        });
  }

  /// Attempt to reconnect with exponential backoff
  void _attemptReconnection() {
    // Cancel any existing reconnection timer
    _reconnectionTimer?.cancel();

    // Check if we've exceeded max attempts
    if (_reconnectionAttempts >= _maxReconnectionAttempts) {
      print('Max reconnection attempts reached. Stopping reconnection.');
      return;
    }

    // Calculate delay with exponential backoff
    final delay = _initialReconnectionDelay * (1 << _reconnectionAttempts);
    _reconnectionAttempts++;

    print('Reconnection attempt $_reconnectionAttempts in ${delay.inSeconds}s...');

    // Schedule reconnection
    _reconnectionTimer = Timer(delay, () {
      _setupRealtimeSubscriptions();
    });
  }

  /// Handle document changes from real-time subscription
  void _handleDocumentChange(PostgresChangePayload payload) {
    final eventType = payload.eventType;
    final newRecord = payload.newRecord;
    final oldRecord = payload.oldRecord;

    switch (eventType) {
      case PostgresChangeEvent.insert:
        final document = Document.fromJson(newRecord);
        _documents.insert(0, document); // Add to beginning (newest first)
        _documentsController.add(_documents);
        break;
      case PostgresChangeEvent.update:
        final document = Document.fromJson(newRecord);
        final index = _documents.indexWhere((d) => d.id == document.id);
        if (index != -1) {
          _documents[index] = document;
          _documentsController.add(_documents);
        }
        break;
      case PostgresChangeEvent.delete:
        _documents.removeWhere((d) => d.id == oldRecord['id']);
        _documentsController.add(_documents);
        break;
      default:
        break;
    }
  }

  /// Validate that an entity exists before associating a document
  Future<bool> validateEntityExists({
    String? apartmentId,
    String? roomId,
    String? guestId,
  }) async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    try {
      if (apartmentId != null) {
        final response = await _client!
            .from('apartments')
            .select('id')
            .eq('id', apartmentId)
            .maybeSingle();
        return response != null;
      }

      if (roomId != null) {
        final response = await _client!
            .from('rooms')
            .select('id')
            .eq('id', roomId)
            .maybeSingle();
        return response != null;
      }

      if (guestId != null) {
        final response = await _client!
            .from('guests')
            .select('id')
            .eq('id', guestId)
            .maybeSingle();
        return response != null;
      }

      // If no entity specified, it's valid (general document)
      return true;
    } catch (e) {
      print('Error validating entity: $e');
      return false;
    }
  }

  /// Delete all documents associated with an entity (cascade deletion)
  Future<void> deleteDocumentsForEntity({
    String? apartmentId,
    String? roomId,
    String? guestId,
  }) async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    // Get all documents for the entity
    final query = _client!.from('documents').select();

    if (apartmentId != null) {
      query.eq('apartment_id', apartmentId);
    } else if (roomId != null) {
      query.eq('room_id', roomId);
    } else if (guestId != null) {
      query.eq('guest_id', guestId);
    } else {
      return; // No entity specified, nothing to delete
    }

    final response = await query;
    final documents = (response as List)
        .map((json) => Document.fromJson(json))
        .toList();

    // Delete each document (this will handle both storage and database)
    for (final document in documents) {
      try {
        await deleteDocument(document.id);
      } catch (e) {
        print('Error deleting document ${document.id} during cascade: $e');
        // Continue with other documents even if one fails
      }
    }
  }

  /// Upload a document to storage and save metadata to database
  /// Includes retry logic for network failures
  Future<Document> uploadDocument({
    required Uint8List fileBytes,
    required String fileName,
    required String fileType,
    String? apartmentId,
    String? roomId,
    String? guestId,
    int maxRetries = 3,
  }) async {
    // Validate inputs BEFORE checking Supabase initialization
    // This allows validation tests to run without Supabase
    
    // Validate file size
    if (!Document.validateFileSize(fileBytes.length)) {
      final sizeMB = (fileBytes.length / (1024 * 1024)).toStringAsFixed(1);
      throw Exception('File size ($sizeMB MB) exceeds the 10MB limit. Please select a smaller file.');
    }

    // Validate file type
    if (!Document.validateFileType(fileType)) {
      throw Exception('Unsupported file type: $fileType. Supported formats: PDF, JPG, PNG, Excel, Word.');
    }

    // Validate file name
    if (!Document.validateFileName(fileName)) {
      throw Exception('Invalid file name. File name cannot be empty or contain only whitespace.');
    }

    if (_client == null) throw Exception('Supabase not initialized');

    // Validate that the entity exists before associating
    if (apartmentId != null || roomId != null || guestId != null) {
      final entityExists = await validateEntityExists(
        apartmentId: apartmentId,
        roomId: roomId,
        guestId: guestId,
      );

      if (!entityExists) {
        String entityType = apartmentId != null
            ? 'Apartment'
            : roomId != null
                ? 'Room'
                : 'Guest';
        String entityId = apartmentId ?? roomId ?? guestId ?? '';
        throw Exception(
            'Cannot upload document: The selected $entityType (ID: $entityId) does not exist. Please refresh and try again.');
      }
    }

    // Generate unique document ID
    // Use a fixed UUID for anonymous users (00000000-0000-0000-0000-000000000000)
    final documentId = _client!.auth.currentUser?.id ?? '00000000-0000-0000-0000-000000000000';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final uniqueId = '${documentId}_$timestamp';

    // Determine storage path based on entity association
    String storagePath;
    if (apartmentId != null) {
      storagePath = 'apartments/$apartmentId/${uniqueId}_$fileName';
    } else if (roomId != null) {
      storagePath = 'rooms/$roomId/${uniqueId}_$fileName';
    } else if (guestId != null) {
      storagePath = 'guests/$guestId/${uniqueId}_$fileName';
    } else {
      storagePath = 'general/${uniqueId}_$fileName';
    }

    // Retry logic for upload with exponential backoff
    int attempt = 0;
    Exception? lastException;

    while (attempt < maxRetries) {
      try {
        // Upload file to storage with timeout
        await _client!.storage.from(_bucketName).uploadBinary(
              storagePath,
              fileBytes,
              fileOptions: FileOptions(
                upsert: false,
              ),
            ).timeout(
              const Duration(seconds: 30),
              onTimeout: () => throw TimeoutException('Upload timed out after 30 seconds'),
            );

        // Get file type enum
        final fileTypeEnum = DocumentFileTypeX.fromString(fileType) ?? DocumentFileType.pdf;

        // Create document metadata
        final documentData = {
          'file_name': fileName,
          'file_type': fileTypeEnum.dbValue,
          'file_size': fileBytes.length,
          'uploaded_at': DateTime.now().toIso8601String(),
          'uploaded_by': _client!.auth.currentUser?.id ?? '00000000-0000-0000-0000-000000000000',
          'apartment_id': apartmentId,
          'room_id': roomId,
          'guest_id': guestId,
          'storage_path': storagePath,
        };

        // Save metadata to database
        final response = await _client!
            .from('documents')
            .insert(documentData)
            .select()
            .single();

        return Document.fromJson(response);
      } catch (e) {
        print('Upload attempt $attempt failed: $e');
        lastException = e is Exception ? e : Exception(e.toString());
        attempt++;

        // Rollback: try to delete the uploaded file if database insert fails
        try {
          await _client!.storage.from(_bucketName).remove([storagePath]);
        } catch (deleteError) {
          print('Failed to rollback storage upload: $deleteError');
        }

        // If we've exhausted retries, rethrow
        if (attempt >= maxRetries) {
          print('Upload failed after $maxRetries attempts');
          rethrow;
        }

        // Exponential backoff: wait before retrying
        print('Retrying upload in ${100 * (1 << attempt)}ms...');
        await Future.delayed(Duration(milliseconds: 100 * (1 << attempt)));
      }
    }

    throw lastException ?? Exception('Upload failed after $maxRetries attempts');
  }

  /// Update document metadata (rename)
  Future<Document> updateDocument(Document document) async {
    // Validate file name BEFORE checking Supabase initialization
    if (!Document.validateFileName(document.fileName)) {
      throw Exception('Invalid file name. File name cannot be empty or contain only whitespace.');
    }

    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    final response = await _client!
        .from('documents')
        .update({
          'file_name': document.fileName,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', document.id)
        .select()
        .single();

    return Document.fromJson(response);
  }

  /// Delete a document from storage and database
  /// Includes rollback handling for partial failures
  Future<void> deleteDocument(String documentId, {int maxRetries = 3}) async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    // Get document to find storage path
    final docResponse = await _client!
        .from('documents')
        .select()
        .eq('id', documentId)
        .single();

    final document = Document.fromJson(docResponse);

    bool storageDeleted = false;
    bool databaseDeleted = false;
    Exception? lastException;

    int attempt = 0;
    while (attempt < maxRetries) {
      try {
        // Delete from storage first if not already deleted
        if (!storageDeleted) {
          await _client!.storage.from(_bucketName).remove([document.storagePath]);
          storageDeleted = true;
        }

        // Then delete from database if not already deleted
        if (!databaseDeleted) {
          await _client!.from('documents').delete().eq('id', documentId);
          databaseDeleted = true;
        }

        // If both succeeded, return
        if (storageDeleted && databaseDeleted) {
          return;
        }
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        attempt++;

        // If we've exhausted retries, handle rollback
        if (attempt >= maxRetries) {
          // If storage was deleted but database wasn't, this is a partial failure
          // Log the issue but don't try to restore the file
          if (storageDeleted && !databaseDeleted) {
            print('Warning: File deleted from storage but database deletion failed');
            // Still try one more time to delete from database
            try {
              await _client!.from('documents').delete().eq('id', documentId);
              return; // Success on final attempt
            } catch (finalError) {
              print('Final database deletion attempt failed: $finalError');
            }
          }
          rethrow;
        }

        // Exponential backoff: wait before retrying
        await Future.delayed(Duration(milliseconds: 100 * (1 << attempt)));
      }
    }

    throw lastException ?? Exception('Delete failed after $maxRetries attempts');
  }

  /// Download a document from storage
  /// Includes retry logic for network failures
  Future<Uint8List> downloadDocument(String documentId, {int maxRetries = 3}) async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    // Get document to find storage path
    final docResponse = await _client!
        .from('documents')
        .select()
        .eq('id', documentId)
        .single();

    final document = Document.fromJson(docResponse);

    // Retry logic for download with exponential backoff
    int attempt = 0;
    Exception? lastException;

    while (attempt < maxRetries) {
      try {
        // Download file from storage
        final fileBytes = await _client!.storage
            .from(_bucketName)
            .download(document.storagePath);

        return fileBytes;
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        attempt++;

        // If we've exhausted retries, rethrow
        if (attempt >= maxRetries) {
          rethrow;
        }

        // Exponential backoff: wait before retrying
        await Future.delayed(Duration(milliseconds: 100 * (1 << attempt)));
      }
    }

    throw lastException ?? Exception('Download failed after $maxRetries attempts');
  }

  /// Move a document to a different entity association
  /// Updates the entity association and moves the file in storage if needed
  Future<Document> moveDocument({
    required String documentId,
    String? newApartmentId,
    String? newRoomId,
    String? newGuestId,
    int maxRetries = 3,
  }) async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    // Validate that at most one entity is specified
    final entityCount = [newApartmentId, newRoomId, newGuestId]
        .where((id) => id != null)
        .length;
    if (entityCount > 1) {
      throw Exception('Document can only be associated with one entity at a time');
    }

    // Validate that the destination entity exists
    if (newApartmentId != null || newRoomId != null || newGuestId != null) {
      final entityExists = await validateEntityExists(
        apartmentId: newApartmentId,
        roomId: newRoomId,
        guestId: newGuestId,
      );

      if (!entityExists) {
        String entityType = newApartmentId != null
            ? 'Apartment'
            : newRoomId != null
                ? 'Room'
                : 'Guest';
        String entityId = newApartmentId ?? newRoomId ?? newGuestId ?? '';
        throw Exception(
            'Cannot move document: The destination $entityType (ID: $entityId) does not exist. Please refresh and try again.');
      }
    }

    // Get the current document
    final docResponse = await _client!
        .from('documents')
        .select()
        .eq('id', documentId)
        .single();

    final currentDocument = Document.fromJson(docResponse);

    // Determine if we need to move the file in storage
    // (only if moving between different entity types)
    final currentEntityType = currentDocument.entityType;
    final newEntityType = newApartmentId != null
        ? 'apartment'
        : newRoomId != null
            ? 'room'
            : newGuestId != null
                ? 'guest'
                : null;

    String newStoragePath = currentDocument.storagePath;
    bool needsStorageMove = currentEntityType != newEntityType;

    if (needsStorageMove) {
      // Generate new storage path
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final uniqueId = '${currentDocument.uploadedBy}_$timestamp';

      if (newApartmentId != null) {
        newStoragePath = 'apartments/$newApartmentId/${uniqueId}_${currentDocument.fileName}';
      } else if (newRoomId != null) {
        newStoragePath = 'rooms/$newRoomId/${uniqueId}_${currentDocument.fileName}';
      } else if (newGuestId != null) {
        newStoragePath = 'guests/$newGuestId/${uniqueId}_${currentDocument.fileName}';
      } else {
        newStoragePath = 'general/${uniqueId}_${currentDocument.fileName}';
      }
    }

    // Retry logic for move operation
    int attempt = 0;
    Exception? lastException;
    bool fileMovedInStorage = false;

    while (attempt < maxRetries) {
      try {
        // If we need to move in storage, do it first
        if (needsStorageMove && !fileMovedInStorage) {
          // Download the file
          final fileBytes = await _client!.storage
              .from(_bucketName)
              .download(currentDocument.storagePath);

          // Upload to new location
          await _client!.storage.from(_bucketName).uploadBinary(
                newStoragePath,
                fileBytes,
                fileOptions: FileOptions(
                  upsert: false,
                ),
              );

          fileMovedInStorage = true;

          // Delete from old location
          await _client!.storage
              .from(_bucketName)
              .remove([currentDocument.storagePath]);
        }

        // Update database with new entity association and storage path
        final updateData = {
          'apartment_id': newApartmentId,
          'room_id': newRoomId,
          'guest_id': newGuestId,
          'storage_path': newStoragePath,
          'updated_at': DateTime.now().toIso8601String(),
        };

        final response = await _client!
            .from('documents')
            .update(updateData)
            .eq('id', documentId)
            .select()
            .single();

        return Document.fromJson(response);
      } catch (e) {
        lastException = e is Exception ? e : Exception(e.toString());
        attempt++;

        // If we've exhausted retries, handle rollback
        if (attempt >= maxRetries) {
          // If we moved the file in storage but database update failed, try to rollback
          if (fileMovedInStorage) {
            try {
              // Try to restore the file to original location
              final fileBytes = await _client!.storage
                  .from(_bucketName)
                  .download(newStoragePath);

              await _client!.storage.from(_bucketName).uploadBinary(
                    currentDocument.storagePath,
                    fileBytes,
                    fileOptions: FileOptions(
                      upsert: true,
                    ),
                  );

              // Delete from new location
              await _client!.storage.from(_bucketName).remove([newStoragePath]);
            } catch (rollbackError) {
              print('Failed to rollback storage move: $rollbackError');
            }
          }
          rethrow;
        }

        // Exponential backoff: wait before retrying
        await Future.delayed(Duration(milliseconds: 100 * (1 << attempt)));
      }
    }

    throw lastException ?? Exception('Move failed after $maxRetries attempts');
  }

  /// Validate file size (10MB limit)
  bool validateFileSize(int fileSize) {
    return Document.validateFileSize(fileSize);
  }

  /// Validate file type
  bool validateFileType(String fileType) {
    return Document.validateFileType(fileType);
  }

  /// Calculate total storage used by a specific user
  /// Returns the total size in bytes
  int calculateStorageForUser(String userId) {
    return _documents
        .where((doc) => doc.uploadedBy == userId)
        .fold<int>(0, (sum, doc) => sum + doc.fileSize);
  }

  /// Calculate total storage used across all documents
  /// Returns the total size in bytes
  int calculateTotalStorage() {
    return _documents.fold<int>(0, (sum, doc) => sum + doc.fileSize);
  }

  /// Get storage usage formatted as a human-readable string
  String getFormattedStorageForUser(String userId) {
    final bytes = calculateStorageForUser(userId);
    return _formatBytes(bytes);
  }

  /// Get total storage usage formatted as a human-readable string
  String getFormattedTotalStorage() {
    final bytes = calculateTotalStorage();
    return _formatBytes(bytes);
  }

  /// Format bytes into human-readable format
  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  /// Check if user is approaching storage limit
  /// Returns true if user has used more than 80% of the 10MB limit per file
  /// or if total storage exceeds a threshold
  bool isApproachingStorageLimit(String userId, {int limitBytes = 100 * 1024 * 1024}) {
    final userStorage = calculateStorageForUser(userId);
    final threshold = (limitBytes * 0.8).toInt(); // 80% threshold
    return userStorage >= threshold;
  }

  /// Get storage usage percentage for a user
  /// Returns a value between 0.0 and 1.0
  double getStorageUsagePercentage(String userId, {int limitBytes = 100 * 1024 * 1024}) {
    final userStorage = calculateStorageForUser(userId);
    return (userStorage / limitBytes).clamp(0.0, 1.0);
  }

  /// Get apartment folders with document counts
  /// Returns a map of apartment ID to document count
  Future<Map<String, int>> getApartmentFolders() async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    try {
      // Get all apartments
      final apartmentsResponse = await _client!
          .from('apartments')
          .select('id');

      final apartments = apartmentsResponse as List;
      final folderMap = <String, int>{};

      // Count documents for each apartment
      for (final apartment in apartments) {
        final apartmentId = apartment['id'] as String;
        final count = _documents.where((doc) => doc.apartmentId == apartmentId).length;
        folderMap[apartmentId] = count;
      }

      return folderMap;
    } catch (e) {
      print('Error loading apartment folders: $e');
      rethrow;
    }
  }

  /// Get room folders with document counts
  /// Returns a map of room ID to document count
  Future<Map<String, int>> getRoomFolders() async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    try {
      // Get all rooms
      final roomsResponse = await _client!
          .from('rooms')
          .select('id');

      final rooms = roomsResponse as List;
      final folderMap = <String, int>{};

      // Count documents for each room
      for (final room in rooms) {
        final roomId = room['id'] as String;
        final count = _documents.where((doc) => doc.roomId == roomId).length;
        folderMap[roomId] = count;
      }

      return folderMap;
    } catch (e) {
      print('Error loading room folders: $e');
      rethrow;
    }
  }

  /// Get guest folders with document counts
  /// Returns a map of guest ID to document count
  Future<Map<String, int>> getGuestFolders() async {
    if (_client == null) throw Exception('Unable to connect to the server. Please check your internet connection.');

    try {
      // Get all guests
      final guestsResponse = await _client!
          .from('guests')
          .select('id');

      final guests = guestsResponse as List;
      final folderMap = <String, int>{};

      // Count documents for each guest
      for (final guest in guests) {
        final guestId = guest['id'] as String;
        final count = _documents.where((doc) => doc.guestId == guestId).length;
        folderMap[guestId] = count;
      }

      return folderMap;
    } catch (e) {
      print('Error loading guest folders: $e');
      rethrow;
    }
  }

  /// Manually refresh documents data from the database
  Future<void> refreshDocuments() async {
    if (_client == null) {
      throw Exception('Unable to connect to the server. Please check your internet connection.');
    }

    try {
      final documentsResponse = await _client!
          .from('documents')
          .select()
          .order('uploaded_at', ascending: false)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw TimeoutException(
                'Failed to connect to Supabase. Please check your internet connection.'),
          );

      _documents = (documentsResponse as List)
          .map((json) => Document.fromJson(json))
          .toList();
      _documentsController.add(_documents);
    } catch (e) {
      print('Error refreshing documents: $e');
      rethrow;
    }
  }

  /// Dispose of resources
  void dispose() {
    _reconnectionTimer?.cancel();
    _documentsSubscription?.unsubscribe();
    _documentsController.close();
  }
}
