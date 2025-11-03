# Platform-Specific Implementations Guide

This document details how the CPS Quote & Invoice application handles different platforms (Web, Desktop, and Mobile) and their specific implementations.

## Platform Detection

The application uses a sophisticated platform detection system through the `PlatformHelper` class:

### Core Platform Helper (`utils/platform_helper.dart`)
```dart
class PlatformHelper {
  static bool get isWeb => kIsWeb;
  static bool get isMobile => isAndroid || isIOS;
  static bool get isDesktop => isWindows || isMacOS || isLinux;
  // ... platform-specific getters
}
```

### Platform-Specific Implementations
- **IO Platforms** (`platform_helper_io.dart`): Handles desktop and mobile
- **Web Platform** (`platform_helper_web.dart`): Web-specific implementations

## Entry Points

### 1. Main Entry Points
- `main.dart`: Primary entry point for desktop/mobile
- `main_web.dart`: Web-specific entry point

Main initialization differences:
```dart
void main() async {
  // Register platform implementations
  if (kIsWeb) {
    WebWindowSizeRegistry.register();
  } else {
    PlatformHelperIO.register();
  }

  // Platform-specific window settings
  if (PlatformHelper.isDesktop) {
    setWindowTitle('CPS Quote & Invoice');
    setWindowMinSize(const Size(1024, 768));
  }

  if (PlatformHelper.isMobile) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
}
```

## File System Access

### 1. File Storage
Different implementations based on platform:

#### Web Platform
```dart
if (kIsWeb) {
  // Store as data URLs
  final base64String = base64Encode(imageBytes);
  final dataUrl = 'data:$mimeType;base64,$base64String';
  return dataUrl;
}
```

#### Desktop/Mobile Platforms
```dart
final appDir = await getApplicationDocumentsDirectory();
final imagesDir = Directory(path.join(appDir.path, 'images'));
final filePath = path.join(imagesDir.path, fileName);
await file.writeAsBytes(imageData);
return filePath;
```

### 2. File Picking

The `FilePickerService` implements platform-specific file picking:

#### Mobile (Android/iOS)
```dart
if (PlatformHelper.isMobile) {
  final ImagePicker picker = ImagePicker();
  final XFile? image = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: maxWidth.toDouble(),
    maxHeight: maxHeight.toDouble(),
    imageQuality: imageQuality,
  );
}
```

#### Desktop
```dart
final XTypeGroup typeGroup = XTypeGroup(
  label: 'Images',
  extensions: supportedImageExtensions,
);

final XFile? file = await openFile(
  acceptedTypeGroups: [typeGroup],
);
```

#### Web
```dart
if (kIsWeb) {
  final ImagePicker picker = ImagePicker();
  final XFile? image = await picker.pickImage(
    source: ImageSource.gallery,
    maxWidth: maxWidth.toDouble(),
    maxHeight: maxHeight.toDouble(),
    imageQuality: imageQuality,
  );
}
```

## Window Management

### 1. Desktop Window Management
Uses the `window_size` plugin for desktop platforms:
```dart
if (PlatformHelper.isDesktop) {
  setWindowTitle('CPS Quote & Invoice');
  setWindowMinSize(const Size(1024, 768));
  setWindowMaxSize(Size.infinite);
}
```

### 2. Web Window Management
Web-specific window handling through browser APIs:
```dart
// web_window_size.dart
void setWindowTitle(String title) {
  try {
    dynamic document = getDocumentObjectImpl();
    if (document != null) {
      document.title = title;
    }
  } catch (e) {
    // Handle errors
  }
}
```

## Storage Implementation

### 1. Local Storage
- **Web**: Uses browser's localStorage and IndexedDB
- **Mobile**: Uses app's local storage directory
- **Desktop**: Uses platform-specific app data directories

### 2. Image Storage
Platform-specific image storage strategies:

#### Web Platform
```dart
class WebImageStorageService {
  static Future<String> storeImage(List<int> imageBytes, String extension) async {
    if (kIsWeb) {
      final base64String = base64Encode(imageBytes);
      final mimeType = _getMimeType(extension);
      return 'data:$mimeType;base64,$base64String';
    }
  }
}
```

