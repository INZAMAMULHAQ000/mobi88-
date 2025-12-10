# Requirements Document

## Introduction

This document specifies the requirements for making the document manager navigation accessible on small screens (mobile devices like Android and iPhones). Currently, the tree navigation panel showing Apartments, Rooms, and Guests is only visible on screens wider than 800px. On smaller screens, users cannot navigate between entity folders, making the document manager unusable on mobile devices.

## Glossary

- **Document Manager**: The standalone screen that displays documents organized by apartments, rooms, and guests
- **Tree Navigation**: The left sidebar showing expandable folders for Apartments, Rooms, and Guests with document counts
- **Entity Folder**: A folder representing an apartment, room, or guest that contains associated documents
- **Small Screen**: A device with screen width less than 800px (typically mobile phones)
- **Wide Screen**: A device with screen width of 800px or greater (typically tablets and desktops)
- **Breadcrumb**: A navigation element showing the current location in the folder hierarchy
- **Navigation Drawer**: A slide-out panel that appears from the side of the screen, typically triggered by a menu button

## Requirements

### Requirement 1

**User Story:** As a mobile user, I want to access the navigation filters on my phone, so that I can browse documents by apartment, room, or guest.

#### Acceptance Criteria

1. WHEN a user opens the Document Manager on a small screen THEN the system SHALL display a navigation menu button in the app bar
2. WHEN a user taps the navigation menu button THEN the system SHALL open a drawer containing the tree navigation widget
3. WHEN a user selects an entity folder from the drawer THEN the system SHALL close the drawer and display the filtered documents
4. WHEN the drawer is open THEN the system SHALL allow the user to dismiss it by tapping outside the drawer or using the back gesture
5. WHEN a user navigates to a different entity folder THEN the system SHALL update the content area to show documents for that entity

### Requirement 2

**User Story:** As a mobile user, I want to see which folder I'm currently viewing, so that I understand the context of the displayed documents.

#### Acceptance Criteria

1. WHEN a user selects an entity folder on a small screen THEN the system SHALL display a breadcrumb or context indicator showing the selected entity
2. WHEN no entity folder is selected THEN the system SHALL display "All Documents" as the context
3. WHEN an entity folder is selected THEN the system SHALL display the entity type and name in the breadcrumb
4. WHEN a user taps the breadcrumb THEN the system SHALL open the navigation drawer to allow changing the selection
5. THE breadcrumb SHALL be visible at all times when viewing documents on small screens

### Requirement 3

**User Story:** As a mobile user, I want the navigation experience to feel native to mobile devices, so that the app is intuitive and easy to use.

#### Acceptance Criteria

1. THE navigation drawer SHALL slide in from the left edge of the screen
2. THE navigation drawer SHALL occupy at most 85% of the screen width on small devices
3. WHEN the drawer is open THEN the system SHALL dim the background content area
4. THE drawer animation SHALL complete within 300 milliseconds
5. THE navigation drawer SHALL support standard mobile gestures including swipe-to-close

### Requirement 4

**User Story:** As a user on any device, I want the navigation to work consistently, so that I have a seamless experience across desktop and mobile.

#### Acceptance Criteria

1. THE tree navigation widget SHALL function identically in both the drawer and the sidebar
2. WHEN a user selects an entity folder THEN the system SHALL apply the same filtering logic regardless of screen size
3. THE document counts displayed in the navigation SHALL be accurate and consistent across all screen sizes
4. THE upload functionality SHALL remain accessible after selecting an entity folder on small screens
5. THE system SHALL preserve the selected entity folder when rotating the device or resizing the window
