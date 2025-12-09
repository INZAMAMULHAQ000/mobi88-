# Document Manager Design Document

## Overview

The Document Manager module provides comprehensive document management capabilities within the apartment management system through a standalone file-manager interface. It enables users to upload, view, update, move, and delete documents with real-time synchronization across all clients. The module features a tree-based navigation system with expandable branches for Apartments, Rooms, and Guests, allowing users to browse and manage documents organized by entity associations.

The module integrates with Supabase Storage for file storage and Supabase Database for metadata management, following the existing architectural patterns established in the codebase. The design follows the repository pattern already implemented in the application, with a dedicated `DocumentRepository` handling all document operations. The UI layer consists of a main Document Manager screen with tree navigation, along with reusable widgets for document upload, listing, and management that can also be integrated into entity detail screens.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                            UI Layer                                      │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │              Document Manager Screen                             │   │
│  │  ┌─────────────────┐         ┌──────────────────────────────┐   │   │
│  │  │  Tree           │         │  Document Content Area       │   │   │
│  │  │  Navigation     │         │  ┌────────────────────────┐  │   │   │
│  │  │  - Apartments   │         │  │  Document List Widget  │  │   │   │
│  │  │  - Rooms        │         │  │  - File icons          │  │   │   │
│  │  │  - Guests       │         │  │  - Metadata display    │  │   │   │
│  │  │                 │         │  │  - Action buttons      │  │   │   │
│  │  └─────────────────┘         │  └────────────────────────┘  │   │   │
│  │                               │  ┌────────────────────────┐  │   │   │
│  │                               │  │  Upload Widget         │  │   │   │
│  │                               │  └────────────────────────┘  │   │   │
│  │                               └──────────────────────────────┘   │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                                                           │
│  Reusable Widgets:                                                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐                  │
│  │  Document    │  │  Document    │  │  Document    │                  │
│  │  Upload      │  │  List        │  │  Actions     │                  │
│  │  Widget      │  │  Widget      │  │  Widget      │                  │
│  └──────────────┘  └──────────────┘  └──────────────┘                  │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         Controller Layer                                 │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                    DocumentController                            │   │
│  │  - Manages document state and tree navigation state             │   │
│  │  - Handles user interactions (upload, move, delete, etc.)       │   │
│  │  - Tracks selected entity folder                                │   │
│  │  - Coordinates with repository                                  │   │
│  └──────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                        Repository Layer                                  │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                    DocumentRepository                            │   │
│  │  - CRUD operations (including move between entities)            │   │
│  │  - Real-time subscriptions                                      │   │
│  │  - Data caching                                                 │   │
│  │  - Storage operations                                           │   │
│  │  - Entity folder structure queries                              │   │
│  └──────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                         Supabase Layer                                   │
│  ┌──────────────┐              ┌──────────────┐                         │
│  │  Supabase    │              │  Supabase    │                         │
│  │  Storage     │              │  Database    │                         │
│  │  (Files)     │              │  (Metadata)  │                         │
│  └──────────────┘              └──────────────┘                         │
└─────────────────────────────────────────────────────────────────────────┘
```

### Component Responsibilities

**UI Layer:**
- `DocumentManagerScreen`: Main screen with tree navigation and document content area
- `TreeNavigationWidget`: Displays expandable branches for Apartments, Rooms, and Guests
- `DocumentUploadWidget`: Handles file selection and upload initiation
- `DocumentListWidget`: Displays documents with metadata and actions
- `DocumentActionsWidget`: Provides rename, download, delete, and move actions

**Controller Layer:**
- `DocumentController`: Manages document state, tree navigation state, selected entity folder, handles user interactions, and coordinates with the repository

**Repository Layer:**
- `DocumentRepository`: Singleton repository managing all document operations, caching, real-time updates, and entity folder queries

**Supabase Layer:**
- Storage: Stores actual document files in organized buckets
- Database: Stores document metadata with relationships to entities

## Components and Interfaces

### Data Model

```dart
class Document {
  final String id;
  final String fileName;
  final String fileType;
  final int fileSize;
  final DateTime uploadedAt;
  final String uploadedBy;
  final String? apartmentId;
  final String? roomId;
  final String? guestId;
  final String storagePath;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
```

### DocumentRepository Interface

```dart
class DocumentRepository {
  // Singleton instance
  static final DocumentRepository _instance = DocumentRepository._internal();
  factory DocumentRepository() => _instance;
  
