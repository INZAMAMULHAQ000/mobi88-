# Design Document

## Overview

This design enhances the existing guest management screen by improving the guest card interaction model to provide comprehensive CRUD operations. The current implementation already has a `GuestDetailsSheet` and `GuestFormSheet`, but this design will refine and extend these components to ensure all CRUD operations are accessible, intuitive, and properly validated.

The system will leverage the existing `MyGuestsController` which already provides methods for creating, updating, and deleting guests, as well as managing documents and payments. The focus will be on enhancing the UI components and ensuring proper validation, error handling, and real-time updates.

## Architecture

### Component Structure

```
MyGuestsScreen (existing)
├── _GuestCard (existing) - Displays guest summary
│   └── onTap → Opens GuestDetailsSheet
│
├── GuestDetailsSheet (enhanced) - Full guest details view
│   ├── Guest Information Display
│   ├── Contract Timeline Visualization
│   ├── Financial Summary
│   ├── Document Management Section
│   ├── Payment History Section
│   ├── Edit Button → Opens GuestFormSheet
│   └── Delete Button → Shows confirmation dialog
│
├── GuestFormSheet (enhanced) - Create/Edit guest form
│   ├── Form Validation
│   ├── Apartment/Room Dropdowns
│   └── Date Pickers
│
└── Payment Management Dialogs
    ├── _PaymentDialog - Add payment
    └── Delete Payment Confirmation
```

### Data Flow

1. **Read Operation**: User taps guest card → `GuestDetailsSheet` opens → Displays guest data from `MyGuestsController`
2. **Update Operation**: User taps edit → `GuestFormSheet` opens with pre-filled data → User submits → Controller updates → Real-time subscription refreshes UI
3. **Delete Operation**: User taps delete → Confirmation dialog → Controller deletes → Sheet closes → List refreshes
4. **Document Management**: Integrated with existing `EntityDocumentSection` widget
5. **Payment Management**: Add/delete payments through dialogs → Controller updates guest → UI refreshes

## Components and Interfaces

### Enhanced GuestDetailsSheet

**Purpose**: Display complete guest information and provide access to all CRUD operations

**Interface**:
```dart
class GuestDetailsSheet extends StatefulWidget {
  const GuestDetailsSheet({
    super.key,
    required this.controller,
    required this.guestId,
    this.onDeleted, // NEW: Callback when guest is deleted
  });

  final MyGuestsController controller;
  final String guestId;
  final VoidCallback? onDeleted; // NEW
}
```

**Key Features**:
- Real-time updates through `AnimatedBuilder` listening to controller
- Integrated document management via `EntityDocumentSection`
- Payment history with add/delete capabilities
- Edit and delete action buttons
- Contract progress visualization
- Financial summary display

### Enhanced GuestFormSheet

**Purpose**: Create or edit guest information with validation

**Interface**:
```dart
class GuestFormSheet extends StatefulWidget {
  const GuestFormSheet({
    super.key,
    required this.initialDraft,
    this.prefilledApartmentId,
    this.prefilledRoomId,
    this.lockApartmentRoom = false,
    this.availableApartments, // NEW: List of apartments for dropdown
    this.availableRooms, // NEW: List of rooms for dropdown
  });

  final _GuestDraft initialDraft;
  final String? prefilledApartmentId;
  final String? prefilledRoomId;
  final bool lockApartmentRoom;
  final List<Apartment>? availableApartments; // NEW
  final List<Room>? availableRooms; // NEW
}
```

**Validation Rules**:
- Full name: Required, non-empty after trim
- Phone number: Required, non-empty after trim
- Email: Optional, but must be valid email format if provided
- Apartment: Required when not locked
- Contract dates: End date must be after start date
- Monthly rent: Required, must be positive number
- Security deposit: Optional, must be non-negative if provided

### _GuestDraft Model

**Purpose**: Temporary data structure for form state

