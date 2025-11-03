/// Abstract storage provider interface
abstract class StorageProvider {
  /// Initialize the storage provider
  Future<void> initialize();

  /// Insert data into a table
  Future<Map<String, dynamic>> insert(
    String table,
    Map<String, dynamic> data,
  );

  /// Select data from a table
  Future<List<Map<String, dynamic>>> select(
    String table, {
    Map<String, dynamic>? equalTo,
    Map<String, dynamic>? notEqualTo,
    String? orderBy,
    bool descending = false,
    int? limit,
    int? offset,
    List<String>? columns,
  });

  /// Update data in a table
  Future<void> update(
    String table,
    Map<String, dynamic> data, {
    required Map<String, dynamic> where,
  });

  /// Delete data from a table
  Future<void> delete(
    String table, {
    required Map<String, dynamic> where,
  });

  /// Upload a file
  Future<String> uploadFile(
    String bucket,
    String path,
    List<int> fileBytes, {
    String? contentType,
  });

  /// Download a file
  Future<List<int>> downloadFile(
    String bucket,
    String path,
  );

  /// Delete a file
  Future<void> deleteFile(
    String bucket,
    String path,
  );

  /// Get public URL for a file
  String getPublicUrl(
    String bucket,
    String path,
  );

  /// Check if provider is online
  Future<bool> isOnline();

  /// Sync local data with remote
  Future<void> sync();

  /// Get provider name
  String get providerName;
}
