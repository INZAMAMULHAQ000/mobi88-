# Design Document

## Overview

The Guest Payment System and Expenses Report feature extends the existing apartment management application with comprehensive payment tracking capabilities. This system enables users to record individual guest payments with real-time synchronization and provides a consolidated expenses report with filtering and calculation features. The design leverages the existing Flutter/Dart architecture with Supabase for backend services and real-time subscriptions.

## Architecture

The payment system follows the established MVC pattern used throughout the application:

- **Models**: `PaymentRecord` (already exists in guest.dart), enhanced payment-related data structures
- **Controllers**: `PaymentController` for payment operations, enhanced `GuestController` for payment integration
- **Repositories**: Enhanced `DataRepository` with payment-specific methods and real-time subscriptions
- **Views**: Payment recording widgets, `ExpensesReportScreen`, and integration with existing guest screens
- **Real-time Layer**: Supabase real-time subscriptions for instant data synchronization

The system integrates seamlessly with the existing guest management workflow while maintaining separation of concerns and following established patterns.

## Components and Interfaces

### Core Components

1. **PaymentController**
   - Manages payment CRUD operations
   - Handles real-time payment data streams
   - Provides payment validation and business logic
   - Integrates with existing guest management workflow

2. **PaymentRepository** (extension of DataRepository)
   - Handles Supabase payment operations
   - Manages real-time subscriptions for payment changes
   - Provides payment querying and filtering capabilities
   - Ensures data consistency with guest records

3. **ExpensesReportScreen**
   - Displays consolidated payment data from all guests
   - Implements date range filtering
   - Shows real-time total calculations
   - Provides responsive layout for different screen sizes

4. **PaymentRecordingWidget**
   - Form for adding new payment records
   - Input validation for amount, method, reference, and date
   - Integration with guest detail screens
   - Real-time submission and feedback

5. **PaymentListWidget**
   - Displays payment records for individual guests
   - Real-time updates when payments are added/modified
   - Integration with existing guest management UI

### Interface Specifications

```dart
// Payment Controller Interface
abstract class PaymentControllerInterface {
  Stream<List<PaymentRecord>> get paymentsStream;
  Future<void> addPayment(PaymentRecord payment);
  Future<void> updatePayment(PaymentRecord payment);
  Future<void> deletePayment(String paymentId);
  List<PaymentRecord> getPaymentsForGuest(String guestId);
  List<PaymentRecord> getPaymentsInDateRange(DateTime start, DateTime end);
  double calculateTotal(List<PaymentRecord> payments);
}

// Payment Repository Interface
abstract class PaymentRepositoryInterface {
  Stream<List<PaymentRecord>> get allPaymentsStream;
  Future<PaymentRecord> createPayment(PaymentRecord payment);
  Future<PaymentRecord> updatePayment(PaymentRecord payment);
  Future<void> deletePayment(String paymentId);
  Future<List<PaymentRecord>> getPaymentsByDateRange(DateTime start, DateTime end);
  Future<List<PaymentRecord>> getPaymentsForGuest(String guestId);
}
```

## Data Models

### Enhanced PaymentRecord Model

The existing `PaymentRecord` class in `guest.dart` already provides the core structure. Additional enhancements may include:

```dart
class PaymentRecord {
  final String id;
  final String guestId;
  final double amount;
  final DateTime paidAt;
  final String method;
  final String? reference;
  final DateTime? createdAt;
  
  // Additional computed properties
  String get guestName; // Resolved from guest relationship
  bool isInDateRange(DateTime start, DateTime end);
  Map<String, dynamic> toDisplayMap(); // For UI rendering
}
```

### Payment Method Enumeration

```dart
enum PaymentMethod {
  cash('Cash'),
  bankTransfer('Bank Transfer'),
  creditCard('Credit Card'),
  debitCard('Debit Card'),
  digitalWallet('Digital Wallet'),
  check('Check'),
  other('Other');
  
  const PaymentMethod(this.displayName);
  final String displayName;
}
```

### Expenses Report Data Model

