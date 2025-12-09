# Requirements Document

## Introduction

This document specifies the requirements for a Document Manager module that enables users to upload, manage, and organize documents within the apartment management system. The module provides a standalone file-manager interface with tree-based navigation, allowing users to browse documents organized by entity branches (Apartments, Rooms, Guests). The module provides complete CRUD functionality with real-time synchronization, including the ability to move documents between branches.

## Glossary

- **Document Manager**: The system component responsible for handling document upload, storage, retrieval, and management operations
- **Document Manager Screen**: A standalone screen accessible from the home screen that displays the tree-based file manager interface
- **Tree Navigation**: A hierarchical folder structure showing branches for different entity types
- **Branch**: A top-level folder category representing an entity type (Apartments, Rooms, Guests)
- **Entity Folder**: A subfolder within a branch representing a specific entity instance (e.g., a specific apartment)
- **Supabase Storage**: The cloud storage service used to store document files
- **Document Metadata**: Information about a document including filename, file type, file size, upload timestamp, related entity, and uploader identity
- **Real-time Sync**: Automatic propagation of data changes to all connected clients without manual refresh
- **CRUD Operations**: Create, Read, Update, and Delete operations on documents
- **File Preview**: Visual representation or icon indicating the document type
- **Move Operation**: Transferring a document from one entity association to another
- **User**: An authenticated person interacting with the Document Manager

## Requirements

### Requirement 1

**User Story:** As a user, I want to upload documents to the system, so that I can store and manage important files related to my apartments, rooms, or guests.

#### Acceptance Criteria

1. WHEN a user selects a document file (PDF, JPG, PNG, Excel, Word) and initiates upload THEN the Document Manager SHALL save the file to Supabase Storage
2. WHEN a document is uploaded THEN the Document Manager SHALL store metadata including filename, file type, file size, upload timestamp, and uploader user ID in the database
3. WHEN a user attempts to upload a file with an unsupported format THEN the Document Manager SHALL reject the upload and display an error message
4. WHEN a document upload completes successfully THEN the Document Manager SHALL display a success confirmation to the user
5. WHEN a document is being uploaded THEN the Document Manager SHALL display upload progress to the user

### Requirement 2

**User Story:** As a user, I want to view all uploaded documents in a list, so that I can browse and access my stored files.

#### Acceptance Criteria

1. WHEN a user navigates to the documents view THEN the Document Manager SHALL display all documents accessible to that user
2. WHEN displaying a document entry THEN the Document Manager SHALL show the file preview icon, document name, owner name, upload timestamp, and file type
3. WHEN the document list is empty THEN the Document Manager SHALL display a message indicating no documents are available
4. WHEN documents are displayed THEN the Document Manager SHALL order them by upload timestamp with newest first
5. WHEN a document entry is displayed THEN the Document Manager SHALL provide visual indicators for the file type

### Requirement 3

**User Story:** As a user, I want to rename documents, so that I can organize my files with meaningful names.

#### Acceptance Criteria

1. WHEN a user selects a document and initiates rename THEN the Document Manager SHALL display an input field with the current filename
2. WHEN a user enters a new filename and confirms THEN the Document Manager SHALL update the document metadata in the database
3. WHEN a user attempts to rename a document with an empty name THEN the Document Manager SHALL reject the operation and maintain the current filename
4. WHEN a document is renamed successfully THEN the Document Manager SHALL display the updated name immediately
5. WHEN a rename operation fails THEN the Document Manager SHALL display an error message and preserve the original filename

### Requirement 4

**User Story:** As a user, I want to delete documents, so that I can remove files that are no longer needed.

#### Acceptance Criteria

1. WHEN a user selects a document and initiates delete THEN the Document Manager SHALL prompt for confirmation before deletion
2. WHEN a user confirms deletion THEN the Document Manager SHALL remove the file from Supabase Storage
3. WHEN a user confirms deletion THEN the Document Manager SHALL remove the document metadata from the database
4. WHEN a document is deleted successfully THEN the Document Manager SHALL remove it from the displayed list immediately
5. WHEN a delete operation fails THEN the Document Manager SHALL display an error message and maintain the document in the system

### Requirement 5

**User Story:** As a user, I want changes to documents to appear instantly, so that I always see the current state of my document library.

#### Acceptance Criteria

1. WHEN any user uploads a document THEN the Document Manager SHALL broadcast the change to all connected clients via Supabase Realtime
2. WHEN any user deletes a document THEN the Document Manager SHALL update all connected clients immediately
3. WHEN any user renames a document THEN the Document Manager SHALL reflect the change on all connected clients without manual refresh
4. WHEN a real-time update is received THEN the Document Manager SHALL update the UI within 2 seconds
5. WHEN the real-time connection is lost THEN the Document Manager SHALL attempt to reconnect automatically

### Requirement 6

**User Story:** As a user, I want to download documents, so that I can access the files on my local device.

#### Acceptance Criteria

1. WHEN a user selects a document and initiates download THEN the Document Manager SHALL retrieve the file from Supabase Storage
2. WHEN a download is initiated THEN the Document Manager SHALL provide the file to the user's device with the original filename
3. WHEN a download fails THEN the Document Manager SHALL display an error message to the user
4. WHEN a user clicks on a document preview THEN the Document Manager SHALL provide an option to download or view the document

### Requirement 7

**User Story:** As a system administrator, I want documents to be associated with specific entities (apartments, rooms, or guests), so that files are organized contextually.

#### Acceptance Criteria