**Interface**:
```dart
class _GuestDraft {
  const _GuestDraft({
    required this.fullName,
    required this.apartment,
    this.apartmentId, // NEW
    this.roomId, // NEW
    required this.phoneNumber,
    required this.email,
    required this.contractStart,
    required this.contractEnd,
    required this.monthlyRent,
    required this.securityDeposit,
    required this.notes,
  });

  final String fullName;
  final String apartment;
  final String? apartmentId; // NEW
  final String? roomId; // NEW
  final String phoneNumber;
  final String email;
  final DateTime contractStart;
  final DateTime contractEnd;
  final double monthlyRent;
  final double securityDeposit;
  final String notes;

  factory _GuestDraft.fromGuest(Guest guest) {
    return _GuestDraft(
      fullName: guest.fullName,
      apartment: guest.apartment,
      apartmentId: guest.apartmentId, // NEW
      roomId: guest.roomId, // NEW
      phoneNumber: guest.phoneNumber,
      email: guest.email ?? '',
      contractStart: guest.contractStart,
      contractEnd: guest.contractEnd,
      monthlyRent: guest.monthlyRent,
      securityDeposit: guest.securityDeposit,
      notes: guest.notes ?? '',
    );
  }
}
```

### Payment Dialog

**Purpose**: Record new payment for a guest

**Interface**:
```dart
class _PaymentDialog extends StatefulWidget {
  const _PaymentDialog({this.initialDraft});
  
  final _PaymentDraft? initialDraft;
}

class _PaymentDraft {
  const _PaymentDraft({
    required this.amount,
    required this.paidAt,
    required this.method,
    required this.reference,
  });

  final double amount;
  final DateTime paidAt;
  final String method;
  final String reference;
}
```

## Data Models

The existing `Guest` model already supports all required fields:

```dart
class Guest {
  final String id;
  final String fullName;
  final String apartment;
  final String? apartmentId;
  final String? roomId;
  final String phoneNumber;
  final String? email;
  final DateTime contractStart;
  final DateTime contractEnd;
  final double monthlyRent;
  final double securityDeposit;
  final String? notes;
  final List<GuestDocument> documents;
  final List<PaymentRecord> payments;
  
  // Helper methods
  double contractProgress(DateTime reference);
  int daysRemaining(DateTime reference);
  double get totalPaid;
  double get outstandingBalance;
}
```

The model already includes validation methods:
- `validateApartmentExists(List<String> existingApartmentIds)`
- `validateRoomExists(List<String> existingRoomIds)`
- `validateParentEntitiesExist(...)`

## 
Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

After reviewing the acceptance criteria, many are UI-specific interactions that are better tested through examples rather than properties. The following properties focus on the core business logic and data integrity rules that should hold across all inputs.

Property 1: Guest detail view contains all required fields
*For any* guest, when rendering the detail view, the output should contain the guest name, contact information, apartment assignment, room assignment, contract dates, rent amount, security deposit, notes section, documents list, and payments list
**Validates: Requirements 1.2**

Property 2: Financial calculations are correct
*For any* guest with payment records, the displayed total paid amount should equal the sum of all payment amounts, and the outstanding balance should equal the contract value minus total paid (or zero if fully paid)
**Validates: Requirements 1.4, 6.3**

Property 3: Edit form pre-fills with current data
*For any* guest, when opening the edit form, all form fields should be populated with the guest's current values
**Validates: Requirements 2.1**

Property 4: Guest updates persist to database
*For any* guest and any valid set of changes, submitting the edit form should result in the guest record in the database matching the submitted values
**Validates: Requirements 2.3**

Property 5: Updated data appears in detail view
*For any* guest update, after successful submission, the detail view should display the new values
**Validates: Requirements 2.4**

Property 6: Cascade deletion removes all related data
*For any* guest, when deleted, the database should no longer contain the guest record, any documents associated with that guest, or any payments associated with that guest
**Validates: Requirements 3.3**

Property 7: Document list shows all guest documents
*For any* guest, the documents list in the detail view should contain exactly the documents associated with that guest in the database
**Validates: Requirements 4.1**

Property 8: Document information is complete
*For any* document in the list, the rendered output should include the document title, file name, file size, upload date, and note (if present)
**Validates: Requirements 4.2**

