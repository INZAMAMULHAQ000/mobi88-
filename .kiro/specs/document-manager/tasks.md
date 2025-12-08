# Implementation Plan

- [x] 1. Set up database schema and storage infrastructure





  - Create documents table in Supabase with proper indexes and constraints
  - Set up Supabase Storage bucket for documents with appropriate policies
  - Configure Row Level Security (RLS) policies for documents table
  - Add mime package dependency to pubspec.yaml
  - _Requirements: 1.1, 1.2, 7.1, 7.3, 8.1_

- [x] 2. Create Document model and core data structures





  - Implement Document model class with fromJson, toJson, and copyWith methods
  - Add file type enum and extension methods for supported formats
  - Implement file size and type validation helper methods
  - _Requirements: 1.1, 1.2, 1.3, 8.1_

- [x] 2.1 Write property test for Document model


  - **Property 2: Upload stores complete metadata**
  - **Validates: Requirements 1.2**

- [x] 3. Implement DocumentRepository with basic CRUD operations








  - Create DocumentRepository singleton following existing repository pattern
  - Implement uploadDocument method with storage and database operations
  - Implement deleteDocument method with cascade deletion from storage and database
  - Implement updateDocument method for metadata updates (rename)
  - Implement downloadDocument method to retrieve files from storage
  - Add document caching and stream controllers for real-time updates
  - _Requirements: 1.1, 1.2, 3.2, 4.2, 4.3, 6.1_

- [x] 3.1 Write property test for upload and download round-trip


  - **Property 21: Download retrieves correct file**
  - **Validates: Requirements 6.1**



- [x] 3.2 Write property test for metadata completeness


  - **Property 2: Upload stores complete metadata**
  - **Validates: Requirements 1.2**

- [x] 3.3 Write property test for delete operations





  - **Property 13: Delete removes file from storage**
  - **Property 14: Delete removes metadata from database**
  - **Validates: Requirements 4.2, 4.3**

- [x] 4. Add file validation and error handling





  - Implement file type validation against supported formats
  - Implement file size validation (10MB limit)
  - Add error handling for upload failures with retry logic
  - Add error handling for download failures
  - Add error handling for delete failures with rollback
  - _Requirements: 1.3, 8.1, 8.2_

- [x] 4.1 Write property test for file type validation


  - **Property 3: Invalid file types are rejected**
  - **Validates: Requirements 1.3**

- [x] 4.2 Write property test for file size validation


  - **Property 27: File size validation**
  - **Validates: Requirements 8.1**

- [x] 4.3 Write property test for filename validation


  - **Property 10: Empty names are rejected**
  - **Validates: Requirements 3.3**

- [x] 5. Implement real-time subscriptions for documents





  - Set up real-time subscription for documents table changes
  - Implement handlers for INSERT, UPDATE, DELETE events
  - Add automatic reconnection logic for connection failures
  - Update cached documents and broadcast to stream controllers
  - _Requirements: 5.1, 5.2, 5.3, 5.5_

- [x] 5.1 Write property test for real-time broadcasts

  - **Property 17: Upload broadcasts to all clients**
  - **Property 18: Delete broadcasts to all clients**
  - **Property 19: Rename broadcasts to all clients**
  - **Validates: Requirements 5.1, 5.2, 5.3**

- [x] 6. Implement entity association and filtering





  - Add methods to filter documents by apartmentId, roomId, or guestId
  - Implement getDocumentsForEntity method with proper filtering
  - Add validation to ensure entity exists before association
  - Implement cascade deletion when parent entities are deleted
  - _Requirements: 7.1, 7.2, 7.3, 7.4_

- [x] 6.1 Write property test for document filtering


  - **Property 25: Filtering returns only matching documents**
  - **Validates: Requirements 7.2**

- [x] 6.2 Write property test for cascade deletion


  - **Property 26: Cascade deletion removes documents**
  - **Validates: Requirements 7.3**

- [x] 7. Create DocumentController for state management





  - Implement DocumentController extending ChangeNotifier
  - Add state properties (documents list, isLoading, error)
  - Implement uploadDocument method with progress tracking
  - Implement renameDocument method
  - Implement deleteDocument method with confirmation
  - Implement downloadDocument method
  - Add filtering methods for entity-specific views
  - _Requirements: 1.1, 1.4, 3.2, 4.1, 6.2_

- [x] 7.1 Write unit tests for DocumentController state management

  - Test loading states during operations
  - Test error state handling
  - Test document list updates
  - _Requirements: 1.4, 3.4, 4.4_

- [x] 8. Build DocumentUploadWidget







  - Create widget for file selection using file_picker
  - Add file type and size validation before upload
  - Display upload progress indicator
  - Show success/error messages after upload
  - Support entity association (apartment, room, guest)
  - _Requirements: 1.1, 1.3, 1.4, 1.5, 7.1_

- [x] 8.1 Write unit tests for DocumentUploadWidget


  - Test file selection flow
  - Test validation error display
  - Test success message display
  - _Requirements: 1.3, 1.4_

