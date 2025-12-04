# Requirements Document

## Introduction

This specification addresses a critical bug in the apartment management application where existing data from Supabase fails to display on initial app launch. The Apartments and Rooms screens remain blank until new data is created, despite the data already existing in the database. This bug prevents users from viewing their existing apartments and rooms when they first open the application.

## Glossary

- **DataRepository**: The singleton class responsible for managing data persistence and real-time synchronization with Supabase
- **Controller**: A ChangeNotifier class (ApartmentController, RoomController, GuestController) that manages UI state and provides data to screens
- **Stream**: A Dart asynchronous data sequence that emits values over time
- **Initial Data Load**: The process of fetching existing data from Supabase when the application first starts
- **Real-time Subscription**: A Supabase feature that pushes database changes to the client in real-time
- **Supabase**: The backend-as-a-service platform providing database and real-time functionality

## Requirements

### Requirement 1

**User Story:** As a user, I want to see all my existing apartments immediately when I open the Apartments screen, so that I can view and manage my properties without having to create new ones first.

#### Acceptance Criteria

1. WHEN the user navigates to the Apartments screen THEN the system SHALL display all apartments that exist in the Supabase database
2. WHEN the DataRepository completes its initial data load THEN the system SHALL emit the loaded apartments through the apartments stream
3. WHEN a controller subscribes to the apartments stream THEN the system SHALL immediately provide the current cached apartment data if available
4. WHEN the application starts and Supabase is available THEN the system SHALL load all existing apartments before any screen displays data
5. WHEN new apartments are created THEN the system SHALL add them to the existing list and update the display

### Requirement 2

**User Story:** As a user, I want to see all my existing rooms immediately when I open the Rooms screen, so that I can view and manage my room inventory without having to create new ones first.

#### Acceptance Criteria

1. WHEN the user navigates to the Rooms screen THEN the system SHALL display all rooms that exist in the Supabase database
2. WHEN the DataRepository completes its initial data load THEN the system SHALL emit the loaded rooms through the rooms stream
3. WHEN a controller subscribes to the rooms stream THEN the system SHALL immediately provide the current cached room data if available
4. WHEN the application starts and Supabase is available THEN the system SHALL load all existing rooms before any screen displays data
5. WHEN new rooms are created THEN the system SHALL add them to the existing list and update the display

### Requirement 3

**User Story:** As a user, I want to see all my existing guests immediately when I open the Guests screen, so that I can view and manage my guest information without having to create new entries first.

#### Acceptance Criteria

1. WHEN the user navigates to the Guests screen THEN the system SHALL display all guests that exist in the Supabase database
2. WHEN the DataRepository completes its initial data load THEN the system SHALL emit the loaded guests through the guests stream
3. WHEN a controller subscribes to the guests stream THEN the system SHALL immediately provide the current cached guest data if available
4. WHEN the application starts and Supabase is available THEN the system SHALL load all existing guests with their related documents and payments before any screen displays data
5. WHEN new guests are created THEN the system SHALL add them to the existing list and update the display

### Requirement 4

**User Story:** As a developer, I want the stream subscription pattern to properly handle initial data, so that controllers receive both the initial cached data and subsequent real-time updates.

#### Acceptance Criteria

1. WHEN a controller subscribes to a data stream THEN the system SHALL immediately emit the current cached data to the new subscriber
2. WHEN the DataRepository loads initial data THEN the system SHALL cache the data and emit it through the appropriate streams
3. WHEN real-time updates occur THEN the system SHALL update the cached data and emit the changes through the streams
4. WHEN multiple controllers subscribe to the same stream THEN the system SHALL provide each controller with the current cached data
5. WHEN the DataRepository is not yet initialized THEN the system SHALL emit empty lists through the streams

### Requirement 5

**User Story:** As a user, I want the application to handle network errors gracefully during initial data load, so that I understand when data cannot be loaded and why.

#### Acceptance Criteria

1. WHEN the initial data load fails due to network issues THEN the system SHALL emit empty lists through the streams and log the error
2. WHEN Supabase is not initialized THEN the system SHALL emit empty lists and continue functioning with local-only data
3. WHEN a timeout occurs during data loading THEN the system SHALL emit empty lists and provide a meaningful error message
4. WHEN the initial data load succeeds THEN the system SHALL clear any previous error states
5. WHEN controllers encounter stream errors THEN the system SHALL update the error state and notify listeners
