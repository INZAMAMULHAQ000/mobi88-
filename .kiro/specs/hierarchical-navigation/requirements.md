# Requirements Document

## Introduction

This feature implements hierarchical navigation and filtering for the apartment management system, establishing a clear parent-child relationship flow: Apartments → Rooms → Guests. The system will enforce proper data relationships and prevent orphaned records by requiring parent context for child entity creation.

## Glossary

- **Apartment**: A property unit that can contain multiple rooms (A-1 through A-10)
- **Room**: A rentable space within an apartment, identified by apartment_id foreign key
- **Guest**: A tenant assigned to a specific room, identified by room_id and apartment_id foreign keys
- **Navigation Flow**: The sequential path from apartments to rooms to guests
- **Filtered View**: A display showing only child entities belonging to the selected parent entity
- **Parent Context**: The currently selected parent entity (apartment or room) that determines which child entities are displayed
- **Orphaned Record**: A child entity created without a valid parent reference

## Requirements

### Requirement 1

**User Story:** As a property manager, I want to view rooms only for a selected apartment, so that I can manage each property's rooms independently.

#### Acceptance Criteria

1. WHEN a user selects an apartment from the apartments list THEN the system SHALL display only the rooms belonging to that apartment
2. WHEN displaying rooms for an apartment THEN the system SHALL filter rooms by matching apartment_id
3. WHEN no apartment is selected THEN the system SHALL prevent standalone room viewing
4. WHEN switching between apartments THEN the system SHALL update the room list to show only the newly selected apartment's rooms
5. WHEN an apartment has zero rooms THEN the system SHALL display an empty state message

### Requirement 2

**User Story:** As a property manager, I want to create rooms only within a selected apartment context, so that every room is properly associated with its parent apartment.

#### Acceptance Criteria

1. WHEN a user attempts to create a room THEN the system SHALL require a valid apartment context
2. WHEN creating a room within an apartment THEN the system SHALL automatically assign the apartment_id to the new room
3. WHEN no apartment is selected THEN the system SHALL disable or hide the room creation button
4. WHEN a room is created THEN the system SHALL persist the apartment_id foreign key relationship
5. WHEN updating a room THEN the system SHALL maintain the existing apartment_id relationship

### Requirement 3

**User Story:** As a property manager, I want to view guests only for a selected room, so that I can see which tenants are assigned to each room.

#### Acceptance Criteria

1. WHEN a user selects a room from the rooms list THEN the system SHALL display only the guests assigned to that room
2. WHEN displaying guests for a room THEN the system SHALL filter guests by matching room_id
3. WHEN no room is selected THEN the system SHALL prevent standalone guest viewing in the room context
4. WHEN switching between rooms THEN the system SHALL update the guest list to show only the newly selected room's guests
5. WHEN a room has zero guests THEN the system SHALL display an empty state message

### Requirement 4

**User Story:** As a property manager, I want to create guests only within a selected room context, so that every guest is properly assigned to a room and apartment.

#### Acceptance Criteria

1. WHEN a user attempts to create a guest from a room view THEN the system SHALL require a valid room context
2. WHEN creating a guest within a room THEN the system SHALL automatically assign both room_id and apartment_id to the new guest
3. WHEN no room is selected THEN the system SHALL disable or hide the guest creation button in the room view
4. WHEN a guest is created from a room THEN the system SHALL persist both room_id and apartment_id foreign key relationships
5. WHEN updating a guest THEN the system SHALL allow modification of room_id and apartment_id assignments

### Requirement 5

**User Story:** As a property manager, I want to navigate from a guest in a room view to the full guest profile in the main guests module, so that I can access complete guest management features.

#### Acceptance Criteria

1. WHEN a user clicks on a guest within a room view THEN the system SHALL navigate to the main guests module
2. WHEN navigating to the main guests module THEN the system SHALL open the selected guest's full profile
3. WHEN viewing a guest profile from the main module THEN the system SHALL display all guest information including documents and payments
4. WHEN the guest profile is closed THEN the system SHALL return to the previous view context
5. WHEN a guest is edited from the main module THEN the system SHALL update the guest across all views

### Requirement 6

**User Story:** As a property manager, I want the navigation to follow a clear apartment → room → guest hierarchy, so that I can intuitively drill down from properties to individual tenants.

#### Acceptance Criteria

1. WHEN the application starts THEN the system SHALL display the apartments list as the top-level view
2. WHEN navigating through the hierarchy THEN the system SHALL maintain breadcrumb or back navigation to parent levels
3. WHEN at the room level THEN the system SHALL display the parent apartment context
4. WHEN at the guest level within a room THEN the system SHALL display both the parent room and apartment context
5. WHEN using back navigation THEN the system SHALL return to the immediate parent level in the hierarchy

### Requirement 7

**User Story:** As a property manager, I want CRUD operations to respect the hierarchical relationships, so that data integrity is maintained across apartments, rooms, and guests.

#### Acceptance Criteria

1. WHEN creating a room THEN the system SHALL validate that the apartment_id references an existing apartment
2. WHEN creating a guest THEN the system SHALL validate that both room_id and apartment_id reference existing entities
3. WHEN deleting an apartment THEN the system SHALL handle or prevent deletion if dependent rooms exist
4. WHEN deleting a room THEN the system SHALL handle or prevent deletion if dependent guests exist
5. WHEN updating parent-child relationships THEN the system SHALL maintain referential integrity

### Requirement 8

**User Story:** As a property manager, I want the main guests module to continue functioning independently, so that I can manage all guests across all properties from a single view.

#### Acceptance Criteria

1. WHEN accessing the main guests module directly THEN the system SHALL display all guests regardless of apartment or room
2. WHEN creating a guest from the main module THEN the system SHALL allow manual selection of apartment and room
3. WHEN editing a guest from the main module THEN the system SHALL allow changing apartment and room assignments
4. WHEN viewing the main guests module THEN the system SHALL provide full CRUD operations for all guests
5. WHEN filtering guests in the main module THEN the system SHALL support filtering by apartment or room