#### Desktop/Mobile Platforms
```dart
final appDir = await getApplicationDocumentsDirectory();
final imagesDir = Directory(path.join(appDir.path, 'images'));
if (!await imagesDir.exists()) {
  await imagesDir.create(recursive: true);
}
```

## UI Adaptations

### 1. Responsive Design
The application adapts its UI based on platform:

```dart
class ResponsiveLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (PlatformHelper.isMobile) {
      return MobileLayout();
    } else if (PlatformHelper.isDesktop) {
      return DesktopLayout();
    } else {
      return WebLayout();
    }
  }
}
```

### 2. Input Handling
Platform-specific input adaptations:
- Desktop: Keyboard shortcuts, mouse interactions
- Mobile: Touch gestures, virtual keyboard
- Web: Browser-specific inputs, keyboard events

## Feature Availability

### 1. Platform-Specific Features

| Feature          | Web | Desktop | Mobile |
|-----------------|-----|---------|---------|
| File System     | ❌   | ✅       | ✅       |
| Window Control  | ❌   | ✅       | ❌       |
| Local Storage   | ✅   | ✅       | ✅       |
| Native Sharing  | ❌   | ❌       | ✅       |
| Print Dialog    | ✅   | ✅       | ❌       |
| File Picking    | ✅   | ✅       | ✅       |

### 2. Feature Implementation Examples

#### Native Sharing (Mobile)
```dart
if (PlatformHelper.isMobile) {
  Share.share('Check out this quote', subject: 'Quote Share');
}
```

#### Print Handling
```dart
Future<void> printDocument() async {
  if (PlatformHelper.isWeb || PlatformHelper.isDesktop) {
    await Printing.layoutPdf(
      onLayout: generatePdf,
    );
  } else {
    // Mobile: Save PDF and open in viewer
    final output = await getTemporaryDirectory();
    final file = File('${output.path}/quote.pdf');
    await file.writeAsBytes(await generatePdf());
    OpenFile.open(file.path);
  }
}
```

## Development Guidelines

### 1. Platform Detection
- Always use `PlatformHelper` for platform checks
- Avoid direct platform-specific imports
- Handle unsupported features gracefully

### 2. Feature Implementation
```dart
Future<void> implementFeature() async {
  if (!PlatformHelper.supportsFeature()) {
    throw UnsupportedError('Feature not available on this platform');
  }
  
  if (PlatformHelper.isWeb) {
    await implementWebVersion();
  } else if (PlatformHelper.isMobile) {
    await implementMobileVersion();
  } else {
    await implementDesktopVersion();
  }
}
```

### 3. Error Handling
```dart
try {
  await platformSpecificOperation();
} catch (e) {
  if (e is UnsupportedError) {
    // Handle unsupported platform
    showUnsupportedFeatureDialog();
  } else {
    // Handle other errors
    handleError(e);
  }
}
```

## Testing

### 1. Platform-Specific Tests
```dart
testWidgets('feature works on web', (tester) async {
  tester.binding.platformDispatcher.platformBrightnessTestValue = 
      Brightness.light;
  // Test web-specific implementation
});

testWidgets('feature works on desktop', (tester) async {
  // Test desktop-specific implementation
});
```

### 2. Cross-Platform Compatibility
- Test on all supported platforms
- Verify fallback behaviors
- Check feature availability handling
- Validate responsive layouts

## Best Practices

1. **Platform Detection**
   - Use `PlatformHelper` consistently
   - Handle unsupported features gracefully
   - Provide feedback for unavailable features

2. **File System Access**
   - Use platform-appropriate storage
   - Handle permissions properly
   - Implement fallbacks when needed

3. **UI Implementation**
   - Design for all platforms
   - Test responsive layouts
   - Support platform conventions

4. **Feature Implementation**
   - Check platform support
   - Provide alternatives when possible
   - Document platform limitations

## Support and Maintenance

### 1. Platform Updates
- Monitor platform changes
- Update implementations
- Test new platform features

### 2. Debugging
- Use platform-specific tools
- Check platform compatibility
- Verify feature support

### 3. Documentation
- Document platform differences
- Update feature matrices
- Maintain implementation guides