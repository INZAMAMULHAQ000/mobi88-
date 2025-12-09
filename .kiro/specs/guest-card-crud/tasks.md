 # Implementation Plan

- [x] 1. Enhance GuestFormSheet with apartment and room dropdowns





  - Add apartment dropdown selector that fetches available apartments from DataRepository
  - Add room dropdown selector that fetches available rooms from DataRepository
  - Implement room filtering logic to show only rooms for selected apartment
  - Implement clearing logic: when apartment is cleared, clear room and show all rooms
  - Update _GuestDraft model to include apartmentId and roomId fields
  - Update form submission to save apartmentId and roomId to guest record
  - _Requirements: 8.1, 8.2, 8.3, 8.4_

- [x] 1.1 Write property test for apartment/room filtering


  - **Property 19: Room filtering by apartment**
  - **Validates: Requirements 8.2**

- [x] 1.2 Write property test for clearing apartment clears room


  - **Property 20: Clearing apartment clears room**
  - **Validates: Requirements 8.3**

- [x] 1.3 Write property test for valid assignments persist


  - **Property 21: Valid assignments persist**
  - **Validates: Requirements 8.4**

- [x] 2. Add form validation for referential integrity





  - Implement validation to check if selected apartmentId exists in database
  - Implement validation to check if selected roomId exists in database
  - Display validation error if apartment or room no longer exists
  - Prevent form submission when referential integrity validation fails
  - _Requirements: 8.5_

- [x] 2.1 Write property test for non-existent entity validation


  - **Property 22: Non-existent entity validation fails**
  - **Validates: Requirements 8.5**

- [x] 3. Enhance email validation in GuestFormSheet





  - Add email format validation using regex pattern
  - Check for @ symbol and domain in email
  - Allow empty email (optional field)
  - Display validation error for invalid email format
  - Prevent form submission with invalid email
  - _Requirements: 7.3_

- [x] 3.1 Write property test for invalid email validation


  - **Property 16: Invalid email validation fails**
  - **Validates: Requirements 7.3**

- [x] 4. Improve date range validation





  - Add validation to ensure contract end date is after start date
  - Display validation error when end date is before or equal to start date
  - Prevent form submission with invalid date range
  - _Requirements: 7.4_

- [x] 4.1 Write property test for invalid date range validation


  - **Property 17: Invalid date range validation fails**
  - **Validates: Requirements 7.4**

- [x] 5. Add negative amount validation





  - Add validation to ensure monthly rent is positive
  - Add validation to ensure security deposit is non-negative
  - Display validation errors for negative amounts
  - Prevent form submission with negative amounts
  - _Requirements: 7.5_

- [x] 5.1 Write property test for negative amount validation


  - **Property 18: Negative amount validation fails**
  - **Validates: Requirements 7.5**

- [x] 6. Add delete functionality to GuestDetailsSheet





  - Add delete button to the guest detail view header
  - Implement confirmation dialog that shows guest name
  - Call controller.removeGuest() when user confirms deletion
  - Close detail sheet after successful deletion
  - Show success message in SnackBar
  - Handle deletion errors gracefully
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [x] 6.1 Write property test for cascade deletion


  - **Property 6: Cascade deletion removes all related data**
  - **Validates: Requirements 3.3**

- [x] 7. Enhance GuestDetailsSheet with improved error handling





  - Add network status indicator at top of sheet
  - Disable edit and delete buttons when offline
  - Display error banner for network issues
  - Add retry mechanism for failed operations
  - Show user-friendly error messages in SnackBars
  - _Requirements: 6.5_

- [x] 8. Verify real-time updates in GuestDetailsSheet





  - Ensure AnimatedBuilder properly listens to controller changes
  - Verify detail view updates when guest data changes
  - Verify documents list updates when documents change
  - Verify payments list and balance update when payments change
  - Test that detail view closes if guest is deleted externally
  - _Requirements: 6.1, 6.2, 6.3, 6.4_

- [x] 8.1 Write property test for real-time updates


  - **Property 13: Real-time updates reflect in detail view**
  - **Validates: Requirements 6.1**

- [x] 8.2 Write property test for document operations update list


  - **Property 9: Document operations update the list**
  - **Validates: Requirements 4.5**

- [x] 8.3 Write property test for payment creation updates balance


  - **Property 12: Payment creation updates balance**
  - **Validates: Requirements 5.4**

- [x] 9. Add comprehensive unit tests for form validation


  - Write unit test for empty name validation
  - Write unit test for empty phone validation
  - Write unit test for various invalid email formats
  - Write unit test for date range edge cases
  - Write unit test for negative and zero amounts
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5_

- [x] 9.1 Write property test for empty name validation


  - **Property 14: Empty name validation fails**
  - **Validates: Requirements 7.1**

- [x] 9.2 Write property test for invalid phone validation


  - **Property 15: Invalid phone validation fails**
  - **Validates: Requirements 7.2**

- [x] 10. Add unit tests for financial calculations



  - Write unit test for outstanding balance with no payments
  - Write unit test for outstanding balance with partial payments
  - Write unit test for outstanding balance with overpayment
  - Write unit test for total paid calculation with multiple payments
  - _Requirements: 1.4, 6.3_

- [x] 10.1 Write property test for financial calculations


  - **Property 2: Financial calculations are correct**
  - **Validates: Requirements 1.4, 6.3**

- [x] 11. Add property tests for detail view rendering





  - Create generator for random Guest objects
  - Create generator for random Document objects
  - Create generator for random Payment objects
  - _Requirements: 1.2, 1.3, 4.1, 4.2, 5.1, 5.2_

- [x] 11.1 Write property test for guest detail view contains all fields


  - **Property 1: Guest detail view contains all required fields**
  - **Validates: Requirements 1.2**

- [x] 11.2 Write property test for document list completeness


  - **Property 7: Document list shows all guest documents**
  - **Validates: Requirements 4.1**

- [x] 11.3 Write property test for document information completeness


  - **Property 8: Document information is complete**
  - **Validates: Requirements 4.2**

- [x] 11.4 Write property test for payment list completeness


  - **Property 10: Payment list shows all guest payments**
  - **Validates: Requirements 5.1**

- [x] 11.5 Write property test for payment information completeness


  - **Property 11: Payment information is complete**
  - **Validates: Requirements 5.2**

- [x] 12. Add property tests for edit form behavior






  - Create test for edit form pre-filling with current data
  - Create test for guest updates persisting to database
  - Create test for updated data appearing in detail view
  - _Requirements: 2.1, 2.3, 2.4_

- [x] 12.1 Write property test for edit form pre-fills



  - **Property 3: Edit form pre-fills with current data**
  - **Validates: Requirements 2.1**

- [x] 12.2 Write property test for guest updates persist


  - **Property 4: Guest updates persist to database**
  - **Validates: Requirements 2.3**



- [x] 12.3 Write property test for updated data appears in view





  - **Property 5: Updated data appears in detail view**
  - **Validates: Requirements 2.4**

- [x] 13. Add integration tests for complete CRUD workflows




  - Write integration test for create → view → edit → delete workflow
  - Write integration test for adding documents and verifying in detail view
  - Write integration test for adding payments and verifying balance calculation
  - Write integration test for real-time updates across sessions
  - _Requirements: All_

- [x] 14. Update home screen navigation to use MyGuestsScreen
  - Update main.dart to navigate to MyGuestsScreen instead of SimpleGuestsScreen
  - Pass MyGuestsController instead of GuestController
  - Ensure proper initialization of MyGuestsController
  - _Requirements: All (enables access to CRUD functionality)_

- [ ] 15. Checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.