1. WHEN a user uploads a document THEN the Document Manager SHALL allow association with an apartment, room, or guest entity
2. WHEN displaying documents THEN the Document Manager SHALL filter documents based on the current context (viewing a specific apartment, room, or guest)
3. WHEN a parent entity is deleted THEN the Document Manager SHALL handle associated documents according to cascade rules
4. WHEN a user views an entity detail page THEN the Document Manager SHALL display only documents associated with that entity

### Requirement 8

**User Story:** As a developer, I want the document storage to handle file size limits, so that the system remains performant and within storage quotas.

#### Acceptance Criteria

1. WHEN a user attempts to upload a file THEN the Document Manager SHALL validate the file size against a maximum limit of 10MB
2. WHEN a file exceeds the size limit THEN the Document Manager SHALL reject the upload and display an informative error message
3. WHEN calculating storage usage THEN the Document Manager SHALL track total storage consumed per user
4. WHEN a user approaches storage limits THEN the Document Manager SHALL display a warning message

### Requirement 9

**User Story:** As a user, I want clear feedback when my document upload completes, so that I know the upload was successful and can immediately see my uploaded document.

#### Acceptance Criteria

1. WHEN a document upload completes successfully THEN the Document Manager SHALL display a success message containing the uploaded document name
2. WHEN a document upload completes THEN the Document Manager SHALL stop displaying the upload progress spinner
3. WHEN a document upload completes successfully THEN the Document Manager SHALL immediately display the uploaded document in the document list without requiring a manual refresh
4. WHEN a document appears in the list after upload THEN the Document Manager SHALL display the document with view, download, and delete options readily available
5. WHEN the success message is displayed THEN the Document Manager SHALL automatically dismiss it after 3 seconds

### Requirement 10

**User Story:** As a user, I want to access a dedicated Document Manager screen from the home screen, so that I can manage all my documents in one centralized location.

#### Acceptance Criteria

1. WHEN a user clicks the Document Manager card on the home screen THEN the system SHALL navigate to the Document Manager screen
2. WHEN the Document Manager screen loads THEN the system SHALL display a tree navigation structure showing all available branches
3. WHEN the Document Manager screen is displayed THEN the system SHALL show branches for Apartments, Rooms, and Guests
4. WHEN no documents exist in the system THEN the Document Manager SHALL display an empty state message
5. WHEN the user navigates back from the Document Manager screen THEN the system SHALL return to the home screen

### Requirement 11

**User Story:** As a user, I want to see a tree structure with branches for different entity types, so that I can navigate to the documents I need.

#### Acceptance Criteria

1. WHEN the Document Manager screen displays THEN the system SHALL show expandable branches for Apartments, Rooms, and Guests
2. WHEN a user clicks on a collapsed branch THEN the system SHALL expand the branch and display all entity folders within that branch
3. WHEN a user clicks on an expanded branch THEN the system SHALL collapse the branch and hide the entity folders
4. WHEN a branch is expanded THEN the system SHALL display all entities of that type as subfolders
5. WHEN an entity folder is displayed THEN the system SHALL show the entity name and the count of documents associated with that entity

### Requirement 12

**User Story:** As a user, I want to click on entity folders to view their documents, so that I can see all files associated with a specific apartment, room, or guest.

#### Acceptance Criteria

1. WHEN a user clicks on an entity folder THEN the system SHALL display all documents associated with that entity in the main content area
2. WHEN documents are displayed for an entity THEN the system SHALL show the filename, file type, uploaded date, and file size for each document
3. WHEN an entity folder has no documents THEN the system SHALL display an empty state message with an option to upload
4. WHEN documents are displayed THEN the system SHALL highlight the currently selected entity folder in the tree navigation
5. WHEN a user clicks on a different entity folder THEN the system SHALL update the document list to show documents for the newly selected entity

### Requirement 13

**User Story:** As a user, I want to move documents between branches, so that I can reorganize files when they belong to a different entity.

#### Acceptance Criteria

1. WHEN a user selects a document and initiates a move operation THEN the system SHALL display a dialog showing all available entity folders organized by branch
2. WHEN a user selects a destination entity folder and confirms THEN the system SHALL update the document association to the new entity
3. WHEN a document is moved successfully THEN the system SHALL remove the document from the current folder view and update the document count
4. WHEN a document is moved THEN the system SHALL update all connected clients in real-time to reflect the change
5. WHEN a move operation fails THEN the system SHALL display an error message and maintain the document in its original location

### Requirement 14

**User Story:** As a user, I want to see visual indicators for different file types in the tree view, so that I can quickly identify document types at a glance.

#### Acceptance Criteria

1. WHEN documents are displayed in any view THEN the system SHALL show an appropriate icon for each file type (PDF, JPG, PNG, Excel, Word)
2. WHEN a folder contains multiple document types THEN the system SHALL display a generic folder icon with the document count
3. WHEN a document is an image file THEN the system SHALL display a thumbnail preview when available
4. WHEN a document type is not recognized THEN the system SHALL display a generic file icon
5. WHEN hovering over a file icon THEN the system SHALL display a tooltip with the full file type name

### Requirement 15

**User Story:** As a user, I want to upload documents directly from the Document Manager screen, so that I can add files to any entity without navigating to that entity's detail screen.

#### Acceptance Criteria

1. WHEN a user has selected an entity folder THEN the system SHALL display an upload button in the main content area
2. WHEN a user clicks the upload button THEN the system SHALL open a file selection dialog
3. WHEN a user selects a file and confirms upload THEN the system SHALL associate the document with the currently selected entity
4. WHEN an upload completes successfully THEN the system SHALL add the document to the current folder view immediately
5. WHEN no entity folder is selected THEN the system SHALL disable the upload button or prompt the user to select a destination folder first
