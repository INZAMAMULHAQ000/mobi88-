 # Implementation Plan

- [x] 1. Update data models to ensure foreign key relationships





  - Add validation helpers to models for checking parent entity existence
  - Ensure Guest model properly uses apartmentId and roomId fields
  - _Requirements: 7.1, 7.2_

- [x] 1.1 Write property test for room filtering


  - **Property 1: Room filtering correctness**
  - **Validates: Requirements 1.1, 1.2, 1.4**

- [x] 1.2 Write property test for guest filtering


  - **Property 2: Guest filtering correctness**
  - **Validates: Requirements 3.1, 3.2, 3.4**

- [x] 2. Enhance ApartmentCard with navigation to rooms





  - Add onTap callback to _ApartmentCard widget
  - Implement navigation to filtered rooms screen when apartment is tapped
  - Pass apartment context (ID and object) to rooms screen
  - _Requirements: 1.1, 6.1_

- [x] 3. Modify MyRoomsScreen to support apartment context filtering





  - Add optional apartmentId and apartment parameters to MyRoomsScreen
  - Implement filtering logic to show only rooms for selected apartment
  - Update app bar to display apartment name when in filtered mode
  - Add back button navigation to return to apartments list
  - Display empty state when apartment has no rooms
  - _Requirements: 1.1, 1.2, 1.5, 6.3_

- [x] 3.1 Write property test for room creation with context


  - **Property 3: Room creation with context**
  - **Validates: Requirements 2.2, 2.4**

- [x] 3.2 Write property test for room update preserving apartment

  - **Property 4: Room update preserves apartment relationship**
  - **Validates: Requirements 2.5**

- [x] 4. Update room creation to require apartment context





  - Modify _openCreateRoomSheet to accept apartmentId parameter
  - Pass apartmentId to RoomFormSheet
  - Auto-fill apartment_id in room creation
  - Disable/hide room creation button when no apartment context exists
  - Update room creation to use provided apartmentId instead of hardcoded value
  - _Requirements: 2.1, 2.2, 2.3_

- [x] 5. Enhance RoomCard with navigation to guests





  - Add onTap callback to _RoomCard widget
  - Implement navigation to filtered guests screen when room is tapped
  - Pass room and apartment context to guests screen
  - _Requirements: 3.1, 6.4_

- [x] 6. Create RoomGuestsScreen for filtered guest view





  - Create new RoomGuestsScreen widget that accepts roomId, room, and apartment
  - Display room and apartment context in app bar
  - Filter and display guests for the selected room
  - Add back button navigation to return to rooms list
  - Display empty state when room has no guests
  - Implement guest creation with pre-filled room_id and apartment_id
  - _Requirements: 3.1, 3.2, 3.5, 4.2, 6.4_

- [x] 6.1 Write property test for guest creation with context


  - **Property 5: Guest creation with context**
  - **Validates: Requirements 4.2, 4.4**

- [x] 6.2 Write property test for guest updates propagating


  - **Property 6: Guest updates propagate across views**
  - **Validates: Requirements 5.5**

- [x] 7. Update guest creation to support room context





  - Modify GuestFormSheet to accept prefilledApartmentId and prefilledRoomId
  - Add lockApartmentRoom parameter to prevent changing context fields
  - Pre-fill apartment and room fields when creating from room context
  - Disable apartment/room selection when locked (from room context)
  - Disable/hide guest creation button in room view when no room context
  - _Requirements: 4.1, 4.2, 4.3_

- [x] 8. Implement guest profile navigation from room context





  - Add navigation from guest tap in RoomGuestsScreen to main guests module
  - Open GuestDetailsSheet with selected guest
  - Ensure guest details can be edited from this view
  - Implement proper back navigation to return to room guests view
  - _Requirements: 5.1, 5.2, 5.3, 5.4_

- [x] 8.1 Write property test for navigation context preservation


  - **Property 7: Navigation context preservation**
  - **Validates: Requirements 6.2, 6.5**

- [x] 9. Add referential integrity validation





  - Implement validation in room creation to check apartment exists
  - Implement validation in guest creation to check room and apartment exist
  - Show appropriate error messages when validation fails
  - _Requirements: 7.1, 7.2_

- [x] 9.1 Write property test for room creation referential integrity


  - **Property 8: Referential integrity on room creation**
  - **Validates: Requirements 7.1**

- [x] 9.2 Write property test for guest creation referential integrity

  - **Property 9: Referential integrity on guest creation**
  - **Validates: Requirements 7.2**

- [x] 10. Implement cascade delete or prevention logic





  - Add logic to check for dependent rooms before apartment deletion
  - Add logic to check for dependent guests before room deletion
  - Show confirmation dialog explaining dependent entities
  - Implement cascade delete or prevent deletion based on business rules
  - _Requirements: 7.3, 7.4_

- [x] 10.1 Write property test for apartment deletion with rooms


  - **Property 10: Apartment deletion with dependent rooms**
  - **Validates: Requirements 7.3**

- [x] 10.2 Write property test for room deletion with guests


  - **Property 11: Room deletion with dependent guests**
  - **Validates: Requirements 7.4**

- [x] 11. Enhance main guests module with filtering





  - Keep existing MyGuestsScreen functionality intact
  - Add optional filtering by apartment or room
  - Ensure all CRUD operations work in main module
  - Allow manual apartment and room selection when creating/editing guests
  - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

- [x] 11.1 Write property test for main module filtering


  - **Property 12: Main module filtering correctness**
  - **Validates: Requirements 8.5**

- [x] 12. Update navigation and routing





  - Ensure proper route definitions for new screens
  - Implement breadcrumb or context display in app bars
  - Test navigation flow: apartments → rooms → guests → guest profile
  - Verify back navigation works correctly at each level
  - _Requirements: 6.1, 6.2, 6.5_

- [x] 13. Checkpoint - Ensure all tests pass





  - Ensure all tests pass, ask the user if questions arise.
