# Design Document

## Overview

This design addresses the performance bottleneck in the My Guests screen by eliminating the N+1 query problem and implementing efficient data caching. The solution focuses on using eager loading with SQL joins to fetch all guest data and their relations in a single query, and leveraging the existing DataRepository cache to provide instant data access.

## Architecture

The solution maintains the existing architecture but optimizes the data fetching strategy:

1. **DataRepository** - Already fetches and caches guest data with relations using a single query with joins
2. **MyGuestsController** - Modified to immediately provide cached data from DataRepository
3. **MyGuestsScreen** - Updated to handle instant data display from cache

The key insight is that the DataRepository already implements the correct pattern (single query with joins), but the MyGuestsController was bypassing it by using a separate SupabaseGuestsRepository that makes individual queries per guest.

## Components and Interfaces

### Modified Components

#### MyGuestsController
- Remove dependency on separate SupabaseGuestsRepository
- Use DataRepository directly for all guest operations
- Immediately provide cached data to UI
- Subscribe to DataRepository's guest stream for updates

#### MyGuestsScreen
- Remove loading state management (handled by controller)
- Display data immediately from controller
- Rely on AnimatedBuilder to update UI when data changes

### Removed Components

#### SupabaseGuestsRepository
- This component will be removed as it duplicates DataRepository functionality
- All guest operations will go through DataRepository

## Data Models

No changes to existing data models. The Guest model already supports the required structure with documents and payments.

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Single Query Efficiency
*For any* guest data fetch operation, the system should execute at most one database query to retrieve all guests with their complete related data (documents and payments).
**Validates: Requirements 2.1, 2.2**

### Property 2: Immediate Cache Access
*For any* MyGuestsController initialization after the DataRepository has been initialized, the controller should immediately provide cached guest data without waiting for a database query.
**Validates: Requirements 3.1, 3.2**

### Property 3: Data Consistency
*For any* guest update operation, the cached data should reflect the update and all listeners should be notified with the updated data.
**Validates: Requirements 2.4**

## Error Handling

### Database Connection Errors
- DataRepository already handles connection timeouts and errors
- MyGuestsController will receive empty list if DataRepository fails to initialize
- UI will show empty state with appropriate message

### Real-time Subscription Errors
- DataRepository handles subscription errors with error logging
- Cached data remains available even if real-time updates fail
- Manual refresh option available to users

## Testing Strategy

### Unit Tests
- Test MyGuestsController initialization with pre-populated DataRepository cache
- Test that controller immediately provides cached data
- Test controller operations (add, update, delete) delegate to DataRepository
- Test UI updates when DataRepository emits new data

### Property-Based Tests
We will use the `test` package with custom property-based testing utilities for Dart/Flutter. Each property-based test will run a minimum of 100 iterations.

#### Property Test 1: Single Query Efficiency
- Generate random sets of guests with varying numbers of documents and payments
- Verify that fetching guests results in exactly one database query
- Tag: **Feature: guests-screen-performance, Property 1: Single Query Efficiency**

#### Property Test 2: Immediate Cache Access  
- Generate random guest data and populate DataRepository cache
- Create MyGuestsController instances and verify they immediately return cached data
- Verify no database queries are made during controller initialization
- Tag: **Feature: guests-screen-performance, Property 2: Immediate Cache Access**

#### Property Test 3: Data Consistency
- Generate random guest updates
- Apply updates through controller
- Verify cached data reflects updates
- Verify all listeners receive updated data
- Tag: **Feature: guests-screen-performance, Property 3: Data Consistency**

## Implementation Notes

### Key Changes

1. **Remove SupabaseGuestsRepository**: The separate repository in my_guests_screen.dart duplicates DataRepository functionality and causes the N+1 problem

2. **Simplify MyGuestsController**: 
   - Use DataRepository directly
   - Remove separate initialization logic
   - Leverage existing cache

3. **Update MyGuestsScreen**:
   - Remove GuestsRepository abstraction
   - Use simplified controller

### Performance Improvements

- **Before**: N+1 queries (1 for guests list + N queries for each guest's documents and payments)
- **After**: 1 query total (guests with joined documents and payments)
- **Expected improvement**: 10-100x faster depending on number of guests

### Backward Compatibility

- All existing functionality remains the same
- API for creating, updating, and deleting guests unchanged
- Real-time updates continue to work
- UI behavior unchanged except for faster loading