  // Streams for real-time updates
  Stream<List<Document>> get documentsStream;
  Stream<List<Document>> getDocumentsForEntity({
    String? apartmentId,
    String? roomId,
    String? guestId,
  });
  
  // CRUD Operations
  Future<Document> uploadDocument({
    required Uint8List fileBytes,
    required String fileName,
    required String fileType,
    String? apartmentId,
    String? roomId,
    String? guestId,
  });
  
  Future<Document> updateDocument(Document document);
  Future<void> deleteDocument(String documentId);
  Future<Uint8List> downloadDocument(String documentId);
  
  // Move operation
  Future<Document> moveDocument({
    required String documentId,
    String? newApartmentId,
    String? newRoomId,
    String? newGuestId,
  });
  
  // Entity folder queries
  Future<Map<String, int>> getApartmentFolders();
  Future<Map<String, int>> getRoomFolders();
  Future<Map<String, int>> getGuestFolders();
  
  // Validation
  bool validateFileSize(int fileSize);
  bool validateFileType(String fileType);
  
  // Initialization
  Future<void> initialize();
  void dispose();
}
```

### DocumentController Interface

```dart
class DocumentController extends ChangeNotifier {
  // State management
  List<Document> get documents;
  bool get isLoading;
  String? get error;
  
  // Tree navigation state
  String? get selectedEntityType; // 'apartment', 'room', or 'guest'
  String? get selectedEntityId;
  Map<String, bool> get expandedBranches; // Track which branches are expanded
  
  // Entity folder data
  Map<String, int> get apartmentFolders; // entityId -> document count
  Map<String, int> get roomFolders;
  Map<String, int> get guestFolders;
  
  // Operations
  Future<void> uploadDocument(PlatformFile file, {
    String? apartmentId,
    String? roomId,
    String? guestId,
  });
  
  Future<void> renameDocument(String documentId, String newName);
  Future<void> deleteDocument(String documentId);
  Future<void> downloadDocument(String documentId);
  
  Future<void> moveDocument({
    required String documentId,
    String? newApartmentId,
    String? newRoomId,
    String? newGuestId,
  });
  
  // Tree navigation
  void selectEntityFolder(String entityType, String entityId);
  void toggleBranch(String branchName);
  Future<void> loadEntityFolders();
  
