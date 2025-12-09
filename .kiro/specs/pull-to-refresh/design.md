# Pull-to-Refresh Feature Design

## Overview

This design document specifies the implementation of pull-to-refresh functionality across the application's main list screens (My Apartments, My Rooms, My Guests, and Document Manager). The feature will use Flutter's built-in `RefreshIndicator` widget to provide a native pull-to-refresh experience that allows users to manually trigger data refreshes.

The implementation will be consistent across all screens, providing a unified user experience while respecting the unique data loading patterns of each controller.

## Architecture

### Component Structure

```
┌─────────────────────────────────────┐
│      List Screen Widget             │
│  (Apartments/Rooms/Guests/Docs)     │
└──────────────┬──────────────────────┘
               │
               ├─> RefreshIndicator
               │   └─> onRefresh callback
               │
               ├─> Controller
               │   ├─> refresh() method
               │   └─> DataRepository
               │
               └─> ListView/GridView
                   └─> AnimatedBuilder
```

### Data Flow

1. User performs pull-down gesture on list
2. `RefreshIndicator` detects gesture and calls `onRefresh` callback
3. Callback invokes controller's `refresh()` method
4. Controller fetches fresh data from repository
5. Repository queries Supabase backend
6. Data streams update automatically via existing subscriptions
7. UI rebuilds with new data via `AnimatedBuilder`
8. `RefreshIndicator` completes and hides loading indicator

## Components and Interfaces

### Controller Interface

Each controller (ApartmentController, RoomController, GuestController, DocumentController) will implement a `refresh()` method:

```dart
/// Manually refresh data from the repository
/// Returns a Future that completes when the refresh is done
Future<void> refresh() async {
  // Implementation varies by controller
}
```

### Screen Integration

Each list screen will wrap its scrollable content in a `RefreshIndicator`:

```dart
RefreshIndicator(
  onRefresh: () => controller.refresh(),
  child: ListView.builder(
    // existing list implementation
  ),
)
```

### Repository Methods

The DataRepository and DocumentRepository already provide the necessary methods for fetching data. No changes are required to the repository layer.

## Data Models

No new data models are required. The feature uses existing models:
- `Apartment`
- `Room`
- `Guest`
- `Document`

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Pull-to-refresh triggers data reload

*For any* list screen with pull-to-refresh enabled, when a user performs the pull-down gesture, the system should call the controller's refresh method and display a loading indicator.

**Validates: Requirements 1.1**

### Property 2: Successful refresh updates UI

*For any* list screen, when a data refresh completes successfully, the loading indicator should be hidden and the displayed list should contain the latest data from the repository.

**Validates: Requirements 1.2**

### Property 3: Failed refresh shows error

*For any* list screen, when a data refresh fails, the loading indicator should be hidden and an error message should be displayed to the user.

**Validates: Requirements 1.3**

### Property 4: Concurrent refresh requests are serialized

*For any* list screen, when a user initiates a pull-to-refresh while a refresh is already in progress, the new request should be ignored until the current refresh completes.

**Validates: Requirements 1.4**

### Property 5: Loading indicator visibility

*For any* list screen during a pull-to-refresh operation, a circular progress indicator should be visible while the refresh is in progress.

**Validates: Requirements 6.1, 6.2**

## Error Handling

### Network Errors

- If the refresh fails due to network issues, the existing error handling in controllers will catch the exception
- The `RefreshIndicator` will complete and hide the loading indicator
- An error snackbar will be displayed to the user
- The existing data will remain visible in the list

### Repository Errors

- If the repository throws an exception during data fetching, it will be caught by the controller
- The error will be stored in the controller's `error` property
- The UI can display the error message to the user
- The refresh operation will complete gracefully

### Concurrent Refresh Prevention

- The `RefreshIndicator` widget automatically prevents concurrent refreshes
- If a refresh is in progress, additional pull gestures will not trigger new refreshes
- This is handled by Flutter's built-in behavior

## Testing Strategy

### Unit Tests

Unit tests will verify:
- Controller `refresh()` methods call the correct repository methods
- Error handling works correctly when repository methods fail
- Loading states are managed correctly during refresh operations

### Property-Based Tests

Property-based tests will verify:
- **Property 1**: Pull-to-refresh gesture triggers controller refresh method
- **Property 2**: Successful refresh updates the displayed list with new data
- **Property 3**: Failed refresh displays error message and maintains existing data
- **Property 4**: Concurrent refresh requests are properly serialized
- **Property 5**: Loading indicator is visible during refresh operations

Each property-based test should run a minimum of 100 iterations to ensure reliability across different scenarios.

### Integration Tests

Integration tests will verify:
- End-to-end refresh flow on each screen (Apartments, Rooms, Guests, Documents)
- Filtered views maintain their filters after refresh
- Empty states handle refresh appropriately

### Test Tagging

Each property-based test must be tagged with a comment explicitly referencing the correctness property:

```dart
// Feature: pull-to-refresh, Property 1: Pull-to-refresh triggers data reload
test('property: pull-to-refresh triggers data reload', () {
  // test implementation
});
```

## Implementation Details

### ApartmentController

```dart
Future<void> refresh() async {
  try {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    // The stream subscription will automatically update when new data arrives
    // We just need to trigger a re-fetch from the repository
    await _repository.refreshApartments();
    
    _isLoading = false;
    notifyListeners();
  } catch (e) {
    _error = e.toString();
    _isLoading = false;
    notifyListeners();
    rethrow;
  }
}
```

### RoomController

Similar implementation to ApartmentController, calling `_repository.refreshRooms()`.

### GuestController

Similar implementation to ApartmentController, calling `_repository.refreshGuests()`.

### DocumentController

```dart
Future<void> refresh() async {
  try {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    // Refresh documents and entity folders
    await Future.wait([
      _repository.refreshDocuments(),
      loadEntityFolders(),
    ]);
    
    _isLoading = false;
    notifyListeners();
  } catch (e) {
    _error = e.toString();
    _isLoading = false;
    notifyListeners();
    rethrow;
  }
}
```

### Repository Refresh Methods

The DataRepository will need new methods to trigger manual refreshes:

```dart
Future<void> refreshApartments() async {
  // Re-query the database to get fresh data
  // The stream will automatically emit the new data
}

Future<void> refreshRooms() async {
  // Re-query the database to get fresh data
}

Future<void> refreshGuests() async {
  // Re-query the database to get fresh data
}
```

The DocumentRepository will need:

```dart
Future<void> refreshDocuments() async {
  // Re-query the database to get fresh documents
}
```

### Screen Implementation Pattern

Each screen will follow this pattern:

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(/* ... */),
    body: AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final items = controller.items;
        
        if (items.isEmpty) {
          return _EmptyStatePlaceholder();
        }
        
        return RefreshIndicator(
          onRefresh: () => controller.refresh(),
          child: ListView.separated(
            // existing list implementation
          ),
        );
      },
    ),
  );
}
```

## Performance Considerations

- Refresh operations should complete within 2-3 seconds under normal network conditions
- The UI should remain responsive during refresh operations
- Existing data should remain visible until new data arrives
- The loading indicator should provide clear visual feedback

## Accessibility

- The `RefreshIndicator` widget is accessible by default in Flutter
- Screen readers will announce when a refresh is in progress
- The loading indicator is visible to all users

## Future Enhancements

- Add haptic feedback when refresh is triggered
- Add pull-to-refresh to detail screens (apartment details, room details, guest details)
- Add automatic refresh on app resume from background
- Add refresh timestamp to show when data was last updated
