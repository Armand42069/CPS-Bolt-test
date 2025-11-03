# Offline Capabilities Documentation

This document details the offline capabilities and data synchronization features of the CPS Quote & Invoice application.

## Overview

The application is designed to work seamlessly in both online and offline modes, ensuring business continuity even when internet connectivity is unavailable. This is achieved through a sophisticated architecture that includes local storage, caching, and data synchronization mechanisms.

## Core Components

### 1. Storage Provider System

The application uses a flexible storage provider system that abstracts the data storage layer:

#### StorageProvider Interface (`services/storage/storage_provider.dart`)
```dart
abstract class StorageProvider {
  Future<void> initialize();
  Future<Map<String, dynamic>> insert(String table, Map<String, dynamic> data);
  Future<List<Map<String, dynamic>>> select(String table, {
    Map<String, dynamic>? equalTo,
    String? orderBy,
    bool descending = false,
    int? limit,
    int? offset,
  });
  // ... other operations
}
```

#### Implementations:
- **SupabaseStorageProvider**: Handles cloud storage operations
- **LocalStorageProvider**: Manages offline storage and caching

### 2. Cache Management

The `CacheService` (`services/cache_service.dart`) provides:

- In-memory caching for frequently accessed data
- Cache invalidation strategies
- Performance optimization
- Data persistence between sessions
- TTL (Time-To-Live) management

### 3. Data Synchronization

#### RealtimeManager (`services/realtime_manager.dart`)
Handles real-time data synchronization with features:
- WebSocket connection management
- Event handling and propagation
- Connection state monitoring
- Automatic reconnection
- Data consistency checks

#### Offline Queue System
```dart
// Example of queued operation handling
class SyncQueue {
  Future<void> queueOperation(Operation operation) async {
    await _storageProvider.insert('sync_queue', {
      'operation': operation.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
      'status': 'pending'
    });
  }
  
  Future<void> processPendingOperations() async {
    final pending = await _storageProvider.select(
      'sync_queue',
      equalTo: {'status': 'pending'},
      orderBy: 'timestamp'
    );
    
    for (final operation in pending) {
      await _processOperation(operation);
    }
  }
}
```

### 4. File Management

#### Local File Storage
The application handles file storage differently based on platform:

```dart
if (kIsWeb) {
  // Store as data URL for web platform
  return WebImageStorageService.storeImage(imageData, extension);
} else {
  // Save to local filesystem for desktop/mobile
  final appDir = await getApplicationDocumentsDirectory();
  final imagesDir = Directory(path.join(appDir.path, 'images'));
  // ... file operations
}
```

#### Image Handling
- Efficient image caching
- Local storage of images
- Lazy loading implementation
- Automatic synchronization when online

## Offline Features

### 1. Quote Management
- Create and edit quotes offline
- Local storage of draft quotes
- Automatic synchronization when connection is restored
- Conflict resolution for simultaneous edits

### 2. Client Data
- Full client information available offline
- Local updates and additions
- Queued synchronization of changes
- Conflict resolution strategies

### 3. Product/Item Catalog
- Complete product catalog available offline
- Local cache of product images
- Price and inventory updates queued
- Regular catalog synchronization

### 4. User Sessions
- Persistent login sessions
- Offline authentication
- Session state management
- Secure credential storage

## Implementation Details

### 1. Data Flow
```dart
// Example of data flow with offline support
Future<T> performOperation<T>(Operation operation) async {
  try {
    // Try online operation first
    return await onlineOperation(operation);
  } catch (e) {
    if (isConnectionError(e)) {
      // Fall back to offline operation
      final result = await offlineOperation(operation);
      // Queue for sync
      await syncQueue.queueOperation(operation);
      return result;
    }
    rethrow;
  }
}
```

### 2. Synchronization Process
```dart
// Sync process when connection is restored
Future<void> synchronize() async {
  // Process queued operations
  final pending = await syncQueue.getPendingOperations();
  
  for (final operation in pending) {
    try {
      await processOperation(operation);
      await syncQueue.markCompleted(operation.id);
    } catch (e) {
      await syncQueue.markFailed(operation.id, error: e.toString());
    }
  }
}
```

### 3. Conflict Resolution
The application implements a robust conflict resolution strategy:

- Timestamp-based versioning
- Last-write-wins for simple conflicts
- Manual resolution for complex conflicts
- Preservation of all versions
- Audit trail maintenance

## Error Handling

### 1. Network Errors
```dart
try {
  await networkOperation();
} catch (e) {
  if (isNetworkError(e)) {
    // Switch to offline mode
    await enableOfflineMode();
    // Notify user
    showOfflineModeNotification();
  }
}
```

### 2. Storage Errors
```dart
try {
  await storageOperation();
} catch (e) {
  if (isStorageError(e)) {
    // Try alternative storage
    await fallbackStorage.store();
    // Log for sync
    await syncQueue.add();
  }
}
```

## Best Practices

### 1. Data Management
- Prioritize critical data for offline storage
- Implement data purging strategies
- Monitor storage usage
- Regular sync checks

### 2. User Experience
- Clear offline mode indicators
- Transparent sync status
- Automatic handling of connection changes
- Minimal user intervention needed

### 3. Performance
- Efficient data caching
- Optimized storage patterns
- Background synchronization
- Resource usage monitoring

## Testing

### 1. Offline Mode Testing
```dart
void testOfflineCapabilities() {
  test('should work offline', () async {
    // Simulate offline mode
    await networkSimulator.goOffline();
    
    // Perform operations
    final result = await performOperation();
    
    // Verify local storage
    expect(await localStorage.getData(), contains(result));
    
    // Restore connection and verify sync
    await networkSimulator.goOnline();
    await syncComplete;
    expect(await cloudStorage.getData(), contains(result));
  });
}
```

### 2. Sync Testing
- Verify data consistency
- Test conflict resolution
- Check queue processing
- Validate error handling

## Monitoring and Maintenance

### 1. Sync Status
- Monitor sync queue length
- Track failed operations
- Measure sync success rate
- Log sync conflicts

### 2. Storage Usage
- Track local storage usage
- Monitor cache size
- Implement cleanup policies
- Handle storage limits

## Future Considerations

1. **Enhanced Offline Support**
   - Expanded offline capabilities
   - Improved conflict resolution
   - Better compression algorithms
   - Smarter caching strategies

2. **Performance Optimization**
   - Reduced memory usage
   - Faster sync operations
   - Optimized storage usage
   - Better battery efficiency

3. **User Experience**
   - Improved offline indicators
   - Better progress feedback
   - Simplified conflict resolution
   - Enhanced error recovery

## Support and Troubleshooting

### Common Issues
1. Sync failures
2. Storage limitations
3. Conflict resolution
4. Connection handling

### Resolution Steps
1. Check connection status
2. Verify local storage
3. Review sync queue
4. Check error logs
5. Attempt manual sync

## Conclusion

The offline capabilities of the CPS Quote & Invoice application ensure business continuity and data integrity even in challenging connectivity conditions. Regular monitoring and maintenance of these systems is essential for optimal performance.