Property 9: Document operations update the list
*For any* document upload, rename, or deletion operation, the documents list should immediately reflect the change
**Validates: Requirements 4.5**

Property 10: Payment list shows all guest payments
*For any* guest, the payments list in the detail view should contain exactly the payments associated with that guest in the database
**Validates: Requirements 5.1**

Property 11: Payment information is complete
*For any* payment in the list, the rendered output should include the payment amount, payment date, payment method, and reference (if present)
**Validates: Requirements 5.2**

Property 12: Payment creation updates balance
*For any* valid payment submission, the system should create a new payment record and the outstanding balance should be recalculated to reflect the new payment
**Validates: Requirements 5.4**

Property 13: Real-time updates reflect in detail view
*For any* guest data modification (from any source), the detail view should automatically update to show the new data without requiring manual refresh
**Validates: Requirements 6.1**

Property 14: Empty name validation fails
*For any* string that is empty or contains only whitespace, submitting the edit form with that value as the full name should display a validation error and prevent submission
**Validates: Requirements 7.1**

Property 15: Invalid phone validation fails
*For any* string that is empty or contains only whitespace, submitting the edit form with that value as the phone number should display a validation error and prevent submission
**Validates: Requirements 7.2**

Property 16: Invalid email validation fails
*For any* non-empty string that does not match valid email format (contains @ and domain), submitting the edit form with that value as the email should display a validation error and prevent submission
**Validates: Requirements 7.3**

Property 17: Invalid date range validation fails
*For any* contract end date that is before or equal to the contract start date, submitting the edit form should display a validation error and prevent submission
**Validates: Requirements 7.4**

Property 18: Negative amount validation fails
*For any* negative number, submitting the edit form with that value as monthly rent or security deposit should display a validation error and prevent submission
**Validates: Requirements 7.5**

Property 19: Room filtering by apartment
*For any* apartment selection, the room dropdown should show only rooms where the room's apartmentId matches the selected apartment's id
**Validates: Requirements 8.2**

Property 20: Clearing apartment clears room
*For any* form state where an apartment is selected, clearing the apartment selection should also clear the room selection and show all available rooms
**Validates: Requirements 8.3**

Property 21: Valid assignments persist
*For any* valid apartment and room selections, submitting the form should update the guest record with the apartmentId and roomId values
**Validates: Requirements 8.4**

Property 22: Non-existent entity validation fails
*For any* apartmentId or roomId that does not exist in the database, submitting the edit form should display a validation error and prevent submission
**Validates: Requirements 8.5**

## Error Handling

### Validation Errors

**Form Validation**:
- Display inline error messages below invalid fields
- Prevent form submission until all errors are resolved
- Use Flutter's `Form` and `TextFormField` validation
- Show error messages in red text with appropriate icons

**Database Validation**:
- Check referential integrity before submission
- Validate apartment and room existence
- Show user-friendly error messages for constraint violations

### Network Errors

**Connection Loss**:
- Detect network connectivity issues
- Display error banner at top of detail view
- Disable edit and delete buttons when offline
- Show retry option when connection is restored

**Operation Failures**:
- Catch and handle Supabase exceptions
- Display error messages in SnackBars
- Log errors for debugging
- Provide actionable error messages to users

### Real-time Subscription Errors

**Subscription Failures**:
- Log subscription errors to console
- Attempt to reconnect automatically
- Fall back to manual refresh if subscription fails
- Notify user if real-time updates are unavailable

### Concurrent Modification

**Optimistic UI Updates**:
- Update UI immediately on user action
- Revert changes if database operation fails
- Show conflict resolution dialog if needed
- Refresh from database on conflict

## Testing Strategy

### Unit Tests

Unit tests will verify specific examples and edge cases:

**Form Validation Tests**:
- Test empty name validation
- Test empty phone validation
- Test invalid email formats (missing @, missing domain, etc.)
- Test date range validation (end before start, same dates)
- Test negative amount validation
- Test zero amount handling

