# Implementation Plan

- [ ] 1. Set up payment system foundation and database schema
  - Create Supabase table schema for guest_payments if not exists
  - Verify PaymentRecord model structure matches requirements
  - Set up database indexes for performance optimization
  - _Requirements: 1.4, 2.1_

- [ ] 2. Implement PaymentController for payment operations
  - Create PaymentController class with real-time stream management
  - Implement payment CRUD operations (create, read, update, delete)
  - Add payment validation logic for required fields and data types
  - Integrate with existing DataRepository pattern
  - _Requirements: 1.2, 1.3, 1.5, 2.1_

- [ ]* 2.1 Write property test for payment validation consistency
  - **Property 1: Payment validation consistency**
  - **Validates: Requirements 1.2**

- [ ]* 2.2 Write property test for payment storage with guest association
  - **Property 2: Payment storage with guest association**
  - **Validates: Requirements 1.3**

- [ ]* 2.3 Write property test for payment record structure completeness
  - **Property 3: Payment record structure completeness**
  - **Validates: Requirements 1.4**

- [ ]* 2.4 Write property test for numeric precision handling
  - **Property 4: Numeric precision handling**
  - **Validates: Requirements 1.5**

- [ ] 3. Enhance DataRepository with payment-specific methods
  - Add payment table operations to DataRepository
  - Implement real-time subscriptions for payment changes
  - Create payment querying methods (by guest, by date range)
  - Add payment filtering and sorting capabilities
  - _Requirements: 2.1, 2.2, 2.3, 3.2, 4.2_

- [ ]* 3.1 Write property test for real-time payment insertion
  - **Property 5: Real-time payment insertion**
  - **Validates: Requirements 2.1**

- [ ]* 3.2 Write property test for real-time UI synchronization
  - **Property 6: Real-time UI synchronization**
  - **Validates: Requirements 2.2, 2.3**

- [ ] 4. Create PaymentRecordingWidget for payment entry
  - Build payment form with amount, method, reference, and date fields
  - Implement input validation and error display
  - Add payment method dropdown with predefined options
  - Integrate date/time picker for payment date selection
  - Connect to PaymentController for submission
  - _Requirements: 1.1, 1.2, 1.5, 6.1_

- [ ] 5. Integrate payment recording with guest detail screens
  - Add payment section to existing guest detail views
  - Implement PaymentListWidget to display guest payments
  - Add "Record Payment" button and modal integration
  - Ensure real-time updates in guest payment lists
  - _Requirements: 2.2, 6.1, 6.3_

- [ ] 6. Create ExpensesReportScreen for consolidated payment view
  - Build main expenses report screen layout
  - Implement payment list display with all required fields
  - Add navigation from home screen "Expenses Report" card
  - Set up real-time payment data loading and display
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [ ]* 6.1 Write property test for expenses report data completeness
  - **Property 7: Expenses report data completeness**
  - **Validates: Requirements 3.2, 3.3**

- [ ]* 6.2 Write property test for real-time expenses report updates
  - **Property 8: Real-time expenses report updates**
  - **Validates: Requirements 3.4, 3.5**

- [ ] 7. Implement date range filtering functionality
  - Create date filter widget with start and end date pickers
  - Implement instant filtering logic without manual refresh
  - Add filter state management and persistence
  - Integrate with expenses report display
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [ ]* 7.1 Write property test for date range filtering accuracy
  - **Property 9: Date range filtering accuracy**
  - **Validates: Requirements 4.2, 4.3, 4.4**

- [ ] 8. Implement total amount calculation and display
  - Create TotalCalculatorWidget for dynamic total display
  - Implement real-time total recalculation logic
  - Add total display at bottom of expenses report
  - Ensure total updates with filtering and real-time changes
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

- [ ]* 8.1 Write property test for total calculation accuracy
  - **Property 10: Total calculation accuracy**
  - **Validates: Requirements 5.1**

- [ ]* 8.2 Write property test for dynamic total recalculation
  - **Property 11: Dynamic total recalculation**
  - **Validates: Requirements 5.2, 5.3, 5.4**

- [ ] 9. Update home screen navigation for Expenses Report
  - Modify main.dart to handle Expenses Report card tap
  - Remove "coming soon" placeholder for Expenses Report
  - Add proper navigation to ExpensesReportScreen
  - Ensure consistent navigation patterns
  - _Requirements: 3.1, 6.2_

- [ ] 10. Implement error handling and user feedback
  - Add error handling for payment validation failures
  - Implement network error recovery for Supabase operations
  - Create user-friendly error messages and loading states
  - Add retry mechanisms for failed operations
  - _Requirements: 1.2, 2.1, 2.2_

- [ ] 11. Checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

- [ ]* 11.1 Write property test for cross-module data consistency
  - **Property 12: Cross-module data consistency**
  - **Validates: Requirements 6.3**

- [ ] 12. Final integration and testing
  - Test complete payment workflow from guest details to expenses report
  - Verify real-time synchronization across all screens
  - Test date filtering with various date ranges
  - Validate total calculations with different payment scenarios
  - Ensure seamless integration with existing guest management
  - _Requirements: 6.2, 6.4, 6.5_

- [ ] 13. Final Checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.