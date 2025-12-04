# Design Document: Hierarchical Navigation

## Overview

This design implements a hierarchical navigation system for the apartment management application, establishing a clear parent-child relationship flow: Apartments → Rooms → Guests. The system will modify existing screens to support context-aware filtering and navigation while maintaining the existing data models and repository structure.

The key architectural change is introducing navigation context that flows through the UI hierarchy, ensuring that child entities are always displayed and created within their parent context. This prevents orphaned records and provides an intuitive drill-down experience.

## Architecture

### Navigation Flow

```
My Apartments Screen (Top Level)
    ↓ [Select Apartment A-1]
Rooms Screen (Filtered by apartment_id)
    ↓ [Select Room R1]
Guests List View (Filtered by room_id)
    ↓ [Select Guest]
Guest Details Sheet (Full Profile)
```

### Context Propagation

Each screen in the hierarchy will receive and maintain context about its parent:
- **Rooms Screen**: Receives `apartmentId` parameter, filters rooms by this ID
- **Guests List View**: Receives `roomId` parameter, filters guests by this ID
- **Guest Details**: Can be opened from either room context or main guests module

### Screen Modifications

1. **My Apartments Screen** (existing): Add navigation to filtered rooms view
2. **My Rooms Screen** (modify): Convert to context-aware screen that accepts `apartmentId`
3. **My Guests Screen** (modify): Support both standalone and filtered modes
4. **New Component**: Filtered guests list view for room context

## Components and Interfaces

### 1. ApartmentCard Enhancement

**Purpose**: Add tap handler to navigate to rooms for selected apartment

**Interface**:
```dart
class _ApartmentCard extends StatelessWidget {
  final Apartment apartment;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap; // NEW: Navigate to rooms
}
```

### 2. RoomsScreen Context-Aware Version

**Purpose**: Display rooms filtered by apartment, with apartment context header

**Interface**:
```dart
class MyRoomsScreen extends StatefulWidget {
  final RoomController controller;
  final String? apartmentId; // NEW: Optional filter context
  final Apartment? apartment; // NEW: Parent context for display
}
```

**Behavior**:
- If `apartmentId` is null: Show all rooms (backward compatible)
- If `apartmentId` is provided: Filter rooms by apartment_id
- Display apartment name in app bar when filtered
- Disable standalone room creation when no apartment context
- Pass apartment_id to room creation form

### 3. RoomCard Enhancement

**Purpose**: Add tap handler to navigate to guests for selected room

**Interface**:
```dart
class _RoomCard extends StatelessWidget {
  final Room room;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onTap; // NEW: Navigate to guests
}
```

### 4. GuestsListView Component

**Purpose**: Reusable component for displaying filtered guest lists

**Interface**:
```dart
class GuestsListView extends StatelessWidget {
  final List<Guest> guests;
  final VoidCallback onAddGuest;
  final Function(Guest) onGuestTap;
  final String? emptyMessage;
}
```

**Usage**:
- In room context: Show guests filtered by room_id
- In main module: Show all guests

### 5. RoomGuestsScreen (New)

**Purpose**: Display guests for a specific room with room context

**Interface**:
```dart
class RoomGuestsScreen extends StatefulWidget {
  final MyGuestsController controller;
  final String roomId;
  final Room room;
  final Apartment apartment;
}
```

**Features**:
- Display room and apartment context in header
- Filter guests by room_id
- Create guest with pre-filled room_id and apartment_id
- Navigate to full guest profile in main module on tap

### 6. GuestFormSheet Enhancement

**Purpose**: Support pre-filled apartment and room context

**Interface**:
```dart
class GuestFormSheet extends StatefulWidget {
  final _GuestDraft initialDraft;
  final String? prefilledApartmentId; // NEW
  final String? prefilledRoomId; // NEW
  final bool lockApartmentRoom; // NEW: Prevent changing when from room context
}
```

## Data Models

No changes to existing data models. The models already support the required relationships:

- `Room.apartmentId`: Foreign key to apartment
- `Guest.apartmentId`: Foreign key to apartment (optional, for compatibility)
- `Guest.roomId`: Foreign key to room (optional)

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Room filtering correctness
*For any* apartment ID and list of rooms, when filtering rooms by apartment ID, all returned rooms should have apartment_id matching the filter value
**Validates: Requirements 1.1, 1.2, 1.4**

