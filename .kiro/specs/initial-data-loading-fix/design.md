# Design Document: Initial Data Loading Fix

## Overview

This design addresses a critical bug where the DataRepository's stream-based architecture fails to deliver initial data to controllers that subscribe after the data has been loaded. The root cause is that Dart's `StreamController.broadcast()` only delivers events to listeners that are subscribed at the time the event is emitted. When controllers subscribe in `initState()`, they miss the initial data that was loaded in `main()`.

The solution involves modifying the stream pattern to use a "behavior subject" approach where new subscribers immediately receive the most recent value, ensuring controllers always get the current cached data regardless of when they subscribe.

## Architecture

### Current Architecture (Problematic)

```
main() 
  → SupabaseConfig.initialize()
  → DataRepository().initialize()
    → _loadInitialData()
      → Fetch from Supabase
      → Cache data in _apartments, _rooms, _guests
      → Emit via _apartmentsController.add()  ← Event emitted here
  → runApp()
    → ManagementDashboard created
      → initState()
        → Controllers created
          → Subscribe to streams  ← Too late! Event already emitted
```

### New Architecture (Fixed)

```
main()
  → SupabaseConfig.initialize()
  → DataRepository().initialize()
    → _loadInitialData()
      → Fetch from Supabase
      → Cache data in _apartments, _rooms, _guests
      → Store as "last value"
  → runApp()
    → ManagementDashboard created
      → initState()
        → Controllers created
          → Subscribe to streams
            → Immediately receive cached data ← Gets current state!
            → Continue receiving updates
```

## Components and Interfaces

### Modified DataRepository

The DataRepository will be enhanced to support immediate delivery of cached data to new subscribers:

**Key Changes:**
1. Add a method to get the current stream with immediate cached data emission
2. Ensure initial data is always available when controllers subscribe
3. Maintain backward compatibility with existing real-time update mechanism

**New Methods:**
```dart
// Returns a stream that immediately emits current cached data
Stream<List<Apartment>> get apartmentsStream;
Stream<List<Room>> get roomsStream;
Stream<List<Guest>> get guestsStream;
```

**Implementation Strategy:**
- Option A: Use `Stream.value()` combined with the broadcast stream
- Option B: Manually emit cached data when accessed
- Option C: Use a custom StreamController wrapper that tracks last value

### Controller Pattern

Controllers will remain unchanged in their interface but will reliably receive initial data:

```dart
class ApartmentController extends ChangeNotifier {
  StreamSubscription<List<Apartment>>? _subscription;
  
  void _initialize() {
    _subscription = _repository.apartmentsStream.listen(
      (apartments) {
        _apartments = apartments;  // Now receives initial data!
        _isLoading = false;
        notifyListeners();
      },
    );
  }
}
```

## Data Models

No changes to existing data models (Apartment, Room, Guest) are required. The fix is purely in the data delivery mechanism.

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Immediate cached data delivery

*For any* data stream (apartments, rooms, or guests) and any controller that subscribes to that stream, the controller should immediately receive the current cached data (which may be an empty list if no data has been loaded yet), regardless of when the subscription occurs relative to data loading

**Validates: Requirements 1.3, 2.3, 3.3, 4.1, 4.4**

### Property 2: Data load emission

*For any* data type (apartments, rooms, or guests) and any data loaded from Supabase, the DataRepository should cache the data and emit it through the corresponding stream

**Validates: Requirements 1.2, 2.2, 3.2, 4.2**

### Property 3: Real-time update consistency

*For any* real-time update event from Supabase, the DataRepository should update the cached data and emit the updated data through the corresponding stream, maintaining consistency between cache and stream

**Validates: Requirements 4.3**

### Property 4: List growth on creation

*For any* existing list of items (apartments, rooms, or guests) and any new item created, the updated list should contain all previous items plus the new item

**Validates: Requirements 1.5, 2.5, 3.5**

### Property 5: Error state clearing

*For any* controller that has an error state, when a successful data load completes, the controller's error state should be cleared and the error field should be null

**Validates: Requirements 5.4**

### Property 6: Stream error propagation

*For any* error emitted through a data stream, the subscribed controller should update its error state, set isLoading to false, and notify its listeners

**Validates: Requirements 5.5**

## Error Handling

### Network Errors
- Timeout during initial load: Emit empty lists, log error, allow app to continue
- Connection failure: Emit empty lists, set error state in controllers
- Supabase unavailable: Emit empty lists, display user-friendly message

### Stream Errors
- Controllers listen to `onError` callback in stream subscription
- Errors update controller's `_error` field and `_isLoading` state
- UI displays error state appropriately

### Initialization Errors
- If DataRepository.initialize() fails, app continues with empty data
- Error is logged to console with helpful debugging information
- Subsequent data operations will fail gracefully

## Testing Strategy

### Unit Testing

Unit tests will verify specific scenarios:

1. **Stream emission timing**: Verify that subscribing to a stream after data is loaded still delivers the data
2. **Empty state**: Verify that subscribing before data is loaded delivers an empty list first
3. **Multiple subscribers**: Verify that multiple controllers can subscribe and all receive data
4. **Error handling**: Verify that errors are properly propagated through streams

### Property-Based Testing

We will use the `test` package with custom generators for property-based testing in Dart/Flutter.

**Property Test Configuration:**
- Minimum 100 iterations per property test
- Use `package:test` for the testing framework
- Create custom generators for Apartment, Room, and Guest data
- Each property test must reference its corresponding design property

**Test Organization:**
- Property tests in `test/repositories/data_repository_pbt_test.dart`
- Unit tests in `test/repositories/data_repository_test.dart`
- Controller tests in `test/controllers/*_controller_test.dart`

### Integration Testing

Integration tests will verify the complete flow:

1. Initialize app → Navigate to Apartments screen → Verify data displays
2. Initialize app → Navigate to Rooms screen → Verify data displays
3. Initialize app → Create new apartment → Verify it appears in list
4. Initialize app with network error → Verify graceful degradation

## Implementation Notes

### Stream Pattern Choice

After analysis, we'll use **Option B: Manual emission on subscription**. This approach:
- Provides explicit control over when cached data is delivered
- Maintains compatibility with existing real-time subscription code
- Avoids complexity of custom StreamController wrappers
- Is easy to understand and maintain

### Implementation Approach

1. Modify the stream getters to return a stream that:
   - First emits the current cached value using `Stream.value()`
   - Then continues with the broadcast stream for updates
   - Combines both using `Stream.multi()` or similar

2. Alternative simpler approach:
   - Keep broadcast streams as-is
   - In `_loadInitialData()`, ensure data is emitted after caching
   - Add a synchronous getter for current cached data
   - Controllers check cached data first, then listen to stream

### Backward Compatibility

The fix maintains full backward compatibility:
- Existing stream subscription code in controllers works unchanged
- Real-time updates continue to function as before
- No breaking changes to public API
- Existing tests remain valid

## Performance Considerations

- Minimal performance impact: one additional stream emission per subscription
- Memory impact: negligible (already caching data)
- Network impact: none (no additional Supabase queries)
- UI impact: positive (data displays immediately instead of appearing blank)
