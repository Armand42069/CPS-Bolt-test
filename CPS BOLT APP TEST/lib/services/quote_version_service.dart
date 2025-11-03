import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/quote_model.dart';
import '../utils/logger.dart';

/// Service for managing quote versions
class QuoteVersionService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Create a new version of a quote
  Future<Map<String, dynamic>?> createVersion(
    String quoteId,
    QuoteModel quote,
    String changeDescription,
  ) async {
    try {
      Logger.info('Creating new version for quote: $quoteId');

      final version = {
        'quote_id': quoteId,
        'version_number': await _getNextVersionNumber(quoteId),
        'quote_data': quote.toJson(),
        'change_description': changeDescription,
        'created_at': DateTime.now().toIso8601String(),
        'created_by': _supabase.auth.currentUser?.id,
      };

      final response = await _supabase
          .from('quote_versions')
          .insert(version)
          .select()
          .single();

      Logger.info('Quote version created successfully');
      return response;
    } catch (e) {
      Logger.error('Error creating quote version: $e');
      return null;
    }
  }

  /// Get all versions of a quote
  Future<List<Map<String, dynamic>>> getVersions(String quoteId) async {
    try {
      Logger.info('Fetching versions for quote: $quoteId');

      final response = await _supabase
          .from('quote_versions')
          .select()
          .eq('quote_id', quoteId)
          .order('version_number', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error fetching quote versions: $e');
      return [];
    }
  }

  /// Get a specific version
  Future<Map<String, dynamic>?> getVersion(String quoteId, int versionNumber) async {
    try {
      Logger.info('Fetching version $versionNumber for quote: $quoteId');

      final response = await _supabase
          .from('quote_versions')
          .select()
          .eq('quote_id', quoteId)
          .eq('version_number', versionNumber)
          .single();

      return response;
    } catch (e) {
      Logger.error('Error fetching quote version: $e');
      return null;
    }
  }

  /// Get latest version
  Future<Map<String, dynamic>?> getLatestVersion(String quoteId) async {
    try {
      Logger.info('Fetching latest version for quote: $quoteId');

      final response = await _supabase
          .from('quote_versions')
          .select()
          .eq('quote_id', quoteId)
          .order('version_number', ascending: false)
          .limit(1)
          .maybeSingle();

      return response;
    } catch (e) {
      Logger.error('Error fetching latest version: $e');
      return null;
    }
  }

  /// Restore a quote to a specific version
  Future<bool> restoreVersion(String quoteId, int versionNumber) async {
    try {
      Logger.info('Restoring quote $quoteId to version $versionNumber');

      // Get the version data
      final version = await getVersion(quoteId, versionNumber);
      if (version == null) {
        Logger.error('Version not found');
        return false;
      }

      // Update the quote with the version data
      final quoteData = version['quote_data'] as Map<String, dynamic>;
      await _supabase
          .from('quotes')
          .update(quoteData)
          .eq('id', quoteId);

      // Create a new version entry for the restore
      await createVersion(
        quoteId,
        QuoteModel.fromJson(quoteData),
        'Restored from version $versionNumber',
      );

      Logger.info('Quote restored successfully');
      return true;
    } catch (e) {
      Logger.error('Error restoring quote version: $e');
      return false;
    }
  }

  /// Compare two versions
  Future<Map<String, dynamic>> compareVersions(
    String quoteId,
    int version1,
    int version2,
  ) async {
    try {
      Logger.info('Comparing versions $version1 and $version2 for quote: $quoteId');

      final v1 = await getVersion(quoteId, version1);
      final v2 = await getVersion(quoteId, version2);

      if (v1 == null || v2 == null) {
        throw Exception('One or both versions not found');
      }

      final data1 = v1['quote_data'] as Map<String, dynamic>;
      final data2 = v2['quote_data'] as Map<String, dynamic>;

      final differences = <String, Map<String, dynamic>>{};

      // Compare fields
      for (final key in data1.keys) {
        if (data1[key] != data2[key]) {
          differences[key] = {
            'version_$version1': data1[key],
            'version_$version2': data2[key],
          };
        }
      }

      return {
        'version_1': version1,
        'version_2': version2,
        'differences': differences,
      };
    } catch (e) {
      Logger.error('Error comparing versions: $e');
      return {};
    }
  }

  /// Delete a version
  Future<bool> deleteVersion(String quoteId, int versionNumber) async {
    try {
      Logger.info('Deleting version $versionNumber for quote: $quoteId');

      await _supabase
          .from('quote_versions')
          .delete()
          .eq('quote_id', quoteId)
          .eq('version_number', versionNumber);

      Logger.info('Version deleted successfully');
      return true;
    } catch (e) {
      Logger.error('Error deleting version: $e');
      return false;
    }
  }

  /// Get version count for a quote
  Future<int> getVersionCount(String quoteId) async {
    try {
      final versions = await getVersions(quoteId);
      return versions.length;
    } catch (e) {
      Logger.error('Error getting version count: $e');
      return 0;
    }
  }

  /// Get version history summary
  Future<List<Map<String, dynamic>>> getVersionHistory(String quoteId) async {
    try {
      Logger.info('Fetching version history for quote: $quoteId');

      final response = await _supabase
          .from('quote_versions')
          .select('version_number, change_description, created_at, created_by')
          .eq('quote_id', quoteId)
          .order('version_number', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      Logger.error('Error fetching version history: $e');
      return [];
    }
  }

  /// Get next version number
  Future<int> _getNextVersionNumber(String quoteId) async {
    try {
      final versions = await getVersions(quoteId);
      if (versions.isEmpty) return 1;

      final maxVersion = versions
          .map((v) => v['version_number'] as int)
          .reduce((a, b) => a > b ? a : b);

      return maxVersion + 1;
    } catch (e) {
      Logger.error('Error getting next version number: $e');
      return 1;
    }
  }

  /// Check if quote has versions
  Future<bool> hasVersions(String quoteId) async {
    final count = await getVersionCount(quoteId);
    return count > 0;
  }

  /// Get version changes
  Future<List<String>> getVersionChanges(String quoteId, int versionNumber) async {
    try {
      final version = await getVersion(quoteId, versionNumber);
      if (version == null) return [];

      if (versionNumber == 1) {
        return ['Initial version'];
      }

      final previousVersion = await getVersion(quoteId, versionNumber - 1);
      if (previousVersion == null) return [];

      final comparison = await compareVersions(quoteId, versionNumber - 1, versionNumber);
      final differences = comparison['differences'] as Map<String, dynamic>?;

      if (differences == null || differences.isEmpty) {
        return ['No changes detected'];
      }

      return differences.keys.map((key) => 'Changed: $key').toList();
    } catch (e) {
      Logger.error('Error getting version changes: $e');
      return [];
    }
  }
}