  // Filtering
  void filterByEntity({
    String? apartmentId,
    String? roomId,
    String? guestId,
  });
}
```

## Data Models

### Document Model

The `Document` model represents a file with its metadata:

```dart
class Document {
  const Document({
    required this.id,
    required this.fileName,
    required this.fileType,
    required this.fileSize,
    required this.uploadedAt,
    required this.uploadedBy,
    this.apartmentId,
    this.roomId,
    this.guestId,
    required this.storagePath,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String fileName;
  final String fileType;
  final int fileSize; // in bytes
  final DateTime uploadedAt;
  final String uploadedBy; // user ID
  final String? apartmentId;
  final String? roomId;
  final String? guestId;
  final String storagePath; // path in Supabase Storage
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Document.fromJson(Map<String, dynamic> json);
  Map<String, dynamic> toJson();
  Document copyWith({...});
}
```

### Database Schema

**documents table:**
```sql
CREATE TABLE documents (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  file_name TEXT NOT NULL,
  file_type TEXT NOT NULL,
  file_size INTEGER NOT NULL,
  uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  uploaded_by UUID NOT NULL,
  apartment_id UUID REFERENCES apartments(id) ON DELETE CASCADE,
  room_id UUID REFERENCES rooms(id) ON DELETE CASCADE,
  guest_id UUID REFERENCES guests(id) ON DELETE CASCADE,
  storage_path TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  
  CONSTRAINT valid_entity_association CHECK (
    (apartment_id IS NOT NULL)::int +
    (room_id IS NOT NULL)::int +
    (guest_id IS NOT NULL)::int <= 1
  )
);

CREATE INDEX idx_documents_apartment ON documents(apartment_id);
CREATE INDEX idx_documents_room ON documents(room_id);
CREATE INDEX idx_documents_guest ON documents(guest_id);
CREATE INDEX idx_documents_uploaded_at ON documents(uploaded_at DESC);
```

### Storage Structure

**Supabase Storage Bucket:**
```
documents/
├── apartments/
│   └── {apartment_id}/
│       └── {document_id}_{filename}
├── rooms/
│   └── {room_id}/
│       └── {document_id}_{filename}
└── guests/
    └── {guest_id}/
        └── {document_id}_{filename}
```


## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Upload stores files in storage

*For any* valid document file (PDF, JPG, PNG, Excel, Word), when uploaded, the file should be successfully stored in Supabase Storage and retrievable.
**Validates: Requirements 1.1**

### Property 2: Upload stores complete metadata

*For any* uploaded document, the database record should contain all required metadata fields: filename, file type, file size, upload timestamp, and uploader user ID.
**Validates: Requirements 1.2**

### Property 3: Invalid file types are rejected

*For any* file with an unsupported file type, the upload operation should be rejected with an error.
**Validates: Requirements 1.3**

### Property 4: Successful uploads show confirmation

*For any* successful document upload, a success confirmation message should be displayed to the user.
**Validates: Requirements 1.4**

### Property 5: Document list shows all documents

*For any* set of uploaded documents, the document list view should display all documents accessible to the user.
**Validates: Requirements 2.1**

### Property 6: Document entries show all required fields

*For any* document entry displayed, the rendered output should contain the file preview icon, document name, owner name, upload timestamp, and file type.
**Validates: Requirements 2.2**

### Property 7: Documents are sorted by timestamp

*For any* set of documents with different upload timestamps, the displayed list should be ordered with newest documents first.
**Validates: Requirements 2.4**

### Property 8: File types have visual indicators

*For any* document with a specific file type, an appropriate visual indicator (icon) should be displayed.
**Validates: Requirements 2.5**

### Property 9: Rename updates database

*For any* document and any valid new filename, renaming the document should update the filename in the database.
**Validates: Requirements 3.2**

### Property 10: Empty names are rejected

*For any* document, attempting to rename it with an empty string or whitespace-only string should be rejected and the original filename preserved.
**Validates: Requirements 3.3**

### Property 11: Rename updates UI immediately

*For any* successfully renamed document, the UI should immediately reflect the new filename without manual refresh.
**Validates: Requirements 3.4**

### Property 12: Failed rename preserves original name

*For any* document where rename fails, the original filename should be preserved in both the database and UI.
**Validates: Requirements 3.5**

### Property 13: Delete removes file from storage

*For any* document, when deletion is confirmed, the file should be removed from Supabase Storage and no longer retrievable.
**Validates: Requirements 4.2**

### Property 14: Delete removes metadata from database

*For any* document, when deletion is confirmed, the metadata record should be removed from the database.
**Validates: Requirements 4.3**

### Property 15: Delete updates UI immediately

*For any* successfully deleted document, the document should be removed from the displayed list immediately without manual refresh.
**Validates: Requirements 4.4**

### Property 16: Failed delete preserves document

*For any* document where deletion fails, the document should remain in both storage and database.
**Validates: Requirements 4.5**

### Property 17: Upload broadcasts to all clients

*For any* document upload, all connected clients should receive a real-time update notification.
**Validates: Requirements 5.1**

### Property 18: Delete broadcasts to all clients

*For any* document deletion, all connected clients should receive a real-time update notification.
**Validates: Requirements 5.2**

### Property 19: Rename broadcasts to all clients

*For any* document rename, all connected clients should receive a real-time update notification with the new filename.
**Validates: Requirements 5.3**

### Property 20: Reconnection after connection loss

*For any* real-time connection loss, the system should automatically attempt to reconnect.
**Validates: Requirements 5.5**

### Property 21: Download retrieves correct file

*For any* uploaded document, downloading it should retrieve the exact same file content that was originally uploaded (round-trip property).
**Validates: Requirements 6.1**

### Property 22: Download preserves filename

*For any* document with a specific filename, downloading it should provide the file with the original filename.
**Validates: Requirements 6.2**

### Property 23: Failed download shows error

*For any* document where download fails, an error message should be displayed to the user.
**Validates: Requirements 6.3**

### Property 24: Documents can be associated with entities

*For any* document upload, the document should be successfully associable with an apartment, room, or guest entity.
**Validates: Requirements 7.1**

### Property 25: Filtering returns only matching documents

*For any* entity (apartment, room, or guest), filtering documents by that entity should return only documents associated with that specific entity.
**Validates: Requirements 7.2**

### Property 26: Cascade deletion removes documents

*For any* entity with associated documents, deleting the entity should also remove all associated documents from both storage and database.
**Validates: Requirements 7.3**

### Property 27: File size validation

*For any* file with size exceeding 10MB, the upload should be rejected with an error message.
**Validates: Requirements 8.1**

### Property 28: Storage usage tracking

*For any* set of uploaded documents, the total storage consumed should equal the sum of all individual file sizes.
**Validates: Requirements 8.3**

### Property 29: Upload success message includes document name

*For any* successfully uploaded document, the success message displayed should contain the document's filename.
**Validates: Requirements 9.1**

### Property 30: Upload spinner stops after completion

*For any* document upload (successful or failed), the upload progress spinner should stop displaying after the operation completes.
**Validates: Requirements 9.2**

### Property 31: Uploaded document appears immediately in list

*For any* successfully uploaded document, the document should appear in the document list immediately without requiring a manual refresh.
**Validates: Requirements 9.3**

### Property 32: Uploaded document has all action options

*For any* document displayed in the list, the document should have view, download, and delete action options available.
**Validates: Requirements 9.4**

### Property 33: Branch expansion shows all entities

*For any* entity type (apartment, room, or guest), when the branch is expanded, all entities of that type should be displayed as subfolders.
**Validates: Requirements 11.4**

### Property 34: Entity folder displays name and document count

*For any* entity folder displayed in the tree, the folder should show the entity name and the count of documents associated with that entity.
**Validates: Requirements 11.5**

### Property 35: Folder selection filters documents correctly

*For any* entity folder, when selected, the document list should display only documents associated with that specific entity.
**Validates: Requirements 12.1**

### Property 36: Document display includes all required fields

*For any* document displayed in the entity folder view, the display should include filename, file type, uploaded date, and file size.
**Validates: Requirements 12.2**

### Property 37: Folder selection highlights in tree

*For any* selected entity folder, the folder should be visually highlighted in the tree navigation.
**Validates: Requirements 12.4**

### Property 38: Folder selection updates document list

*For any* two different entity folders, selecting one then the other should update the document list to show documents for the newly selected entity.
**Validates: Requirements 12.5**

### Property 39: Move dialog shows all entity folders

*For any* document when move is initiated, the move dialog should display all available entity folders organized by branch (Apartments, Rooms, Guests).
**Validates: Requirements 13.1**

### Property 40: Move updates document association

*For any* document and any valid destination entity, moving the document should update the document's entity association to the new entity.
**Validates: Requirements 13.2**

### Property 41: Move removes document from current view

*For any* document in a folder view, when moved to a different entity, the document should be removed from the current folder view and the document count should be updated.
**Validates: Requirements 13.3**

### Property 42: Move broadcasts to all clients

*For any* document move operation, all connected clients should receive a real-time update notification reflecting the change.
**Validates: Requirements 13.4**

### Property 43: Failed move preserves original location

*For any* document where move fails, the document should remain associated with its original entity and visible in the original folder view.
**Validates: Requirements 13.5**

### Property 44: File type icons are displayed

*For any* document with a recognized file type (PDF, JPG, PNG, Excel, Word), an appropriate icon should be displayed.
**Validates: Requirements 14.1**

### Property 45: Folder shows document count

*For any* entity folder containing documents, the folder should display the count of documents it contains.
**Validates: Requirements 14.2**

### Property 46: Upload button appears when folder selected

*For any* selected entity folder, an upload button should be displayed in the main content area.
**Validates: Requirements 15.1**

### Property 47: Upload associates with selected entity

*For any* file uploaded while an entity folder is selected, the document should be associated with that selected entity.
**Validates: Requirements 15.3**

### Property 48: Upload appears immediately in current view

*For any* document uploaded to the currently selected entity folder, the document should appear in the folder view immediately without manual refresh.
**Validates: Requirements 15.4**

## Error Handling

### Upload Errors

1. **File Size Exceeded**: Display clear error message indicating the 10MB limit
2. **Unsupported File Type**: Display list of supported formats
3. **Storage Upload Failed**: Retry mechanism with exponential backoff
4. **Network Timeout**: Display connection error with retry option
5. **Insufficient Permissions**: Display permission error message

### Download Errors

1. **File Not Found**: Display error indicating file may have been deleted
2. **Network Error**: Retry mechanism with user notification
3. **Storage Access Failed**: Display storage error message

### Delete Errors

1. **Storage Delete Failed**: Rollback database deletion, display error
2. **Database Delete Failed**: Attempt storage cleanup, display error
3. **Concurrent Modification**: Refresh data and prompt user to retry

### Real-time Sync Errors

1. **Connection Lost**: Automatic reconnection with exponential backoff
2. **Subscription Failed**: Log error and attempt resubscription
3. **Update Conflict**: Refresh data from server

### Validation Errors

1. **Empty Filename**: Display validation error
2. **Invalid Entity Association**: Display error indicating entity not found
3. **Duplicate Filename**: Allow duplicate names but ensure unique IDs

## Testing Strategy

### Unit Testing

Unit tests will verify specific behaviors and edge cases:

1. **File Type Validation**: Test supported and unsupported file types
2. **File Size Validation**: Test files at boundary (exactly 10MB, 10MB + 1 byte)
3. **Filename Validation**: Test empty strings, whitespace, special characters
4. **Entity Association**: Test valid and invalid entity IDs
5. **Storage Path Generation**: Test path generation for different entity types
6. **Metadata Extraction**: Test extraction of file metadata

### Property-Based Testing

Property-based tests will verify universal properties across many inputs using the `test` package with custom generators. Each property test will run a minimum of 100 iterations.

**Testing Framework**: Dart's built-in `test` package with custom property-based testing utilities

**Property Test Implementation**:
- Each property-based test will be tagged with a comment referencing the design document property
- Format: `// Feature: document-manager, Property {number}: {property_text}`
- Tests will use custom generators for documents, filenames, file types, and entity IDs
- Each test will run 100+ iterations with randomized inputs

**Key Property Tests**:

1. **Upload Round-Trip** (Property 21): Generate random files, upload, download, verify content matches
2. **Metadata Completeness** (Property 2): Generate random documents, verify all metadata fields present
3. **Sort Order** (Property 7): Generate documents with random timestamps, verify sort order
4. **Filtering** (Property 25, 35): Generate documents for different entities, verify filtering correctness
5. **Validation** (Properties 3, 10, 27): Generate invalid inputs, verify rejection
6. **Real-time Sync** (Properties 17-19, 42): Simulate multiple clients, verify all receive updates
7. **Cascade Deletion** (Property 26): Create entities with documents, delete entities, verify cleanup
8. **Storage Calculation** (Property 28): Upload multiple documents, verify total storage calculation
9. **Move Operations** (Properties 40, 41, 43): Generate random documents and entities, test move operations
10. **Tree Navigation** (Properties 33, 34, 37, 38): Test branch expansion, folder display, and selection
11. **Document Display** (Properties 36, 44, 45): Test document field display and icon rendering
12. **Upload from Tree** (Properties 46, 47, 48): Test upload button state and document association

### Integration Testing

Integration tests will verify end-to-end workflows:

1. **Complete Upload Flow**: File selection → upload → storage → database → UI update
2. **Complete Delete Flow**: Delete initiation → confirmation → storage removal → database removal → UI update
3. **Real-time Sync Flow**: Upload on client A → verify update on client B
4. **Entity Association Flow**: Create entity → upload document → verify association → delete entity → verify cascade

### Test Data Generators

Custom generators for property-based testing:

```dart
// Generate random valid file types
String generateValidFileType();

// Generate random invalid file types
String generateInvalidFileType();

// Generate random file content
Uint8List generateFileContent(int size);

// Generate random document metadata
Document generateDocument({
  String? apartmentId,
  String? roomId,
  String? guestId,
});

// Generate random filename
String generateFilename();

// Generate random entity ID
String generateEntityId();
```

## Implementation Phases

### Phase 1: Core Infrastructure
- Document model and database schema
- DocumentRepository with basic CRUD operations
- Storage bucket setup and configuration
- File upload and download functionality

### Phase 2: UI Components
- Document upload widget
- Document list widget
- Document actions (rename, delete, download)
- File type icons and preview

### Phase 3: Real-time Sync
- Real-time subscriptions for document changes
- Broadcast updates to all clients
- Connection resilience and reconnection

### Phase 4: Entity Integration
- Entity association logic
- Filtering by entity
- Cascade deletion rules
- Integration with existing screens

### Phase 5: Validation and Error Handling
- File size and type validation
- Storage usage tracking
- Comprehensive error handling
- User feedback and messaging

### Phase 6: Document Manager Screen and Tree Navigation
- Create Document Manager main screen
- Implement tree navigation widget with expandable branches
- Add entity folder display with document counts
- Implement folder selection and highlighting
- Connect tree navigation to document list filtering

### Phase 7: Move Operations
- Add move document functionality to repository
- Create move dialog UI with entity folder selection
- Implement move operation with real-time updates
- Add error handling for move failures
- Update document counts after moves

### Phase 8: Upload from Tree View
- Add upload button to Document Manager screen
- Implement upload with selected entity association
- Update folder view immediately after upload
- Handle upload button state based on folder selection

## Security Considerations

### Storage Security

1. **Row Level Security (RLS)**: Enable RLS on documents table
2. **Storage Policies**: Restrict access to authenticated users only
3. **File Type Validation**: Server-side validation of file types
4. **File Size Limits**: Enforce 10MB limit at storage level

### Access Control

1. **User Authentication**: Require authentication for all operations
2. **Entity Ownership**: Verify user has access to associated entities
3. **Document Ownership**: Track uploader and restrict modifications

### Data Privacy

1. **Secure URLs**: Use signed URLs for downloads with expiration
2. **Metadata Protection**: Ensure metadata only visible to authorized users
3. **Audit Trail**: Log all document operations for compliance

## Performance Considerations

### Optimization Strategies

1. **Lazy Loading**: Load documents on-demand for large lists
2. **Pagination**: Implement pagination for document lists
3. **Caching**: Cache document metadata in repository
4. **Thumbnail Generation**: Generate thumbnails for image files
5. **Compression**: Compress files before upload when appropriate

### Scalability

1. **Storage Buckets**: Organize files by entity type for better performance
2. **Database Indexing**: Index frequently queried fields (entity IDs, timestamps)
3. **Connection Pooling**: Reuse Supabase connections efficiently
4. **Batch Operations**: Support bulk upload and delete operations

## Dependencies

### External Packages

- `supabase_flutter: ^2.5.0` - Supabase client for storage and database
- `file_picker: ^8.0.0` - File selection from device
- `path_provider: ^2.1.3` - Access to device storage paths
- `mime: ^1.0.0` - MIME type detection (to be added)

### Internal Dependencies

- `DataRepository` - For entity validation
- `SupabaseConfig` - For Supabase client access
- Existing models (Apartment, Room, Guest) - For entity associations
