import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'storage_provider.dart';
import '../../utils/logger.dart';

/// Local storage provider implementation using Hive
class LocalStorageProvider implements StorageProvider {
  static const String _boxPrefix = 'local_';
  final Map<String, Box> _boxes = {};
  bool _initialized = false;

  @override
  String get providerName => 'Local';

  @override
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Hive.initFlutter();
      Logger.info('Local storage provider initialized');
      _initialized = true;
    } catch (e) {
      Logger.error('Error initializing local storage: $e');
      rethrow;
    }
  }

  Future<Box> _getBox(String table) async {
    if (_boxes.containsKey(table)) {
      return _boxes[table]!;
    }

    final box = await Hive.openBox('$_boxPrefix$table');
    _boxes[table] = box;
    return box;
  }

  @override
  Future<Map<String, dynamic>> insert(
    String table,
    Map<String, dynamic> data,
  ) async {
    try {
      Logger.debug('Inserting into local $table');
      
      final box = await _getBox(table);
      final id = data['id'] ?? DateTime.now().millisecondsSinceEpoch.toString();
      
      final dataWithId = {...data, 'id': id};
      await box.put(id, dataWithId);
      
      return dataWithId;
    } catch (e) {
      Logger.error('Error inserting into local $table: $e');
      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> select(
    String table, {
    Map<String, dynamic>? equalTo,
    Map<String, dynamic>? notEqualTo,
    String? orderBy,
    bool descending = false,
    int? limit,
    int? offset,
    List<String>? columns,
  }) async {
    try {
      Logger.debug('Selecting from local $table');
      
      final box = await _getBox(table);
      List<Map<String, dynamic>> results = [];

      for (var key in box.keys) {
        final value = box.get(key);
        if (value is Map) {
          final item = Map<String, dynamic>.from(value);
          
          // Apply filters
          bool matches = true;
          
          if (equalTo != null) {
            for (var entry in equalTo.entries) {
              if (item[entry.key] != entry.value) {
                matches = false;
                break;
              }
            }
          }

          if (notEqualTo != null) {
            for (var entry in notEqualTo.entries) {
              if (item[entry.key] == entry.value) {
                matches = false;
                break;
              }
            }
          }

          if (matches) {
            // Filter columns if specified
            if (columns != null) {
              final filtered = <String, dynamic>{};
              for (var col in columns) {
                if (item.containsKey(col)) {
                  filtered[col] = item[col];
                }
              }
              results.add(filtered);
            } else {
              results.add(item);
            }
          }
        }
      }

      // Apply ordering
      if (orderBy != null) {
        results.sort((a, b) {
          final aVal = a[orderBy];
          final bVal = b[orderBy];
          
          if (aVal == null && bVal == null) return 0;
          if (aVal == null) return descending ? -1 : 1;
          if (bVal == null) return descending ? 1 : -1;
          
          final comparison = aVal.toString().compareTo(bVal.toString());
          return descending ? -comparison : comparison;
        });
      }

      // Apply pagination
      if (offset != null) {
        results = results.skip(offset).toList();
      }
      
      if (limit != null) {
        results = results.take(limit).toList();
      }

      return results;
    } catch (e) {
      Logger.error('Error selecting from local $table: $e');
      rethrow;
    }
  }

  @override
  Future<void> update(
    String table,
    Map<String, dynamic> data, {
    required Map<String, dynamic> where,
  }) async {
    try {
      Logger.debug('Updating local $table');
      
      final box = await _getBox(table);
      
      for (var key in box.keys) {
        final value = box.get(key);
        if (value is Map) {
          final item = Map<String, dynamic>.from(value);
          
          // Check if item matches where clause
          bool matches = true;
          for (var entry in where.entries) {
            if (item[entry.key] != entry.value) {
              matches = false;
              break;
            }
          }

          if (matches) {
            final updated = {...item, ...data};
            await box.put(key, updated);
          }
        }
      }
    } catch (e) {
      Logger.error('Error updating local $table: $e');
      rethrow;
    }
  }

  @override
  Future<void> delete(
    String table, {
    required Map<String, dynamic> where,
  }) async {
    try {
      Logger.debug('Deleting from local $table');
      
      final box = await _getBox(table);
      final keysToDelete = <dynamic>[];

      for (var key in box.keys) {
        final value = box.get(key);
        if (value is Map) {
          final item = Map<String, dynamic>.from(value);
          
          // Check if item matches where clause
          bool matches = true;
          for (var entry in where.entries) {
            if (item[entry.key] != entry.value) {
              matches = false;
              break;
            }
          }

          if (matches) {
            keysToDelete.add(key);
          }
        }
      }

      for (var key in keysToDelete) {
        await box.delete(key);
      }
    } catch (e) {
      Logger.error('Error deleting from local $table: $e');
      rethrow;
    }
  }

  @override
  Future<String> uploadFile(
    String bucket,
    String path,
    List<int> fileBytes, {
    String? contentType,
  }) async {
    try {
      Logger.debug('Uploading file locally to $bucket/$path');
      
      final directory = await getApplicationDocumentsDirectory();
      final bucketDir = Directory('${directory.path}/$bucket');
      
      if (!await bucketDir.exists()) {
        await bucketDir.create(recursive: true);
      }

      final file = File('${bucketDir.path}/$path');
      await file.create(recursive: true);
      await file.writeAsBytes(fileBytes);

      return file.path;
    } catch (e) {
      Logger.error('Error uploading file locally: $e');
      rethrow;
    }
  }

  @override
  Future<List<int>> downloadFile(
    String bucket,
    String path,
  ) async {
    try {
      Logger.debug('Downloading file locally from $bucket/$path');
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$bucket/$path');
      
      if (!await file.exists()) {
        throw Exception('File not found: $path');
      }

      return await file.readAsBytes();
    } catch (e) {
      Logger.error('Error downloading file locally: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteFile(
    String bucket,
    String path,
  ) async {
    try {
      Logger.debug('Deleting file locally from $bucket/$path');
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$bucket/$path');
      
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      Logger.error('Error deleting file locally: $e');
      rethrow;
    }
  }

  @override
  String getPublicUrl(
    String bucket,
    String path,
  ) {
    // For local storage, return file path
    return 'file://local/$bucket/$path';
  }

  @override
  Future<bool> isOnline() async {
    // Local storage is always "online"
    return true;
  }

  @override
  Future<void> sync() async {
    Logger.debug('Local storage sync called (no remote sync available)');
  }

  /// Clear all local data
  Future<void> clearAll() async {
    try {
      Logger.info('Clearing all local storage');
      
      for (var box in _boxes.values) {
        await box.clear();
      }
      
      _boxes.clear();
    } catch (e) {
      Logger.error('Error clearing local storage: $e');
      rethrow;
    }
  }

  /// Close all boxes
  Future<void> close() async {
    try {
      for (var box in _boxes.values) {
        await box.close();
      }
      _boxes.clear();
      _initialized = false;
    } catch (e) {
      Logger.error('Error closing local storage: $e');
      rethrow;
    }
  }
}
