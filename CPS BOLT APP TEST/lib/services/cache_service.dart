import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/logger.dart';
import '../utils/constants.dart';

/// Service for caching data
class CacheService {
  static final CacheService _instance = CacheService._internal();
  factory CacheService() => _instance;
  CacheService._internal();

  SharedPreferences? _prefs;
  final Map<String, dynamic> _memoryCache = {};
  final Map<String, DateTime> _cacheTimestamps = {};

  /// Initialize cache service
  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      Logger.info('Cache service initialized');
    } catch (e) {
      Logger.error('Failed to initialize cache service: $e');
    }
  }

  /// Save data to cache
  Future<bool> save(String key, dynamic value, {Duration? ttl}) async {
    try {
      // Save to memory cache
      _memoryCache[key] = value;
      _cacheTimestamps[key] = DateTime.now();

      // Save to persistent storage
      if (_prefs != null) {
        final jsonString = jsonEncode(value);
        await _prefs!.setString(key, jsonString);
        
        // Save TTL if provided
        if (ttl != null) {
          final expiryTime = DateTime.now().add(ttl);
          await _prefs!.setString('${key}_expiry', expiryTime.toIso8601String());
        }
      }

      Logger.debug('Cached data: $key');
      return true;
    } catch (e) {
      Logger.error('Failed to cache data for key $key: $e');
      return false;
    }
  }

  /// Get data from cache
  Future<T?> get<T>(String key) async {
    try {
      // Check if expired
      if (await isExpired(key)) {
        await remove(key);
        return null;
      }

      // Try memory cache first
      if (_memoryCache.containsKey(key)) {
        Logger.debug('Cache hit (memory): $key');
        return _memoryCache[key] as T?;
      }

      // Try persistent storage
      if (_prefs != null) {
        final jsonString = _prefs!.getString(key);
        if (jsonString != null) {
          final value = jsonDecode(jsonString);
          // Update memory cache
          _memoryCache[key] = value;
          _cacheTimestamps[key] = DateTime.now();
          Logger.debug('Cache hit (storage): $key');
          return value as T?;
        }
      }

      Logger.debug('Cache miss: $key');
      return null;
    } catch (e) {
      Logger.error('Failed to get cached data for key $key: $e');
      return null;
    }
  }

  /// Check if key exists in cache
  Future<bool> has(String key) async {
    if (await isExpired(key)) {
      await remove(key);
      return false;
    }

    if (_memoryCache.containsKey(key)) {
      return true;
    }

    if (_prefs != null) {
      return _prefs!.containsKey(key);
    }

    return false;
  }

  /// Check if cache entry is expired
  Future<bool> isExpired(String key) async {
    if (_prefs == null) return false;

    final expiryString = _prefs!.getString('${key}_expiry');
    if (expiryString == null) return false;

    try {
      final expiryTime = DateTime.parse(expiryString);
      return DateTime.now().isAfter(expiryTime);
    } catch (e) {
      Logger.error('Failed to parse expiry time for key $key: $e');
      return false;
    }
  }

  /// Remove data from cache
  Future<bool> remove(String key) async {
    try {
      _memoryCache.remove(key);
      _cacheTimestamps.remove(key);

      if (_prefs != null) {
        await _prefs!.remove(key);
        await _prefs!.remove('${key}_expiry');
      }

      Logger.debug('Removed from cache: $key');
      return true;
    } catch (e) {
      Logger.error('Failed to remove cached data for key $key: $e');
      return false;
    }
  }

  /// Clear all cache
  Future<bool> clearAll() async {
    try {
      _memoryCache.clear();
      _cacheTimestamps.clear();

      if (_prefs != null) {
        await _prefs!.clear();
      }

      Logger.info('All cache cleared');
      return true;
    } catch (e) {
      Logger.error('Failed to clear cache: $e');
      return false;
    }
  }

  /// Clear expired entries
  Future<void> clearExpired() async {
    try {
      if (_prefs == null) return;

      final keys = _prefs!.getKeys();
      int removedCount = 0;

      for (final key in keys) {
        if (key.endsWith('_expiry')) continue;
        
        if (await isExpired(key)) {
          await remove(key);
          removedCount++;
        }
      }

      if (removedCount > 0) {
        Logger.info('Cleared $removedCount expired cache entries');
      }
    } catch (e) {
      Logger.error('Failed to clear expired cache: $e');
    }
  }

  /// Get cache size (approximate)
  Future<int> getCacheSize() async {
    try {
      if (_prefs == null) return 0;

      final keys = _prefs!.getKeys();
      int totalSize = 0;

      for (final key in keys) {
        if (key.endsWith('_expiry')) continue;
        
        final value = _prefs!.getString(key);
        if (value != null) {
          totalSize += value.length;
        }
      }

      return totalSize;
    } catch (e) {
      Logger.error('Failed to get cache size: $e');
      return 0;
    }
  }

  /// Save string
  Future<bool> saveString(String key, String value) async {
    try {
      if (_prefs != null) {
        await _prefs!.setString(key, value);
        _memoryCache[key] = value;
        return true;
      }
      return false;
    } catch (e) {
      Logger.error('Failed to save string: $e');
      return false;
    }
  }

  /// Get string
  Future<String?> getString(String key) async {
    try {
      if (_memoryCache.containsKey(key)) {
        return _memoryCache[key] as String?;
      }
      
      if (_prefs != null) {
        final value = _prefs!.getString(key);
        if (value != null) {
          _memoryCache[key] = value;
        }
        return value;
      }
      return null;
    } catch (e) {
      Logger.error('Failed to get string: $e');
      return null;
    }
  }

  /// Save int
  Future<bool> saveInt(String key, int value) async {
    try {
      if (_prefs != null) {
        await _prefs!.setInt(key, value);
        _memoryCache[key] = value;
        return true;
      }
      return false;
    } catch (e) {
      Logger.error('Failed to save int: $e');
      return false;
    }
  }

  /// Get int
  Future<int?> getInt(String key) async {
    try {
      if (_memoryCache.containsKey(key)) {
        return _memoryCache[key] as int?;
      }
      
      if (_prefs != null) {
        final value = _prefs!.getInt(key);
        if (value != null) {
          _memoryCache[key] = value;
        }
        return value;
      }
      return null;
    } catch (e) {
      Logger.error('Failed to get int: $e');
      return null;
    }
  }

  /// Save bool
  Future<bool> saveBool(String key, bool value) async {
    try {
      if (_prefs != null) {
        await _prefs!.setBool(key, value);
        _memoryCache[key] = value;
        return true;
      }
      return false;
    } catch (e) {
      Logger.error('Failed to save bool: $e');
      return false;
    }
  }

  /// Get bool
  Future<bool?> getBool(String key) async {
    try {
      if (_memoryCache.containsKey(key)) {
        return _memoryCache[key] as bool?;
      }
      
      if (_prefs != null) {
        final value = _prefs!.getBool(key);
        if (value != null) {
          _memoryCache[key] = value;
        }
        return value;
      }
      return null;
    } catch (e) {
      Logger.error('Failed to get bool: $e');
      return null;
    }
  }

  /// Cache with automatic expiry
  Future<bool> cacheWithExpiry(
    String key,
    dynamic value, {
    Duration expiry = const Duration(hours: 24),
  }) async {
    return await save(key, value, ttl: expiry);
  }

  /// Get or fetch (cache-aside pattern)
  Future<T?> getOrFetch<T>(
    String key,
    Future<T> Function() fetcher, {
    Duration? ttl,
  }) async {
    // Try to get from cache
    final cached = await get<T>(key);
    if (cached != null) {
      return cached;
    }

    // Fetch and cache
    try {
      final value = await fetcher();
      await save(key, value, ttl: ttl);
      return value;
    } catch (e) {
      Logger.error('Failed to fetch and cache for key $key: $e');
      return null;
    }
  }
}