```dart
class ExpensesReportData {
  final List<PaymentRecord> payments;
  final DateTime? startDate;
  final DateTime? endDate;
  final double totalAmount;
  final int recordCount;
  
  ExpensesReportData({
    required this.payments,
    this.startDate,
    this.endDate,
  }) : totalAmount = payments.fold(0, (sum, p) => sum + p.amount),
       recordCount = payments.length;
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Payment validation consistency
*For any* payment record submission, all required fields (amount, payment method, guest ID, date) must be validated before storage, and invalid submissions should be rejected consistently
**Validates: Requirements 1.2**

### Property 2: Payment storage with guest association
*For any* valid payment record, when stored in Supabase, it must maintain the correct association with the specified guest and be retrievable through guest queries
**Validates: Requirements 1.3**

### Property 3: Payment record structure completeness
*For any* created payment record, it must contain all required fields (amount, payment method, reference, payment date-time) with appropriate data types
**Validates: Requirements 1.4**

### Property 4: Numeric precision handling
*For any* payment amount input, the system must accept and store numeric values with appropriate decimal precision without data loss
**Validates: Requirements 1.5**

### Property 5: Real-time payment insertion
*For any* payment record submission, the data must be inserted into Supabase and trigger real-time updates to all connected clients
**Validates: Requirements 2.1**

### Property 6: Real-time UI synchronization
*For any* payment record addition, all screens displaying payment data must receive and reflect the update immediately without manual refresh
**Validates: Requirements 2.2, 2.3**

### Property 7: Expenses report data completeness
*For any* expenses report load, all payment records from all guests must be retrieved and displayed with complete information (guest name, amount, method, reference, date-time)
**Validates: Requirements 3.2, 3.3**

### Property 8: Real-time expenses report updates
*For any* new payment record added while the expenses report is active, the record must appear in the display automatically if it matches current filter criteria
**Validates: Requirements 3.4, 3.5**

### Property 9: Date range filtering accuracy
*For any* start and end date combination, the filter must display only payment records where the payment date falls within the specified range (inclusive)
**Validates: Requirements 4.2, 4.3, 4.4**

### Property 10: Total calculation accuracy
*For any* set of displayed payment records, the total amount must equal the mathematical sum of all individual payment amounts
**Validates: Requirements 5.1**

### Property 11: Dynamic total recalculation
*For any* change in displayed payment records (due to filtering, additions, modifications, or deletions), the total amount must recalculate immediately and accurately
**Validates: Requirements 5.2, 5.3, 5.4**

### Property 12: Cross-module data consistency
*For any* payment data update, changes must be reflected consistently across all guest information displays and related UI components
**Validates: Requirements 6.3**

## Error Handling

### Payment Validation Errors
- Invalid amount values (negative, non-numeric, excessive precision)
- Missing required fields (guest ID, amount, payment method)
- Invalid date ranges or future payment dates
- Guest ID references to non-existent guests

### Network and Database Errors
- Supabase connection failures during payment submission
- Real-time subscription disconnections
- Timeout errors during data retrieval
- Concurrent modification conflicts

### UI Error States
- Loading states during payment operations
- Error messages for validation failures
- Retry mechanisms for network failures
- Graceful degradation when real-time features are unavailable

### Error Recovery Strategies
- Automatic retry for transient network errors
- Local caching of payment data during offline periods
- User-friendly error messages with actionable guidance
- Fallback to manual refresh when real-time updates fail

## Testing Strategy

### Dual Testing Approach

The payment system requires both unit testing and property-based testing to ensure comprehensive coverage:

**Unit Testing Requirements:**
- Unit tests verify specific examples, edge cases, and error conditions
- Integration points between payment components and existing guest modules
- UI component behavior and user interaction flows
- Error handling scenarios and recovery mechanisms

**Property-Based Testing Requirements:**
- Property tests verify universal properties across all valid inputs using **fast_check** for Dart/Flutter
- Each property-based test must run a minimum of 100 iterations
- Property tests must be tagged with comments referencing design document properties
- Tag format: **Feature: guest-payment-system, Property {number}: {property_text}**
- Each correctness property must be implemented by a single property-based test

**Testing Framework Selection:**
- **Unit Tests**: Flutter's built-in test framework with mockito for mocking
- **Property-Based Tests**: fast_check package for Dart property-based testing
- **Integration Tests**: Flutter integration test framework for end-to-end scenarios

**Coverage Requirements:**
- All payment CRUD operations must have both unit and property tests
- Real-time synchronization behavior must be tested with integration tests
- UI components must have widget tests for user interactions
- Error handling paths must be covered with unit tests

### Test Data Generation

Property-based tests will use smart generators that:
- Generate valid payment records with realistic amounts and dates
- Create invalid inputs to test validation boundaries
- Generate date ranges for filtering tests
- Create concurrent scenarios for real-time testing

### Performance Testing

- Payment list rendering performance with large datasets
- Real-time update latency measurements
- Memory usage during extended real-time sessions
- Database query performance for date range filtering