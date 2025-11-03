# CPS Quote & Invoice App Widget Documentation

This document provides comprehensive documentation for the widgets used in the CPS Quote & Invoice application. Each section details the purpose, implementation, and usage of specific widget categories.

## Table of Contents

1. [Core Navigation Widgets](#core-navigation-widgets)
   - [App Drawer](#app-drawer-app_drawerdart)
   - [Navigation Components](#related-components)

2. [Form and Input Widgets](#form-and-input-widgets)
   - [CustomTextField](#customtextfield-custom_text_fielddart)
   - [ImageUploadWidget](#imageuploadwidget-image_upload_widgetdart)

3. [Status and Loading Widgets](#status-and-loading-widgets)
   - [LoadingIndicator](#loadingindicator-loading_indicatordart-custom_loading_indicatordart)
   - [LoadingOverlay](#loadingoverlay-loading_overlaydart)
   - [LoadingButton](#2-loadingbutton)
   - [ShimmerLoading](#3-shimmerloading)
   - [ListItemShimmer](#4-listitemshimmer)
   - [SupabaseStatusWidget](#supabasestatuswidget-supabase_status_widgetdart)

4. [Data Display Widgets](#data-display-widgets)
   - [ProductCard](#productcard-product_carddart)
   - [ResponsiveProductGrid](#responsiveproductgrid-responsive_product_griddart)

5. [Additional Utility Widgets](#additional-utility-widgets)
   - [NotificationBell](#notificationbell-notification_belldart)
   - [MonthlyCalendar](#monthlycalendar-monthly_calendardart)
   - [LazyImage](#lazyimage-lazy_imagedart)
   - [JohannesburgClock](#johannesburgclock-johannesburg_clockdart)
   - [ForgotPasswordDialog](#forgotpassworddialog-forgot_password_dialogdart)
   - [FilterWidgets](#filterwidgets-filter_widgetsdart)
   - [CustomSvgWidget](#customsvgwidget-custom_svg_widgetdart)
   - [ConfirmationDialog](#confirmationdialog-confirmation_dialogdart)

---

## Core Navigation Widgets

### App Drawer (`app_drawer.dart`)

The App Drawer is a core navigation component that provides the main menu structure for the application. It is implemented using several modular components for better organization and maintainability.

**Main Components:**
- `AppDrawer`: The main drawer widget that composes all navigation elements
- `DrawerMenuItem`: Individual menu items with icons and labels
- `DrawerHeader`: Custom header component showing app branding
- `DrawerSectionTitle`: Section headers to organize menu items
- `DrawerDivider`: Visual separator between sections
- `LogoutButton`: Dedicated logout functionality

**Features:**
- Dynamic menu items based on user permissions
- Current screen highlighting
- Responsive design adapting to different screen sizes
- About dialog with app information
- Organized sections for different app functionalities

**Code Structure:**
```dart
AppDrawer(
  currentUser: UserModel,  // Current authenticated user
  currentScreen: String,   // Currently active screen
)
```

**Navigation Sections:**
1. Main Navigation
   - Home
   - Quotes
   - Clients
   - Reports
   
2. Administrative
   - Admin Panel
   - User Management
   - Settings

3. User Section
   - Profile
   - Preferences
   - Logout

**Implementation Details:**
- Uses `DrawerMenuItem` for consistent styling across menu items
- Implements permission-based visibility of menu items
- Maintains state of current selection
- Provides smooth navigation transitions
- Includes user context and authentication state

### Related Components

#### DrawerMenuItem (`drawer_menu_item.dart`)
A reusable component for creating consistent menu items with:
- Icon
- Label
- Selection state
- Click handling
- Optional badge for notifications

#### DrawerHeader (`drawer_header.dart`)
Customized header component displaying:
- Company logo
- App title
- User information
- Visual styling consistent with app theme

#### DrawerSectionTitle (`drawer_section_title.dart`)
Section headers that:
- Organize menu items into logical groups
- Provide visual hierarchy
- Include collapsible sections when needed

#### DrawerDivider (`drawer_divider.dart`)
Custom divider component that:
- Creates visual separation between sections
- Maintains consistent styling
- Adapts to theme changes

#### LogoutButton (`logout_button.dart`)
Dedicated logout component that:
- Handles user session termination
- Shows confirmation dialog
- Provides visual feedback
- Manages state cleanup

**Usage Example:**
```dart
Scaffold(
  drawer: AppDrawer(
    currentUser: user,
    currentScreen: 'home',
  ),
  // ... rest of the scaffold
)
```

**Key Features:**
1. **Responsive Design**
   - Adapts to different screen sizes
   - Proper spacing and layout on all devices
   - Collapsible on mobile devices

2. **Theme Integration**
   - Follows app's theme settings
   - Supports dark/light mode
   - Consistent styling with main app

3. **Performance**
   - Efficient rebuilds
   - Lazy loading of sections
   - Minimal state management

4. **Accessibility**
   - Proper semantic labels
   - Keyboard navigation support
   - Screen reader compatibility

5. **State Management**
   - Clean integration with app's state
   - Proper handling of user permissions
   - Efficient updates on changes

The App Drawer and its components form the backbone of the application's navigation system, providing a consistent and intuitive way for users to move between different sections of the app while maintaining proper state management and user context.

## Form and Input Widgets

### CustomTextField (`custom_text_field.dart`)

A highly customizable text input widget that provides consistent styling and behavior across the application.

**Key Features:**
- Customizable styling for login and regular forms
- Built-in validation support
- Support for various input types
- Optional prefix and suffix icons
- Consistent theming with app design
- Responsive to form states (error, focus, disabled)

**Usage Example:**
```dart
CustomTextField(
  label: "Email Address",
  hint: "Enter your email",
  controller: emailController,
  keyboardType: TextInputType.emailAddress,
  validator: (value) => validateEmail(value),
  prefixIcon: Icons.email,
  useLoginStyle: true,
)
```

**Properties:**
```dart
final String label;                    // Field label
final String? hint;                    // Placeholder text
final TextEditingController controller;// Text controller
final bool obscureText;               // For password fields
final TextInputType keyboardType;     // Keyboard type
final String? Function(String?)? validator; // Validation function
final List<TextInputFormatter>? inputFormatters; // Input formatting
final int? maxLines;                  // Maximum lines
final int? maxLength;                 // Maximum length
final Widget? suffixIcon;             // Suffix icon
final bool readOnly;                  // Read-only state
final VoidCallback? onTap;            // Tap callback
final Function(String)? onChanged;    // Change callback
final bool useLoginStyle;             // Login styling flag
final IconData? prefixIcon;           // Prefix icon
```

### ImageUploadWidget (`image_upload_widget.dart`)

A comprehensive widget for handling image uploads from various sources including local storage, gallery, and URLs.

**Key Features:**
- Support for multiple image selection
- File size validation
- Platform-specific picker implementations (mobile/desktop)
- Image preview thumbnails
- URL-based image addition
- Image archival and deletion
- Progress indication
- Error handling and user feedback

**Usage Example:**
```dart
ImageUploadWidget(
  initialImages: existingImages,
  onImagesChanged: (images) => handleImagesChanged(images),
  onImagesArchived: (archived) => handleArchivedImages(archived),
  maxImages: 5,
  maxSizeInMB: 10,
  allowMultiple: true,
  showUrlInput: true,
)
```

**Properties:**
```dart
final List<String> initialImages;     // Initial image list
final Function(List<String>) onImagesChanged; // Change callback
final Function(List<String>) onImagesArchived; // Archive callback
final int maxImages;                  // Maximum images
final int maxSizeInMB;               // Maximum file size
final bool allowMultiple;            // Multiple selection
final bool showUrlInput;             // URL input option
```

**Features:**
1. **Image Selection**
   - Local file picker
   - Gallery picker on mobile
   - URL-based addition
   - Multiple file selection

2. **Validation**
   - File size checks
   - File type validation
   - Maximum image limit

3. **Preview**
   - Thumbnail generation
   - Grid layout
   - Remove option
   - Archive functionality

4. **Platform Adaptation**
   - Desktop-specific behavior
   - Mobile-specific behavior
   - Web compatibility

5. **Error Handling**
   - User feedback
   - Error messages
   - Loading states

These form and input widgets provide a consistent and user-friendly interface for data entry while maintaining proper validation and error handling throughout the application.

## Status and Loading Widgets

### LoadingIndicator (`loading_indicator.dart`, `custom_loading_indicator.dart`)

A set of loading indicators that provide visual feedback during asynchronous operations. The implementation uses a customizable animation with the `loading_animation_widget` package.

**Key Features:**
- Customizable size and color
- Optional message display
- Centered layout
- Smooth animations
- Consistent styling

**Usage Example:**
```dart
LoadingIndicator(
  message: "Loading data...",
  size: 50.0,
  color: AppConstants.orangeColor,
)
```

### LoadingOverlay (`loading_overlay.dart`)

A comprehensive set of loading and status indication widgets that includes several specialized components:

#### 1. LoadingOverlay
A full-screen overlay that shows a loading spinner with an optional message.

**Features:**
- Semi-transparent background
- Centered loading spinner
- Optional message
- Customizable colors
- Stack-based implementation

**Usage:**
```dart
LoadingOverlay(
  isLoading: true,
  message: "Processing...",
  child: YourWidget(),
  backgroundColor: Colors.black,
  spinnerColor: Colors.blue,
)
```

#### 2. LoadingButton
A button that shows a loading state while processing an action.

**Features:**
- Built-in loading state
- Icon support
- Customizable styling
- Disabled state handling
- Size customization

**Usage:**
```dart
LoadingButton(
  text: "Save Changes",
  isLoading: isSaving,
  onPressed: handleSave,
  icon: Icons.save,
  backgroundColor: Colors.blue,
  textColor: Colors.white,
)
```

#### 3. ShimmerLoading
A shimmer effect loading placeholder for content that's being loaded.

**Features:**
- Animated gradient effect
- Customizable dimensions
- Configurable border radius
- Smooth animations
- Performance optimized

**Usage:**
```dart
ShimmerLoading(
  width: 200,
  height: 100,
  borderRadius: BorderRadius.circular(8),
)
```

#### 4. ListItemShimmer
A specialized shimmer loading effect for list items.

**Features:**
- Realistic list item layout
- Avatar placeholder
- Text line placeholders
- Responsive width
- Consistent padding

**Usage:**
```dart
ListView.builder(
  itemCount: 5,
  itemBuilder: (context, index) => const ListItemShimmer(),
)
```

### SupabaseStatusWidget (`supabase_status_widget.dart`)

A widget for monitoring and managing Supabase database connection and table status.

**Key Features:**
- Real-time status monitoring
- Table existence checks
- Setup script execution
- Error handling
- Responsive layout

**Implementation Details:**
```dart
SupabaseStatusWidget(
  onSetupComplete: () => handleSetupComplete(),
)
```

**Features:**
1. **Status Monitoring**
   - Real-time table status checks
   - Connection state monitoring
   - Error reporting
   - Setup validation

2. **Database Management**
   - Table creation
   - Schema verification
   - Data migration
   - Error recovery

3. **User Interface**
   - Status indicators
   - Action buttons
   - Error messages
   - Progress feedback

4. **Responsive Design**
   - Desktop/tablet layout
   - Mobile layout
   - Adaptive controls
   - Flexible sizing

These status and loading widgets provide essential visual feedback throughout the application, ensuring users are always aware of ongoing operations and system status. They maintain consistency in design while offering flexibility for different use cases and contexts.

## Data Display Widgets

### ProductCard (`product_card.dart`)

A visually rich card component for displaying product information with a consistent and modern design.

**Key Features:**
- Responsive image display with lazy loading
- Structured product information layout
- Interactive touch/click behavior
- Optional action buttons
- Consistent styling and animations
- Error state handling with placeholder
- Customizable dimensions

**Usage Example:**
```dart
ProductCard(
  product: itemModel,
  onTap: () => handleProductSelect(itemModel),
  onEdit: () => handleEdit(itemModel),
  onDelete: () => handleDelete(itemModel),
  showActions: true,
  width: 300.0,
  height: 320.0,
)
```

**Properties:**
```dart
final ItemModel product;           // Product data model
final VoidCallback onTap;         // Tap handler
final VoidCallback? onEdit;       // Edit action handler
final VoidCallback? onDelete;     // Delete action handler
final bool showActions;           // Show/hide action buttons
final double width;              // Card width
final double height;             // Card height
```

**Visual Components:**
1. **Product Image**
   - Lazy-loaded image display
   - Fallback placeholder
   - Rounded corners
   - Proper error handling

2. **Product Details**
   - Product name (2 lines max)
   - Supplier information
   - Product code
   - Formatted price

3. **Action Buttons**
   - Edit button (optional)
   - Delete button (optional)
   - Tooltip support
   - Visual feedback

### ResponsiveProductGrid (`responsive_product_grid.dart`)

A responsive grid layout system that automatically adjusts to display products in an optimal layout based on screen size.

**Key Features:**
- Automatic column calculation
- Consistent card sizing
- Responsive spacing
- Loading state handling
- Empty state messaging
- Action handling delegation
- Centered layout with padding

**Usage Example:**
```dart
ResponsiveProductGrid(
  products: productsList,
  onProductTap: (product) => handleProductSelect(product),
  onProductEdit: (product) => handleEdit(product),
  onProductDelete: (product) => handleDelete(product),
  showActions: true,
  isLoading: false,
  emptyMessage: "No products available",
)
```

**Properties:**
```dart
final List<ItemModel> products;            // Product list
final Function(ItemModel) onProductTap;    // Selection handler
final Function(ItemModel)? onProductEdit;  // Edit handler
final Function(ItemModel)? onProductDelete;// Delete handler
final bool showActions;                    // Show actions
final bool isLoading;                     // Loading state
final String emptyMessage;                // Empty state message
```

**Features:**
1. **Responsive Layout**
   - Dynamic column count
   - Automatic width calculation
   - Consistent card sizing
   - Optimal spacing

2. **State Handling**
   - Loading indicator
   - Empty state message
   - Error handling
   - Smooth transitions

3. **Grid Configuration**
   - Fixed card aspect ratio
   - Configurable spacing
   - Centered alignment
   - Padding adjustments

4. **Interaction Handling**
   - Product selection
   - Edit actions
   - Delete actions
   - Visual feedback

These data display widgets provide a consistent and visually appealing way to present product information while maintaining responsiveness and user interaction capabilities. The combination of ProductCard and ResponsiveProductGrid ensures optimal display across different screen sizes while providing a rich set of features for product management.

## Additional Utility Widgets

### NotificationBell (`notification_bell.dart`)

A comprehensive notification system that includes both the notification bell indicator and a dropdown menu for displaying notifications.

**Components:**
1. **NotificationBell**
   - Unread count badge
   - Click handling
   - Visual feedback
   - Automatic count management

2. **NotificationDropdown**
   - List of notifications
   - Read/unread status
   - Mark as read functionality
   - "Mark all as read" capability
   - Loading states

**Usage Example:**
```dart
NotificationBell(
  onPressed: () => showNotificationDropdown(),
)
```

### MonthlyCalendar (`monthly_calendar.dart`)

A flexible calendar widget for displaying and selecting dates in a monthly view.

**Key Features:**
- Month navigation
- Date selection
- Today highlighting
- Interactive/non-interactive modes
- Customizable styling
- Responsive layout

**Usage Example:**
```dart
MonthlyCalendar(
  isInteractive: true,
  onDateSelected: (date) => handleDateSelection(date),
  initialDate: DateTime.now(),
  textColor: Colors.white,
  showBackground: true,
  width: 300,
)
```

**Properties:**
```dart
final bool isInteractive;          // Enable/disable interaction
final Function(DateTime)? onDateSelected; // Selection callback
final DateTime? initialDate;       // Starting date
final Color? textColor;           // Text color
final bool showBackground;        // Show/hide background
final double? width;             // Calendar width
```

### LazyImage (`lazy_image.dart`)

An optimized image loading widget that handles lazy loading and error states.

**Key Features:**
- Progressive loading
- Error handling
- Placeholder support
- Memory optimization
- Loading states

**Usage Example:**
```dart
LazyImage(
  imageUrl: imageUrl,
  fit: BoxFit.cover,
  width: double.infinity,
  height: double.infinity,
  borderRadius: BorderRadius.circular(12),
  errorWidget: ErrorPlaceholder(),
)
```

### JohannesburgClock (`johannesburg_clock.dart`)

A specialized clock widget displaying the current time in Johannesburg.

**Key Features:**
- Real-time updates
- Time zone handling
- Customizable format
- Automatic updates

**Usage Example:**
```dart
JohannesburgClock(
  showSeconds: true,
  format24Hour: true,
)
```

### ForgotPasswordDialog (`forgot_password_dialog.dart`)

A dialog widget for handling password reset requests.

**Key Features:**
- Email input validation
- Reset request handling
- Error feedback
- Success confirmation
- Loading states

### FilterWidgets (`filter_widgets.dart`)

A collection of widgets for implementing data filtering functionality.

**Components:**
1. **FilterBar**
   - Search input
   - Filter options
   - Sort controls
   - Clear filters

2. **FilterChips**
   - Active filters display
   - Remove filter capability
   - Visual feedback

3. **SortControls**
   - Sort direction
   - Sort field selection
   - Visual indicators

**Usage Example:**
```dart
FilterBar(
  onSearch: handleSearch,
  onFilter: applyFilters,
  onSort: handleSort,
  activeFilters: currentFilters,
)
```

### CustomSvgWidget (`custom_svg_widget.dart`)

A wrapper widget for rendering SVG assets with additional functionality.

**Key Features:**
- SVG rendering
- Size management
- Color overrides
- Error handling
- Caching

**Usage Example:**
```dart
CustomSvgWidget(
  assetName: 'assets/icons/logo.svg',
  width: 100,
  height: 100,
  color: Colors.white,
)
```

### ConfirmationDialog (`confirmation_dialog.dart`)

A reusable dialog widget for user confirmations and destructive actions.

**Key Features:**
- Consistent styling for confirmation dialogs
- Special styling for dangerous actions
- Custom icon support
- Flexible message content
- Customizable button text
- Static helper methods for common use cases

**Usage Example:**
```dart
// Using a static helper method
bool confirmed = await ConfirmationDialog.showDeleteConfirmation(
  context,
  itemName: "Product",
  additionalMessage: "This will permanently delete the product.",
);

// Direct usage
showDialog(
  context: context,
  builder: (context) => ConfirmationDialog(
    title: "Delete Product",
    message: "Are you sure you want to delete this product?",
    confirmText: "Delete",
    cancelText: "Cancel",
    isDangerous: true,
    icon: Icons.delete_forever,
    onConfirm: () => handleDelete(),
  ),
);
```

**Properties:**
```dart
final String title;              // Dialog title
final String message;           // Dialog message
final String confirmText;       // Confirm button text
final String cancelText;        // Cancel button text
final VoidCallback onConfirm;   // Confirm action handler
final VoidCallback? onCancel;   // Cancel action handler
final bool isDangerous;         // Dangerous action flag
final IconData? icon;           // Optional icon
```

**Static Helper Methods:**
1. **showDeleteConfirmation**
   - Specialized for delete operations
   - Includes item name
   - Optional additional message
   - Red styling for danger

2. **showLogoutConfirmation**
   - Specialized for logout operations
   - Standard logout message
   - Includes logout icon

3. **showDiscardChangesConfirmation**
   - For unsaved changes warnings
   - Warning icon
   - Clear action description

**Visual Features:**
- Semi-transparent background
- Rounded corners
- Contextual icon display
- Color-coded buttons
- Responsive layout
- Proper spacing and padding
- Custom border styling
- Clear visual hierarchy

---

## Summary

The CPS Quote & Invoice application's widget system is built on several key principles:

1. **Consistency**: All widgets follow a consistent design language and behavior pattern, making the application feel cohesive and professional.

2. **Reusability**: Widgets are designed to be modular and reusable, with clear interfaces and documented usage patterns.

3. **Responsiveness**: The application adapts seamlessly to different screen sizes and orientations through responsive design principles.

4. **User Experience**: Focus on providing clear feedback, smooth animations, and intuitive interactions throughout the application.

### Base Scaffolds (`base_scaffold.dart`)

The application provides two foundational scaffold implementations that ensure consistent layout and navigation throughout the app:

#### BaseScaffold

A standard scaffold implementation that includes the app drawer and consistent styling.

**Key Features:**
- Integrated app drawer
- Consistent header styling
- Loading state management
- User context handling
- Flexible customization

**Usage Example:**
```dart
BaseScaffold(
  title: "Dashboard",
  body: YourPageContent(),
  actions: [/* App bar actions */],
  currentScreen: 'dashboard',
  backgroundColor: Colors.black,
  elevation: 2.0,
)
```

**Properties:**
```dart
final String title;                    // Page title
final Widget body;                    // Main content
final List<Widget>? actions;          // App bar actions
final Widget? floatingActionButton;   // FAB
final PreferredSizeWidget? bottom;    // Bottom widget
final String currentScreen;           // Current screen identifier
final bool automaticallyImplyLeading; // Show back button
final Color? backgroundColor;         // App bar color
final double? elevation;              // App bar elevation
```

#### GlobalBaseScaffold

An enhanced scaffold that uses a global key to allow drawer access from anywhere in the app.

**Key Features:**
- Global drawer access
- Consistent styling
- User state management
- Loading handling
- Flexible configuration

**Usage Example:**
```dart
GlobalBaseScaffold(
  title: "Settings",
  body: SettingsContent(),
  currentScreen: 'settings',
  automaticallyImplyLeading: false,
)
```

**Implementation Details:**
1. **State Management**
   - User context loading
   - Loading state indication
   - Proper state cleanup
   - Mounted checks

2. **Navigation**
   - Global drawer access
   - Consistent back button behavior
   - Screen identification
   - Action handling

3. **Styling**
   - Consistent app bar styling
   - Configurable appearance
   - Proper elevation handling
   - Flexible layout

### Drawer Buttons (`drawer_button.dart`)

The application provides two specialized drawer button implementations for different use cases:

#### GlobalDrawerButton

A standard drawer button that can be used anywhere in the app to open the navigation drawer.

**Key Features:**
- Customizable color
- Adjustable size
- Configurable padding
- Global scaffold key integration
- Fallback mechanism

**Usage Example:**
```dart
GlobalDrawerButton(
  color: Colors.white,
  size: 24.0,
  padding: EdgeInsets.all(8.0),
)
```

**Properties:**
```dart
final Color? color;                    // Button color
final double size;                    // Icon size
final EdgeInsetsGeometry padding;     // Button padding
```

#### FloatingDrawerButton

A floating action button style drawer toggle that can be positioned anywhere on the screen.

**Key Features:**
- Fixed design language
- Custom positioning
- Shadow effects
- Ink response
- Consistent styling

**Usage Example:**
```dart
FloatingDrawerButton(
  size: 56.0,
  margin: EdgeInsets.all(16.0),
)
```

**Properties:**
```dart
final double size;                    // Button size
final EdgeInsetsGeometry margin;      // Button margin
```

**Implementation Details:**
1. **Global State Access**
   - Uses global scaffold key
   - Fallback to context-based access
   - Proper error handling

2. **Visual Design**
   - Consistent branding colors
   - Material design principles
   - Proper touch targets
   - Visual feedback

3. **Positioning**
   - Flexible placement
   - Proper margins
   - Screen edge awareness

### Widget Categories

1. **Core Navigation**
   - Provides the structural foundation for app navigation
   - Implements consistent navigation patterns
   - Handles user permissions and access control

2. **Form and Input**
   - Manages user data entry
   - Implements validation and error handling
   - Provides consistent styling and behavior

3. **Status and Loading**
   - Gives clear feedback about system state
   - Implements various loading patterns
   - Handles error states and recovery

4. **Data Display**
   - Presents information in a clear, organized manner
   - Implements responsive layouts
   - Provides rich interaction capabilities

### Best Practices

When working with these widgets:

1. **Consistency**
   - Use the predefined widgets instead of creating new ones
   - Follow the established styling patterns
   - Maintain consistent behavior across similar widgets

2. **Performance**
   - Use lazy loading where appropriate
   - Implement proper state management
   - Follow Flutter's performance guidelines

3. **Accessibility**
   - Maintain proper contrast ratios
   - Include meaningful labels and descriptions
   - Support keyboard navigation

4. **Error Handling**
   - Implement proper error states
   - Provide clear error messages
   - Include recovery mechanisms

### Future Considerations

1. **Widget Testing**
   - Implement comprehensive widget tests
   - Include visual regression testing
   - Document test coverage requirements

2. **Documentation**
   - Keep documentation up to date
   - Include usage examples
   - Document any breaking changes

3. **Maintenance**
   - Regular performance reviews
   - Periodic style updates
   - Technical debt management

By following these guidelines and utilizing the documented widgets appropriately, developers can maintain consistency and quality throughout the application while ensuring a positive user experience.