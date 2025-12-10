# Design Document: Mobile Document Navigation

## Overview

This design adds responsive navigation to the Document Manager screen, making it fully functional on mobile devices. The solution uses a navigation drawer pattern for small screens while maintaining the existing sidebar layout for wide screens. A breadcrumb component provides context about the currently selected folder.

## Architecture

The implementation follows Flutter's responsive design patterns:

1. **Conditional Layout**: Use `MediaQuery` to detect screen size and render appropriate navigation UI
2. **Drawer Pattern**: Leverage Flutter's `Drawer` widget for mobile navigation
3. **Shared Widget**: Reuse the existing `TreeNavigationWidget` in both sidebar and drawer contexts
4. **State Management**: The existing `DocumentController` manages navigation state consistently across layouts

### Component Hierarchy

```
DocumentManagerScreen
├── AppBar (with conditional menu button)
├── Drawer (small screens only)
│   └── TreeNavigationWidget
└── Body
    ├── TreeNavigationWidget (wide screens, sidebar)
    └── ContentArea
        ├── BreadcrumbBar (small screens only)
        └── DocumentListWidget
```

## Components and Interfaces

### 1. Modified DocumentManagerScreen

**Changes:**
- Add `Drawer` widget to `Scaffold` for small screens
- Add hamburger menu button to `AppBar` for small screens
- Add `GlobalKey<ScaffoldState>` to programmatically control drawer

**Interface:**
```dart
class _DocumentManagerScreenState extends State<DocumentManagerScreen> {
  late final DocumentController _controller;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }
  
  void _closeDrawer() {
    _scaffoldKey.currentState?.closeDrawer();
  }
}
```

### 2. New BreadcrumbBar Widget

A new widget that displays the current navigation context on small screens.

**Interface:**
```dart
class BreadcrumbBar extends StatelessWidget {
  const BreadcrumbBar({
    required this.controller,
    required this.onTap,
    super.key,
  });
  
  final DocumentController controller;
  final VoidCallback onTap;
  
  @override
  Widget build(BuildContext context);
}
```

**Behavior:**
- Shows "All Documents" when no entity is selected
- Shows entity type and name when an entity is selected (e.g., "Apartment: Sunset Villa")
- Tappable to open the navigation drawer
- Includes a dropdown icon to indicate interactivity

### 3. Modified TreeNavigationWidget

**Changes:**
- Accept optional callback to close drawer after selection
- Call callback after entity folder is selected

**Interface Addition:**
```dart
class TreeNavigationWidget extends StatelessWidget {
  const TreeNavigationWidget({
    required this.controller,
    this.onEntitySelected, // New optional parameter
    super.key,
  });
  
  final DocumentController controller;
  final VoidCallback? onEntitySelected; // Called after selecting entity
}
```

## Data Models

No new data models required. The existing `DocumentController` already manages:
- `selectedEntityId`: The currently selected entity ID
- `selectedEntityType`: The type of selected entity ('apartment', 'room', 'guest')
- Entity folder lists with document counts

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system—essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

### Property 1: Entity selection filters documents consistently

*For any* entity (apartment, room, or guest) and any screen size (small or wide), when a user selects that entity from the navigation, the displayed documents should be filtered to show only documents associated with that entity, regardless of whether the navigation is in a drawer or sidebar.

**Validates: Requirements 1.5, 4.1, 4.2**

### Property 2: Breadcrumb displays entity context

*For any* selected entity on a small screen, the breadcrumb should display both the entity type and the entity name (e.g., "Apartment: Sunset Villa", "Room: 101", "Guest: John Doe").

**Validates: Requirements 2.1, 2.3**

### Property 3: Document counts are consistent across layouts

*For any* entity folder, the document count displayed in the navigation should be identical whether viewed in the drawer (small screen) or sidebar (wide screen).

**Validates: Requirements 4.3**

### Property 4: State preservation across configuration changes

*For any* selected entity, when the screen size changes (e.g., device rotation, window resize), the selected entity should remain selected and the filtered documents should remain displayed.

**Validates: Requirements 4.5**

## Error Handling

1. **Drawer State Errors**: Wrap drawer operations in null-safe calls
2. **Controller Errors**: Existing error handling in `DocumentController` remains unchanged
3. **Animation Errors**: Use Flutter's built-in drawer animations which handle errors gracefully

## Testing Strategy

### Unit Tests

1. Test `BreadcrumbBar` rendering with different controller states:
   - No entity selected → shows "All Documents"
   - Apartment selected → shows "Apartment: {name}"
   - Room selected → shows "Room: {name}"
   - Guest selected → shows "Guest: {name}"

2. Test tap callback is invoked when breadcrumb is tapped

### Property-Based Tests

None required for this feature as it's primarily UI layout changes.

### Integration Tests

1. Test drawer opens when menu button is tapped on small screens
2. Test drawer closes after selecting an entity folder
3. Test breadcrumb updates after selecting an entity
4. Test document list updates after selecting an entity from drawer
5. Test drawer can be dismissed by tapping outside
6. Test layout switches correctly when screen size changes

### Widget Tests

1. Test `DocumentManagerScreen` renders drawer on small screens
2. Test `DocumentManagerScreen` renders sidebar on wide screens
3. Test menu button appears in AppBar on small screens
4. Test menu button does not appear on wide screens
5. Test `BreadcrumbBar` appears on small screens when entity is selected
6. Test `BreadcrumbBar` does not appear on wide screens

## Implementation Notes

### Screen Size Breakpoint

Maintain the existing breakpoint of 800px:
```dart
final isWideScreen = size.width >= 800;
```

### Drawer Width

Set drawer width to 85% of screen width with a maximum of 300px:
```dart
width: min(size.width * 0.85, 300)
```

### Drawer Behavior

- Auto-close after entity selection for better mobile UX
- Support swipe-to-close gesture (built into Flutter's Drawer)
- Dim background with scrim (built into Flutter's Drawer)

### Breadcrumb Styling

- Use subtle background color to distinguish from content
- Include icon indicating entity type (building for apartment, door for room, person for guest)
- Show dropdown icon to indicate tappability
- Truncate long entity names with ellipsis

### State Preservation

The `DocumentController` already maintains state, so selected entity persists across:
- Drawer open/close
- Screen rotation
- Window resize

## Accessibility Considerations

1. **Semantic Labels**: Add semantic labels to menu button and breadcrumb
2. **Screen Reader**: Ensure drawer announces when opened/closed
3. **Keyboard Navigation**: Drawer supports keyboard navigation by default
4. **Touch Targets**: Ensure breadcrumb has minimum 48x48 touch target

## Performance Considerations

1. **Widget Reuse**: The same `TreeNavigationWidget` instance is reused, no duplication
2. **Lazy Loading**: Drawer content only builds when opened
3. **Animation**: Use Flutter's optimized drawer animation
4. **State Updates**: Minimal rebuilds since controller already uses `AnimatedBuilder`
