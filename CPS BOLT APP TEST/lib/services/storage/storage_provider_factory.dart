import 'storage_provider.dart';
import 'supabase_storage_provider.dart';
import 'local_storage_provider.dart';
import '../../utils/logger.dart';
import '../../utils/platform_helper.dart';

/// Factory for creating storage providers
class StorageProviderFactory {
  static StorageProvider? _primaryProvider;
  static StorageProvider? _fallbackProvider;
  static bool _initialized = false;

  /// Initialize storage providers
  static Future<void> initialize({
    bool useLocalFallback = true,
  }) async {
    if (_initialized) return;

    try {
      Logger.info('Initializing storage providers');

      // Primary provider is always Supabase
      _primaryProvider = SupabaseStorageProvider();
      await _primaryProvider!.initialize();

      // Initialize local fallback if enabled
      if (useLocalFallback) {
        _fallbackProvider = LocalStorageProvider();
        await _fallbackProvider!.initialize();
      }

      _initialized = true;
      Logger.info('Storage providers initialized successfully');
    } catch (e) {
      Logger.error('Error initializing storage providers: $e');
      rethrow;
    }
  }

  /// Get the primary storage provider (Supabase)
  static StorageProvider get primary {
    if (!_initialized || _primaryProvider == null) {
      throw Exception('Storage providers not initialized. Call initialize() first.');
    }
    return _primaryProvider!;
  }

  /// Get the fallback storage provider (Local)
  static StorageProvider? get fallback => _fallbackProvider;

  /// Get the appropriate provider based on connectivity
  static Future<StorageProvider> getProvider() async {
    if (!_initialized) {
      await initialize();
    }

    // Check if primary provider is online
    if (await _primaryProvider!.isOnline()) {
      Logger.debug('Using primary storage provider: ${_primaryProvider!.providerName}');
      return _primaryProvider!;
    }

    // Fall back to local storage if available
    if (_fallbackProvider != null) {
      Logger.warning('Primary provider offline, using fallback: ${_fallbackProvider!.providerName}');
      return _fallbackProvider!;
    }

    // No fallback available, return primary anyway
    Logger.warning('No fallback provider available, returning primary');
    return _primaryProvider!;
  }

  /// Execute operation with automatic fallback
  static Future<T> executeWithFallback<T>(
    Future<T> Function(StorageProvider) operation,
  ) async {
    try {
      // Try primary provider first
      final provider = await getProvider();
      return await operation(provider);
    } catch (e) {
      Logger.error('Primary provider failed: $e');

      // Try fallback if available
      if (_fallbackProvider != null) {
        try {
          Logger.info('Attempting operation with fallback provider');
          return await operation(_fallbackProvider!);
        } catch (fallbackError) {
          Logger.error('Fallback provider also failed: $fallbackError');
          rethrow;
        }
      }

      rethrow;
    }
  }

  /// Sync data between providers
  static Future<void> syncProviders() async {
    if (_primaryProvider == null || _fallbackProvider == null) {
      Logger.warning('Cannot sync: providers not initialized');
      return;
    }

    try {
      Logger.info('Starting provider sync');

      // Check if primary is online
      if (!await _primaryProvider!.isOnline()) {
        Logger.warning('Primary provider offline, skipping sync');
        return;
      }

      // Sync logic would go here
      // This is a placeholder for actual sync implementation
      await _primaryProvider!.sync();
      await _fallbackProvider!.sync();

      Logger.info('Provider sync completed');
    } catch (e) {
      Logger.error('Error syncing providers: $e');
    }
  }

  /// Check connectivity status
  static Future<bool> isOnline() async {
    if (_primaryProvider == null) {
      return false;
    }
    return await _primaryProvider!.isOnline();
  }

  /// Get provider by name
  static StorageProvider? getProviderByName(String name) {
    switch (name.toLowerCase()) {
      case 'supabase':
        return _primaryProvider;
      case 'local':
        return _fallbackProvider;
      default:
        return null;
    }
  }

  /// Reset providers (useful for testing)
  static void reset() {
    _primaryProvider = null;
    _fallbackProvider = null;
    _initialized = false;
    Logger.info('Storage providers reset');
  }
}
