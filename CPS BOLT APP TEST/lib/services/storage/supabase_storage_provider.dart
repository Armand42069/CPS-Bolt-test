import 'package:supabase_flutter/supabase_flutter.dart';
import 'storage_provider.dart';
import '../../utils/logger.dart';

/// Supabase storage provider implementation
class SupabaseStorageProvider implements StorageProvider {
  final SupabaseClient _client = Supabase.instance.client;

  @override
  String get providerName => 'Supabase';

  @override
  Future<void> initialize() async {
    Logger.info('Supabase storage provider initialized');
  }

  @override
  Future<Map<String, dynamic>> insert(
    String table,
    Map<String, dynamic> data,
  ) async {
    try {
      Logger.debug('Inserting into $table');
      final response = await _client.from(table).insert(data).select().single();
      return response;
    } catch (e) {
      Logger.error('Error inserting into $table: $e');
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
      Logger.debug('Selecting from $table');
      
      var query = _client.from(table).select(columns?.join(',') ?? '*');

      // Apply filters
      if (equalTo != null) {
        equalTo.forEach((key, value) {
          query = query.eq(key, value);
        });
      }

      if (notEqualTo != null) {
        notEqualTo.forEach((key, value) {
          query = query.neq(key, value);
        });
      }

      // Apply ordering
      if (orderBy != null) {
        query = query.order(orderBy, ascending: !descending);
      }

      // Apply pagination
      if (limit != null) {
        query = query.limit(limit);
      }

      if (offset != null) {
        query = query.range(offset, offset + (limit ?? 100) - 1);
      }

      final response = await query;
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error selecting from $table: $e');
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
      Logger.debug('Updating $table');
      
      var query = _client.from(table).update(data);

      where.forEach((key, value) {
        query = query.eq(key, value);
      });

      await query;
    } catch (e) {
      Logger.error('Error updating $table: $e');
      rethrow;
    }
  }

  @override
  Future<void> delete(
    String table, {
    required Map<String, dynamic> where,
  }) async {
    try {
      Logger.debug('Deleting from $table');
      
      var query = _client.from(table).delete();

      where.forEach((key, value) {
        query = query.eq(key, value);
      });

      await query;
    } catch (e) {
      Logger.error('Error deleting from $table: $e');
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
      Logger.debug('Uploading file to $bucket/$path');
      
      await _client.storage.from(bucket).uploadBinary(
        path,
        fileBytes,
        fileOptions: FileOptions(
          contentType: contentType,
          upsert: true,
        ),
      );

      return getPublicUrl(bucket, path);
    } catch (e) {
      Logger.error('Error uploading file: $e');
      rethrow;
    }
  }

  @override
  Future<List<int>> downloadFile(
    String bucket,
    String path,
  ) async {
    try {
      Logger.debug('Downloading file from $bucket/$path');
      
      final response = await _client.storage.from(bucket).download(path);
      return response;
    } catch (e) {
      Logger.error('Error downloading file: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteFile(
    String bucket,
    String path,
  ) async {
    try {
      Logger.debug('Deleting file from $bucket/$path');
      
      await _client.storage.from(bucket).remove([path]);
    } catch (e) {
      Logger.error('Error deleting file: $e');
      rethrow;
    }
  }

  @override
  String getPublicUrl(
    String bucket,
    String path,
  ) {
    return _client.storage.from(bucket).getPublicUrl(path);
  }

  @override
  Future<bool> isOnline() async {
    try {
      // Try a simple query to check connectivity
      await _client.from('users_extended').select('id').limit(1);
      return true;
    } catch (e) {
      Logger.warning('Supabase appears to be offline: $e');
      return false;
    }
  }

  @override
  Future<void> sync() async {
    // Supabase is always in sync as it's real-time
    Logger.debug('Supabase sync called (no-op for real-time provider)');
  }

  /// Execute raw SQL query
  Future<List<Map<String, dynamic>>> executeQuery(String query) async {
    try {
      Logger.debug('Executing query: $query');
      final response = await _client.rpc('execute_sql', params: {'query': query});
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error executing query: $e');
      rethrow;
    }
  }

  /// Get current user session
  Session? get currentSession => _client.auth.currentSession;

  /// Get current user
  User? get currentUser => _client.auth.currentUser;

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