- [x] 9. Build DocumentListWidget





  - Create widget to display list of documents
  - Show file preview icons based on file type
  - Display document name, owner, timestamp, and file type
  - Implement sorting by upload timestamp (newest first)
  - Show empty state message when no documents exist
  - Add pull-to-refresh functionality
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 9.1 Write property test for document sorting


  - **Property 7: Documents are sorted by timestamp**
  - **Validates: Requirements 2.4**

- [x] 9.2 Write property test for display completeness


  - **Property 6: Document entries show all required fields**
  - **Validates: Requirements 2.2**

- [x] 9.3 Write unit tests for DocumentListWidget


  - Test empty state display
  - Test file type icon rendering
  - _Requirements: 2.3, 2.5_

- [x] 10. Build DocumentActionsWidget





  - Create widget with rename, download, and delete actions
  - Implement rename dialog with validation
  - Implement delete confirmation dialog
  - Add download functionality with file saving
  - Show loading states during operations
  - Display error messages for failed operations
  - _Requirements: 3.1, 3.2, 3.3, 3.5, 4.1, 4.5, 6.2, 6.3, 6.4_

- [x] 10.1 Write property test for rename operations


  - **Property 9: Rename updates database**
  - **Property 11: Rename updates UI immediately**
  - **Validates: Requirements 3.2, 3.4**

- [x] 10.2 Write property test for download filename preservation


  - **Property 22: Download preserves filename**
  - **Validates: Requirements 6.2**

- [x] 10.3 Write unit tests for DocumentActionsWidget


  - Test rename dialog display
  - Test delete confirmation dialog
  - Test error message display
  - _Requirements: 3.1, 4.1, 6.3_

- [x] 11. Integrate documents into entity detail screens





  - Add document section to apartment detail screen
  - Add document section to room detail screen
  - Add document section to guest detail screen
  - Implement context-aware filtering (show only relevant documents)
  - Add "Add document" button to each entity screen
  - _Requirements: 7.1, 7.2, 7.4_

- [x] 11.1 Write integration tests for entity-document association


  - Test document upload from entity screens
  - Test document filtering by entity
  - Test cascade deletion when entity is deleted
  - _Requirements: 7.1, 7.2, 7.3_

- [x] 12. Implement storage usage tracking





  - Add method to calculate total storage per user
  - Display storage usage in UI
  - Show warning when approaching limits
  - _Requirements: 8.3, 8.4_

- [x] 12.1 Write property test for storage calculation


  - **Property 28: Storage usage tracking**
  - **Validates: Requirements 8.3**

- [x] 13. Add file type icons and preview support





  - Create icon mapping for different file types (PDF, JPG, PNG, Excel, Word)
  - Implement file type detection from extension
  - Add visual indicators for each file type
  - _Requirements: 2.5_

- [x] 13.1 Write property test for file type indicators


  - **Property 8: File types have visual indicators**
  - **Validates: Requirements 2.5**

- [x] 14. Checkpoint - Ensure all tests pass





  - Ensure all tests pass, ask the user if questions arise.

- [x] 15. Update DataRepository to handle document cascade deletion





  - Modify deleteApartment to check and handle associated documents
  - Modify deleteRoom to check and handle associated documents
  - Modify deleteGuest to check and handle associated documents
  - _Requirements: 7.3_

- [x] 15.1 Write integration tests for cascade deletion


  - Test apartment deletion with documents
  - Test room deletion with documents
  - Test guest deletion with documents
  - _Requirements: 7.3_

- [x] 16. Add comprehensive error handling and user feedback





  - Implement retry logic for network failures
  - Add user-friendly error messages for all failure scenarios
  - Implement loading indicators for all async operations
  - Add success confirmations for all operations
  - _Requirements: 1.4, 3.4, 3.5, 4.4, 4.5, 6.3_

- [x] 16.1 Write unit tests for error handling


  - Test network error retry logic
  - Test error message display
  - Test rollback on partial failures
  - _Requirements: 3.5, 4.5, 6.3_

- [ ] 17. Final checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

- [x] 18. Enhance upload success feedback with document name


  - Update DocumentUploadWidget to display document name in success message
  - Ensure success message auto-dismisses after 3 seconds
  - Verify spinner stops properly after upload completes
  - _Requirements: 9.1, 9.2, 9.5_

- [x] 18.1 Write property test for success message content


  - **Property 29: Upload success message includes document name**




  - **Validates: Requirements 9.1**



- [ ] 19. Verify real-time document list updates after upload
  - Ensure uploaded documents appear immediately in DocumentListWidget
  - Verify document list updates without manual refresh


  - Confirm all action options (view, download, delete) are available



  - _Requirements: 9.3, 9.4_

- [ ] 19.1 Write integration test for immediate document visibility
  - **Property 31: Uploaded document appears immediately in list**
  - **Validates: Requirements 9.3**

- [ ] 20. Final checkpoint - Verify upload UX improvements
  - Test complete upload flow with success feedback
  - Verify document appears immediately in list
  - Ensure all action options work correctly
  - Ensure all tests pass, ask the user if questions arise.
