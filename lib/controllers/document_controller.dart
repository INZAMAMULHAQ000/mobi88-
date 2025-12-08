import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../models/document.dart';
import '../repositories/document_repository.dart';

class DocumentController extends ChangeNotifier {
  final DocumentRepository _repository = DocumentRepository();

  List<Document> _documents = [];
  bool _isLoading = false;
  String? _error;
  double _uploadProgress = 0.0;

  // Getters
  List<Document> get documents => _documents;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;

  StreamSubscription<List<Document>>? _subscription;

  // Entity filter state
  String? _filterApartmentId;
  String? _filterRoomId;
  String? _filterGuestId;

  DocumentController() {
    _initialize();
  }

  void _initialize() {
    _subscription = _repository.documentsStream.listen(
      (documents) {
        _documents = documents;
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

  /// Upload a document with progress tracking
  Future<void> uploadDocument({
    required Uint8List fileBytes,
    required String fileName,
    required String fileType,
    String? apartmentId,
    String? roomId,
    String? guestId,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      _uploadProgress = 0.0;
      notifyListeners();

      // Simulate progress updates (since Supabase doesn't provide real-time progress)
      _uploadProgress = 0.3;
      notifyListeners();

      await _repository.uploadDocument(
        fileBytes: fileBytes,
        fileName: fileName,
        fileType: fileType,
        apartmentId: apartmentId,
        roomId: roomId,
        guestId: guestId,
      );

      _uploadProgress = 1.0;
      notifyListeners();

      // Reset progress after a short delay
      await Future.delayed(const Duration(milliseconds: 500));
      _uploadProgress = 0.0;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _uploadProgress = 0.0;
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Rename a document
  Future<void> renameDocument(String documentId, String newName) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Find the document
      final document = _documents.firstWhere((d) => d.id == documentId);

      // Update with new name
      await _repository.updateDocument(
        document.copyWith(fileName: newName),
      );
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Delete a document (confirmation should be handled by UI)
  Future<void> deleteDocument(String documentId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.deleteDocument(documentId);
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Download a document
  Future<Uint8List> downloadDocument(String documentId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final fileBytes = await _repository.downloadDocument(documentId);

      _isLoading = false;
      notifyListeners();

      return fileBytes;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  /// Filter documents by entity
  void filterByEntity({
    String? apartmentId,
    String? roomId,
    String? guestId,
  }) {
    _filterApartmentId = apartmentId;
    _filterRoomId = roomId;
    _filterGuestId = guestId;

    // Cancel existing subscription
    _subscription?.cancel();

    // Subscribe to filtered stream
    if (apartmentId != null || roomId != null || guestId != null) {
      _subscription = _repository
          .getDocumentsForEntity(
            apartmentId: apartmentId,
            roomId: roomId,
            guestId: guestId,
          )
          .listen(
            (documents) {
              _documents = documents;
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
    } else {
      // No filter, subscribe to all documents
      _subscription = _repository.documentsStream.listen(
        (documents) {
          _documents = documents;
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
  }

  /// Clear entity filter and show all documents
  void clearFilter() {
    filterByEntity();
  }

  /// Get the current filter state
  Map<String, String?> get currentFilter => {
        'apartmentId': _filterApartmentId,
        'roomId': _filterRoomId,
        'guestId': _filterGuestId,
      };

  /// Get document by ID
  Document? getDocumentById(String documentId) {
    try {
      return _documents.firstWhere((d) => d.id == documentId);
    } catch (e) {
      return null;
    }
  }

  /// Calculate total storage used by a specific user
  /// Returns the total size in bytes
  int calculateStorageForUser(String userId) {
    return _repository.calculateStorageForUser(userId);
  }

  /// Calculate total storage used across all documents
  /// Returns the total size in bytes
  int calculateTotalStorage() {
    return _repository.calculateTotalStorage();
  }

  /// Get storage usage formatted as a human-readable string
  String getFormattedStorageForUser(String userId) {
    return _repository.getFormattedStorageForUser(userId);
  }

  /// Get total storage usage formatted as a human-readable string
  String getFormattedTotalStorage() {
    return _repository.getFormattedTotalStorage();
  }

  /// Check if user is approaching storage limit
  bool isApproachingStorageLimit(String userId, {int limitBytes = 100 * 1024 * 1024}) {
    return _repository.isApproachingStorageLimit(userId, limitBytes: limitBytes);
  }

  /// Get storage usage percentage for a user
  /// Returns a value between 0.0 and 1.0
  double getStorageUsagePercentage(String userId, {int limitBytes = 100 * 1024 * 1024}) {
    return _repository.getStorageUsagePercentage(userId, limitBytes: limitBytes);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
