import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';

/// Service for managing storage configuration
class StorageConfigService {
  static const String _keyStorageProvider = 'storage_provider';
  static const String _keyUseLocalFallback = 'use_local_fallback';
  static const String _keyAutoSync = 'auto_sync';
  static const String _keySyncInterval = 'sync_interval_minutes';
  static const String _keyMaxCacheSize = 'max_cache_size_mb';
  static const String _keyMaxFileSize = 'max_file_size_mb';
  static const String _keyImageQuality = 'image_quality';
  static const String _keyLastSyncTime = 'last_sync_time';

  SharedPreferences? _prefs;

  /// Initialize the service
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      Logger.info('Storage config service initialized');
    } catch (e) {
      Logger.error('Failed to initialize storage config service: $e');
    }
  }

  /// Get preferred storage provider
  Future<String> getStorageProvider() async {
    await _ensureInitialized();
    return _prefs?.getString(_keyStorageProvider) ?? 'supabase';
  }

  /// Set preferred storage provider
  Future<void> setStorageProvider(String provider) async {
    await _ensureInitialized();
    await _prefs?.setString(_keyStorageProvider, provider);
    Logger.info('Storage provider set to: $provider');
  }

  /// Get use local fallback setting
  Future<bool> getUseLocalFallback() async {
    await _ensureInitialized();
    return _prefs?.getBool(_keyUseLocalFallback) ?? true;
  }

  /// Set use local fallback setting
  Future<void> setUseLocalFallback(bool value) async {
    await _ensureInitialized();
    await _prefs?.setBool(_keyUseLocalFallback, value);
    Logger.info('Use local fallback set to: $value');
  }

  /// Get auto sync setting
  Future<bool> getAutoSync() async {
    await _ensureInitialized();
    return _prefs?.getBool(_keyAutoSync) ?? true;
  }

  /// Set auto sync setting
  Future<void> setAutoSync(bool value) async {
    await _ensureInitialized();
    await _prefs?.setBool(_keyAutoSync, value);
    Logger.info('Auto sync set to: $value');
  }

  /// Get sync interval in minutes
  Future<int> getSyncInterval() async {
    await _ensureInitialized();
    return _prefs?.getInt(_keySyncInterval) ?? 15;
  }

  /// Set sync interval in minutes
  Future<void> setSyncInterval(int minutes) async {
    await _ensureInitialized();
    await _prefs?.setInt(_keySyncInterval, minutes);
    Logger.info('Sync interval set to: $minutes minutes');
  }

  /// Get max cache size in MB
  Future<int> getMaxCacheSize() async {
    await _ensureInitialized();
    return _prefs?.getInt(_keyMaxCacheSize) ?? 50;
  }

  /// Set max cache size in MB
  Future<void> setMaxCacheSize(int sizeMB) async {
    await _ensureInitialized();
    await _prefs?.setInt(_keyMaxCacheSize, sizeMB);
    Logger.info('Max cache size set to: $sizeMB MB');
  }

  /// Get max file size in MB
  Future<int> getMaxFileSize() async {
    await _ensureInitialized();
    return _prefs?.getInt(_keyMaxFileSize) ?? 10;
  }

  /// Set max file size in MB
  Future<void> setMaxFileSize(int sizeMB) async {
    await _ensureInitialized();
    await _prefs?.setInt(_keyMaxFileSize, sizeMB);
    Logger.info('Max file size set to: $sizeMB MB');
  }

  /// Get image quality (0-100)
  Future<int> getImageQuality() async {
    await _ensureInitialized();
    return _prefs?.getInt(_keyImageQuality) ?? 85;
  }

  /// Set image quality (0-100)
  Future<void> setImageQuality(int quality) async {
    await _ensureInitialized();
    if (quality < 0 || quality > 100) {
      throw ArgumentError('Image quality must be between 0 and 100');
    }
    await _prefs?.setInt(_keyImageQuality, quality);
    Logger.info('Image quality set to: $quality');
  }

  /// Get last sync time
  Future<DateTime?> getLastSyncTime() async {
    await _ensureInitialized();
    final timestamp = _prefs?.getString(_keyLastSyncTime);
    if (timestamp == null) return null;
    
    try {
      return DateTime.parse(timestamp);
    } catch (e) {
      Logger.error('Error parsing last sync time: $e');
      return null;
    }
  }

  /// Set last sync time
  Future<void> setLastSyncTime(DateTime time) async {
    await _ensureInitialized();
    await _prefs?.setString(_keyLastSyncTime, time.toIso8601String());
    Logger.debug('Last sync time updated');
  }

  /// Check if sync is needed based on interval
  Future<bool> isSyncNeeded() async {
    final lastSync = await getLastSyncTime();
    if (lastSync == null) return true;
    
    final interval = await getSyncInterval();
    final nextSync = lastSync.add(Duration(minutes: interval));
    
    return DateTime.now().isAfter(nextSync);
  }

  /// Get all configuration as map
  Future<Map<String, dynamic>> getAllConfig() async {
    await _ensureInitialized();
    
    return {
      'storage_provider': await getStorageProvider(),
      'use_local_fallback': await getUseLocalFallback(),
      'auto_sync': await getAutoSync(),
      'sync_interval_minutes': await getSyncInterval(),
      'max_cache_size_mb': await getMaxCacheSize(),
      'max_file_size_mb': await getMaxFileSize(),
      'image_quality': await getImageQuality(),
      'last_sync_time': await getLastSyncTime(),
    };
  }

  /// Reset all configuration to defaults
  Future<void> resetToDefaults() async {
    await _ensureInitialized();
    
    await setStorageProvider('supabase');
    await setUseLocalFallback(true);
    await setAutoSync(true);
    await setSyncInterval(15);
    await setMaxCacheSize(50);
    await setMaxFileSize(10);
    await setImageQuality(85);
    
    Logger.info('Storage configuration reset to defaults');
  }

  /// Clear all configuration
  Future<void> clearAll() async {
    await _ensureInitialized();
    
    await _prefs?.remove(_keyStorageProvider);
    await _prefs?.remove(_keyUseLocalFallback);
    await _prefs?.remove(_keyAutoSync);
    await _prefs?.remove(_keySyncInterval);
    await _prefs?.remove(_keyMaxCacheSize);
    await _prefs?.remove(_keyMaxFileSize);
    await _prefs?.remove(_keyImageQuality);
    await _prefs?.remove(_keyLastSyncTime);
    
    Logger.info('Storage configuration cleared');
  }

  /// Ensure service is initialized
  Future<void> _ensureInitialized() async {
    if (_prefs == null) {
      await initialize();
    }
  }

  /// Export configuration as JSON
  Future<Map<String, dynamic>> exportConfig() async {
    return await getAllConfig();
  }

  /// Import configuration from JSON
  Future<void> importConfig(Map<String, dynamic> config) async {
    await _ensureInitialized();
    
    if (config.containsKey('storage_provider')) {
      await setStorageProvider(config['storage_provider']);
    }
    if (config.containsKey('use_local_fallback')) {
      await setUseLocalFallback(config['use_local_fallback']);
    }
    if (config.containsKey('auto_sync')) {
      await setAutoSync(config['auto_sync']);
    }
    if (config.containsKey('sync_interval_minutes')) {
      await setSyncInterval(config['sync_interval_minutes']);
    }
    if (config.containsKey('max_cache_size_mb')) {
      await setMaxCacheSize(config['max_cache_size_mb']);
    }
    if (config.containsKey('max_file_size_mb')) {
      await setMaxFileSize(config['max_file_size_mb']);
    }
    if (config.containsKey('image_quality')) {
      await setImageQuality(config['image_quality']);
    }
    
    Logger.info('Storage configuration imported');
  }

  /// Validate configuration
  Future<List<String>> validateConfig() async {
    final errors = <String>[];
    
    final provider = await getStorageProvider();
    if (provider != 'supabase' && provider != 'local') {
      errors.add('Invalid storage provider: $provider');
    }
    
    final syncInterval = await getSyncInterval();
    if (syncInterval < 1 || syncInterval > 1440) {
      errors.add('Sync interval must be between 1 and 1440 minutes');
    }
    
    final cacheSize = await getMaxCacheSize();
    if (cacheSize < 1 || cacheSize > 1000) {
      errors.add('Max cache size must be between 1 and 1000 MB');
    }
    
    final fileSize = await getMaxFileSize();
    if (fileSize < 1 || fileSize > 100) {
      errors.add('Max file size must be between 1 and 100 MB');
    }
    
    final quality = await getImageQuality();
    if (quality < 0 || quality > 100) {
      errors.add('Image quality must be between 0 and 100');
    }
    
    return errors;
  }

  /// Get configuration summary
  Future<String> getConfigSummary() async {
    final config = await getAllConfig();
    
    return '''
Storage Configuration:
- Provider: ${config['storage_provider']}
- Local Fallback: ${config['use_local_fallback']}
- Auto Sync: ${config['auto_sync']}
- Sync Interval: ${config['sync_interval_minutes']} minutes
- Max Cache Size: ${config['max_cache_size_mb']} MB
- Max File Size: ${config['max_file_size_mb']} MB
- Image Quality: ${config['image_quality']}%
- Last Sync: ${config['last_sync_time'] ?? 'Never'}
''';
  }
}
