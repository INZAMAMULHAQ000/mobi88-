# Implementation Plan

- [x] 1. Create BreadcrumbBar widget for small screens





  - Create new file `lib/widgets/breadcrumb_bar.dart`
  - Implement widget that displays current navigation context
  - Show "All Documents" when no entity selected
  - Show entity type and name when entity selected
  - Include appropriate icon for entity type (building/door/person)
  - Make tappable with onTap callback
  - Include dropdown icon to indicate interactivity
  - Use proper styling with subtle background
  - Ensure minimum 48x48 touch target for accessibility
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [ ]* 1.1 Write property test for breadcrumb entity context display
  - **Property 2: Breadcrumb displays entity context**
  - **Validates: Requirements 2.1, 2.3**

- [x] 2. Add drawer support to DocumentManagerScreen





  - Add `GlobalKey<ScaffoldState>` to manage drawer state
  - Add `Drawer` widget to `Scaffold` for small screens only
  - Set drawer width to min(screen width * 0.85, 300)
  - Include `TreeNavigationWidget` in drawer
  - Add hamburger menu button to AppBar for small screens
  - Wire menu button to open drawer
  - Add helper methods `_openDrawer()` and `_closeDrawer()`
  - _Requirements: 1.1, 1.2, 3.1, 3.2_

- [x] 3. Modify TreeNavigationWidget to support drawer context




  - Add optional `onEntitySelected` callback parameter
  - Call callback after entity folder is selected
  - Ensure widget works identically in drawer and sidebar contexts
  - _Requirements: 1.3, 4.1_

- [x] 4. Integrate breadcrumb into ContentArea for small screens









  - Add breadcrumb bar above document list on small screens only
  - Wire breadcrumb tap to open drawer
  - Update breadcrumb when entity selection changes
  - Ensure breadcrumb is always visible on small screens
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [x] 5. Wire drawer to close after entity selection




  - Pass `_closeDrawer` callback to `TreeNavigationWidget` in drawer
  - Ensure drawer closes automatically after selecting entity
  - Verify document list updates after drawer closes
  - _Requirements: 1.3, 1.5_

- [ ]* 5.1 Write property test for entity selection filtering consistency
  - **Property 1: Entity selection filters documents consistently**
  - **Validates: Requirements 1.5, 4.1, 4.2**

- [ ]* 5.2 Write property test for document count consistency
  - **Property 3: Document counts are consistent across layouts**
  - **Validates: Requirements 4.3**

- [ ]* 5.3 Write property test for state preservation
  - **Property 4: State preservation across configuration changes**
  - **Validates: Requirements 4.5**

- [x] 6. Add widget tests for responsive layout




  - Test menu button appears on small screens
  - Test menu button does not appear on wide screens
  - Test drawer renders on small screens
  - Test sidebar renders on wide screens
  - Test breadcrumb appears on small screens with entity selected
  - Test breadcrumb does not appear on wide screens
  - _Requirements: 1.1, 2.5, 4.2_

- [ ]* 6.1 Write integration tests for drawer interactions
  - Test drawer opens when menu button tapped
  - Test drawer closes after entity selection
  - Test drawer can be dismissed by tapping outside
  - Test breadcrumb updates after entity selection
  - Test document list updates after entity selection from drawer
  - _Requirements: 1.2, 1.3, 1.4, 1.5, 2.1_

- [ ] 7. Checkpoint - Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.
