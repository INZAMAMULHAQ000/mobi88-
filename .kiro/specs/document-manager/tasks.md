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


- [x] 21. Add move document functionality to DocumentRepository





  - Implement moveDocument method that updates entity associations
  - Update storage path if needed when moving between entity types
  - Add validation to ensure destination entity exists
  - Broadcast move events via real-time subscriptions
  - _Requirements: 13.2, 13.4_

- [x] 21.1 Write property test for move operations


  - **Property 40: Move updates document association**
  - **Property 43: Failed move preserves original location**
  - **Validates: Requirements 13.2, 13.5**


- [x] 21.2 Write property test for move real-time updates

  - **Property 42: Move broadcasts to all clients**
  - **Validates: Requirements 13.4**

- [x] 22. Extend DocumentController with tree navigation state





  - Add selectedEntityType and selectedEntityId properties
  - Add expandedBranches map to track branch expansion state
  - Add entity folder maps (apartmentFolders, roomFolders, guestFolders)
  - Implement selectEntityFolder method
  - Implement toggleBranch method
  - Implement loadEntityFolders method to fetch entity folder data
  - _Requirements: 11.2, 11.3, 11.4, 12.1, 12.4_

- [x] 22.1 Write unit tests for tree navigation state management


  - Test branch expansion/collapse
  - Test folder selection
  - Test entity folder loading
  - _Requirements: 11.2, 11.3, 12.4_

- [x] 23. Create Document Manager main screen





  - Create new screen file (document_manager_screen.dart)
  - Add navigation from home screen Document Manager card
  - Implement two-column layout (tree navigation + content area)
  - Add app bar with title and back button
  - Handle empty state when no documents exist
  - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_

- [x] 23.1 Write widget tests for Document Manager screen


  - Test navigation from home screen
  - Test screen layout and structure
  - Test empty state display
  - Test back navigation
  - _Requirements: 10.1, 10.4, 10.5_

- [x] 24. Build TreeNavigationWidget













  - Create widget to display expandable branches (Apartments, Rooms, Guests)
  - Implement branch expansion/collapse on tap
  - Display entity folders within expanded branches
  - Show entity name and document count for each folder
  - Highlight selected entity folder
  - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5, 12.4_

- [x] 24.1 Write property test for branch expansion


  - **Property 33: Branch expansion shows all entities**
  - **Validates: Requirements 11.4**

- [x] 24.2 Write property test for entity folder display


  - **Property 34: Entity folder displays name and document count**
  - **Property 45: Folder shows document count**
  - **Validates: Requirements 11.5, 14.2**

- [x] 24.3 Write property test for folder highlighting


  - **Property 37: Folder selection highlights in tree**
  - **Validates: Requirements 12.4**

- [x] 25. Connect tree navigation to document filtering





  - Update DocumentController to filter documents when folder is selected
  - Implement folder selection handler in Document Manager screen
  - Update document list to show only documents for selected entity
  - Update document list when different folder is selected
  - _Requirements: 12.1, 12.5_

- [x] 25.1 Write property test for folder selection filtering


  - **Property 35: Folder selection filters documents correctly**
  - **Property 38: Folder selection updates document list**
  - **Validates: Requirements 12.1, 12.5**

- [x] 26. Add move document action to DocumentActionsWidget





  - Add "Move" button/option to document actions
  - Create move dialog showing all entity folders organized by branch
  - Implement destination folder selection
  - Call DocumentController.moveDocument on confirmation
  - Update UI to remove document from current view after move
  - Update document counts in tree navigation
  - _Requirements: 13.1, 13.2, 13.3_

- [x] 26.1 Write property test for move dialog


  - **Property 39: Move dialog shows all entity folders**
  - **Validates: Requirements 13.1**

- [x] 26.2 Write property test for move UI updates


  - **Property 41: Move removes document from current view**
  - **Validates: Requirements 13.3**

- [x] 27. Add file type icons to document display




  - Create icon mapping for PDF, JPG, PNG, Excel, Word file types
  - Implement file type detection from extension
  - Display appropriate icon for each document in list
  - Add generic file icon for unrecognized types
  - Add tooltips showing full file type name on hover
  - _Requirements: 14.1, 14.4, 14.5_

- [x] 27.1 Write property test for file type icons

  - **Property 44: File type icons are displayed**
  - **Validates: Requirements 14.1**

- [x] 28. Implement upload from Document Manager screen





  - Add upload button to content area when entity folder is selected
  - Disable upload button when no folder is selected
  - Associate uploaded documents with currently selected entity
  - Update document list immediately after upload
  - Update document count in tree navigation
  - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5_

- [x] 28.1 Write property test for upload button state


  - **Property 46: Upload button appears when folder selected**
  - **Validates: Requirements 15.1**

- [x] 28.2 Write property test for upload entity association


  - **Property 47: Upload associates with selected entity**
  - **Property 48: Upload appears immediately in current view**
  - **Validates: Requirements 15.3, 15.4**

- [x] 29. Update document display to include all required fields





  - Ensure document list shows filename, file type, uploaded date, and file size
  - Format dates and file sizes appropriately
  - Add visual separation between document entries
  - _Requirements: 12.2_

- [x] 29.1 Write property test for document field display


  - **Property 36: Document display includes all required fields**
  - **Validates: Requirements 12.2**

- [x] 30. Add empty state handling for entity folders





  - Display empty state message when selected folder has no documents
  - Include upload option in empty state
  - Style empty state appropriately
  - _Requirements: 12.3_

- [x] 31. Checkpoint - Ensure all tree navigation and move tests pass








  - Ensure all tests pass, ask the user if questions arise.

- [x] 32. Integration testing for Document Manager screen





  - Test complete workflow: navigate to screen → expand branch → select folder → view documents
  - Test upload from tree view workflow
  - Test move document workflow
  - Test real-time updates in tree view
  - _Requirements: 10.1, 11.2, 12.1, 13.2, 15.3_

- [x] 32.1 Write integration test for tree navigation workflow


  - Test branch expansion, folder selection, and document filtering
  - _Requirements: 11.2, 11.4, 12.1_

- [x] 32.2 Write integration test for move workflow


  - Test complete move operation from selection to UI update
  - _Requirements: 13.1, 13.2, 13.3_

- [ ] 33. Final checkpoint - Verify complete Document Manager functionality
  - Test all tree navigation features
  - Test all move operations
  - Test upload from tree view
  - Verify real-time updates across all views
  - Ensure all tests pass, ask the user if questions arise.