**Financial Calculation Tests**:
- Test outstanding balance with no payments
- Test outstanding balance with partial payments
- Test outstanding balance with overpayment
- Test total paid calculation with multiple payments

**Cascade Deletion Tests**:
- Test guest deletion removes documents
- Test guest deletion removes payments
- Test guest deletion with no related data

**Apartment/Room Filtering Tests**:
- Test room filtering by apartment
- Test clearing apartment clears room
- Test showing all rooms when no apartment selected

### Property-Based Tests

Property-based tests will verify universal properties across all inputs using the `test` package with custom generators:

**Property Test Configuration**:
- Use Dart's `test` package
- Create custom generators for Guest, Apartment, Room, Document, and Payment data
- Run each property test for a minimum of 100 iterations
- Tag each test with the property number from this design document

**Generator Strategy**:
- Generate valid guests with random data
- Generate edge cases (empty payments, many documents, expired contracts)
- Generate invalid inputs for validation testing
- Generate concurrent modification scenarios

**Key Properties to Test**:
- Property 2: Financial calculations (generate guests with various payment scenarios)
- Property 6: Cascade deletion (generate guests with varying numbers of documents/payments)
- Property 14-18: Validation rules (generate invalid inputs)
- Property 19-22: Apartment/room logic (generate various apartment/room combinations)

### Integration Tests

Integration tests will verify end-to-end workflows:

**CRUD Workflow Tests**:
- Create guest → View details → Edit → Verify changes → Delete
- Create guest → Add documents → Verify in detail view
- Create guest → Add payments → Verify balance calculation

**Real-time Update Tests**:
- Modify guest in one session → Verify update in another session
- Delete guest in one session → Verify detail view closes in another

**UI Interaction Tests**:
- Tap guest card → Verify detail sheet opens
- Tap edit → Verify form opens with correct data
- Tap delete → Verify confirmation dialog
- Submit form → Verify validation errors appear

### Test Organization

```
test/
├── widgets/
│   ├── guest_card_crud_test.dart (unit tests)
│   ├── guest_details_sheet_pbt_test.dart (property tests)
│   ├── guest_form_validation_pbt_test.dart (property tests)
│   └── guest_financial_calculations_pbt_test.dart (property tests)
├── integration/
│   └── guest_crud_workflow_test.dart (integration tests)
```

## Implementation Notes

### Existing Code Reuse

The current implementation already provides:
- `MyGuestsController` with full CRUD operations
- `GuestDetailsSheet` with most required functionality
- `GuestFormSheet` with form handling
- Real-time subscription mechanism
- Document management integration via `EntityDocumentSection`

### Required Enhancements

**GuestFormSheet**:
- Add apartment/room dropdown selectors
- Implement apartment-based room filtering
- Add validation for referential integrity
- Enhance email validation with regex

**GuestDetailsSheet**:
- Add delete button with confirmation
- Improve error handling display
- Add network status indicator
- Enhance real-time update handling

**Validation**:
- Implement email format validation
- Add referential integrity checks
- Improve error message clarity
- Add form-level validation summary

### Performance Considerations

**Real-time Updates**:
- Use `AnimatedBuilder` to minimize rebuilds
- Only rebuild affected widgets
- Debounce rapid updates if needed

**Large Data Sets**:
- Paginate payment history if needed
- Lazy load documents
- Use `ListView.builder` for efficient rendering

**Network Efficiency**:
- Batch related operations
- Use Supabase's built-in caching
- Minimize redundant queries

## Dependencies

**Existing Dependencies**:
- `flutter`: UI framework
- `supabase_flutter`: Database and real-time subscriptions
- `test`: Testing framework

**No New Dependencies Required**: All functionality can be implemented with existing packages.

## Migration Strategy

This is an enhancement to existing functionality, not a breaking change:

1. Enhance `GuestFormSheet` with apartment/room dropdowns (backward compatible)
2. Add delete functionality to `GuestDetailsSheet` (additive)
3. Improve validation (stricter, but better UX)
4. Add tests incrementally

No data migration required. All changes are UI and validation enhancements.
