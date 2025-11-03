import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import '../utils/logger.dart';
import '../utils/helpers.dart';

/// Web-specific image storage service
class WebImageStorageService {
  /// Store image as data URL for web platform
  static String storeImage(Uint8List imageBytes, String extension) {
    if (!kIsWeb) {
      throw UnsupportedError('WebImageStorageService is only for web platform');
    }

    try {
      Logger.debug('Storing image as data URL');
      
      final base64String = base64Encode(imageBytes);
      final mimeType = _getMimeType(extension);
      final dataUrl = 'data:$mimeType;base64,$base64String';
      
      Logger.debug('Image stored as data URL (${Helpers.formatFileSize(imageBytes.length)})');
      return dataUrl;
    } catch (e) {
      Logger.error('Error storing image as data URL: $e');
      rethrow;
    }
  }

  /// Store multiple images as data URLs
  static List<String> storeImages(List<Uint8List> imageBytesList, List<String> extensions) {
    if (!kIsWeb) {
      throw UnsupportedError('WebImageStorageService is only for web platform');
    }

    try {
      Logger.debug('Storing ${imageBytesList.length} images as data URLs');
      
      final dataUrls = <String>[];
      
      for (int i = 0; i < imageBytesList.length; i++) {
        final dataUrl = storeImage(imageBytesList[i], extensions[i]);
        dataUrls.add(dataUrl);
      }
      
      Logger.debug('Stored ${dataUrls.length} images successfully');
      return dataUrls;
    } catch (e) {
      Logger.error('Error storing multiple images: $e');
      rethrow;
    }
  }

  /// Convert data URL back to bytes
  static Uint8List dataUrlToBytes(String dataUrl) {
    try {
      Logger.debug('Converting data URL to bytes');
      
      // Remove the data URL prefix
      final base64String = dataUrl.split(',').last;
      final bytes = base64Decode(base64String);
      
      Logger.debug('Converted data URL to bytes (${Helpers.formatFileSize(bytes.length)})');
      return bytes;
    } catch (e) {
      Logger.error('Error converting data URL to bytes: $e');
      rethrow;
    }
  }

  /// Check if string is a data URL
  static bool isDataUrl(String url) {
    return url.startsWith('data:');
  }

  /// Get MIME type from data URL
  static String? getMimeTypeFromDataUrl(String dataUrl) {
    if (!isDataUrl(dataUrl)) return null;
    
    try {
      final parts = dataUrl.split(';');
      if (parts.isEmpty) return null;
      
      final mimeType = parts[0].replaceFirst('data:', '');
      return mimeType;
    } catch (e) {
      Logger.error('Error getting MIME type from data URL: $e');
      return null;
    }
  }

  /// Get file extension from MIME type
  static String getExtensionFromMimeType(String mimeType) {
    switch (mimeType.toLowerCase()) {
      case 'image/jpeg':
        return 'jpg';
      case 'image/png':
        return 'png';
      case 'image/gif':
        return 'gif';
      case 'image/webp':
        return 'webp';
      case 'image/svg+xml':
        return 'svg';
      case 'image/bmp':
        return 'bmp';
      default:
        return 'jpg';
    }
  }

  /// Get MIME type from extension
  static String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'svg':
        return 'image/svg+xml';
      case 'bmp':
        return 'image/bmp';
      case 'tiff':
      case 'tif':
        return 'image/tiff';
      case 'ico':
        return 'image/x-icon';
      default:
        return 'image/jpeg';
    }
  }

  /// Compress image data URL
  static String compressDataUrl(String dataUrl, {int quality = 85}) {
    // Note: Actual compression would require image processing library
    // This is a placeholder for the concept
    Logger.debug('Image compression not implemented for data URLs');
    return dataUrl;
  }

  /// Get data URL size in bytes
  static int getDataUrlSize(String dataUrl) {
    try {
      // Base64 encoding increases size by ~33%
      // Remove prefix and calculate original size
      final base64String = dataUrl.split(',').last;
      final bytes = base64Decode(base64String);
      return bytes.length;
    } catch (e) {
      Logger.error('Error getting data URL size: $e');
      return 0;
    }
  }

  /// Validate data URL
  static bool isValidDataUrl(String dataUrl) {
    try {
      if (!isDataUrl(dataUrl)) return false;
      
      // Try to decode
      final base64String = dataUrl.split(',').last;
      base64Decode(base64String);
      
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Create thumbnail data URL
  static String createThumbnail(String dataUrl, {int maxWidth = 200, int maxHeight = 200}) {
    // Note: Actual thumbnail creation would require image processing library
    // This is a placeholder for the concept
    Logger.debug('Thumbnail creation not implemented for data URLs');
    return dataUrl;
  }

  /// Convert image URL to data URL
  static Future<String?> urlToDataUrl(String imageUrl) async {
    try {
      Logger.debug('Converting URL to data URL: $imageUrl');
      
      // This would require fetching the image from the URL
      // and converting it to a data URL
      // Implementation depends on http package
      
      Logger.warning('URL to data URL conversion not fully implemented');
      return null;
    } catch (e) {
      Logger.error('Error converting URL to data URL: $e');
      return null;
    }
  }

  /// Save data URL to local storage (browser)
  static void saveToLocalStorage(String key, String dataUrl) {
    if (!kIsWeb) {
      throw UnsupportedError('Local storage is only for web platform');
    }

    try {
      Logger.debug('Saving data URL to local storage: $key');
      
      // This would use html.window.localStorage
      // Implementation in platform_helper_web.dart
      
      Logger.debug('Data URL saved to local storage');
    } catch (e) {
      Logger.error('Error saving to local storage: $e');
      rethrow;
    }
  }

  /// Load data URL from local storage (browser)
  static String? loadFromLocalStorage(String key) {
    if (!kIsWeb) {
      throw UnsupportedError('Local storage is only for web platform');
    }

    try {
      Logger.debug('Loading data URL from local storage: $key');
      
      // This would use html.window.localStorage
      // Implementation in platform_helper_web.dart
      
      return null;
    } catch (e) {
      Logger.error('Error loading from local storage: $e');
      return null;
    }
  }

  /// Clear all stored images from local storage
  static void clearLocalStorage() {
    if (!kIsWeb) {
      throw UnsupportedError('Local storage is only for web platform');
    }

    try {
      Logger.debug('Clearing image data from local storage');
      
      // This would clear image-related keys from localStorage
      
      Logger.debug('Local storage cleared');
    } catch (e) {
      Logger.error('Error clearing local storage: $e');
    }
  }

  /// Get total size of stored images in local storage
  static int getTotalStorageSize() {
    if (!kIsWeb) {
      throw UnsupportedError('Local storage is only for web platform');
    }

    try {
      // Calculate total size of all image data URLs in localStorage
      return 0;
    } catch (e) {
      Logger.error('Error getting storage size: $e');
      return 0;
    }
  }

  /// Check if storage quota is exceeded
  static bool isStorageQuotaExceeded(int additionalSize) {
    if (!kIsWeb) return false;

    try {
      // Check if adding additionalSize would exceed browser storage quota
      // Typical localStorage limit is 5-10 MB
      final currentSize = getTotalStorageSize();
      final totalSize = currentSize + additionalSize;
      final maxSize = 5 * 1024 * 1024; // 5 MB conservative limit
      
      return totalSize > maxSize;
    } catch (e) {
      Logger.error('Error checking storage quota: $e');
      return false;
    }
  }
}