### Property 2: Guest filtering correctness
*For any* room ID and list of guests, when filtering guests by room ID, all returned guests should have room_id matching the filter value
**Validates: Requirements 3.1, 3.2, 3.4**

### Property 3: Room creation with context
*For any* apartment ID, when creating a room within that apartment context, the created room should have apartment_id equal to the context apartment ID
**Validates: Requirements 2.2, 2.4**

### Property 4: Room update preserves apartment relationship
*For any* room update operation, the apartment_id should remain unchanged from the original room's apartment_id
**Validates: Requirements 2.5**

### Property 5: Guest creation with context
*For any* room ID and apartment ID, when creating a guest within that room context, the created guest should have both room_id and apartment_id matching the context values
**Validates: Requirements 4.2, 4.4**

### Property 6: Guest updates propagate across views
*For any* guest update operation, all views displaying that guest should reflect the updated information
**Validates: Requirements 5.5**

### Property 7: Navigation context preservation
*For any* navigation path through the hierarchy, when navigating back, the system should return to the immediate parent context with the same filter state
**Validates: Requirements 6.2, 6.5**

### Property 8: Referential integrity on room creation
*For any* room creation, the apartment_id should reference an existing apartment in the system
**Validates: Requirements 7.1**

### Property 9: Referential integrity on guest creation
*For any* guest creation with room_id, both the room_id and apartment_id should reference existing entities in the system
**Validates: Requirements 7.2**

### Property 10: Apartment deletion with dependent rooms
*For any* apartment with associated rooms, deletion should either be prevented or cascade to remove dependent rooms
**Validates: Requirements 7.3**

### Property 11: Room deletion with dependent guests
*For any* room with associated guests, deletion should either be prevented or cascade to remove dependent guests
**Validates: Requirements 7.4**

### Property 12: Main module filtering correctness
*For any* filter criteria (apartment ID or room ID) applied in the main guests module, all returned guests should match the filter criteria
**Validates: Requirements 8.5**

## Error Handling

### Invalid Context Errors

**Scenario**: User attempts to create room without apartment context
**Handling**: Disable creation button, show tooltip explaining apartment must be selected first

**Scenario**: User attempts to create guest without room context (in room view)
**Handling**: Disable creation button, show tooltip explaining room must be selected first

### Navigation Errors

**Scenario**: User navigates to room view with invalid apartment_id
**Handling**: Show error message, redirect to apartments list

**Scenario**: User navigates to guest view with invalid room_id
**Handling**: Show error message, redirect to rooms list

### Data Integrity Errors

**Scenario**: Room creation fails due to invalid apartment_id
**Handling**: Show error snackbar, keep form open for correction

**Scenario**: Guest creation fails due to invalid room_id or apartment_id
**Handling**: Show error snackbar, keep form open for correction

## Testing Strategy

### Unit Testing

Unit tests will verify:
- Filtering logic for rooms by apartment_id
- Filtering logic for guests by room_id
- Context propagation through navigation
- Form pre-filling with context values
- Validation of parent entity existence

### Property-Based Testing

Property-based tests will use the `test` package with custom generators to verify:
- Room filtering returns only rooms matching apartment_id across random data sets
- Guest filtering returns only guests matching room_id across random data sets
- Room creation always assigns correct apartment_id from context
- Guest creation always assigns correct room_id and apartment_id from context
- Navigation maintains parent context across random navigation sequences

**Testing Framework**: Dart's built-in `test` package with custom property-based testing utilities

**Test Configuration**: Each property-based test will run a minimum of 100 iterations to ensure coverage across random inputs.

### Integration Testing

Integration tests will verify:
- Complete navigation flow from apartments → rooms → guests
- Guest profile opening from room context navigates to main module
- Back navigation returns to correct parent context
- CRUD operations maintain referential integrity

### UI Testing

Widget tests will verify:
- Apartment cards show correct navigation affordance
- Room cards show correct navigation affordance
- Context headers display parent information correctly
- Empty states show appropriate messages
- Creation buttons are disabled when context is missing
