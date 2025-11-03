import 'package:supabase_flutter/supabase_flutter.dart';
import 'logger.dart';

/// Database setup and initialization utilities
class DbSetup {
  static final SupabaseClient _supabase = Supabase.instance.client;

  /// Check if all required tables exist
  static Future<bool> checkTablesExist() async {
    try {
      Logger.info('Checking if database tables exist');

      final tables = [
        'users_extended',
        'permissions',
        'clients',
        'items',
        'quotes',
        'quote_items',
        'invoices',
        'invoice_items',
        'company_settings',
        'user_requests',
      ];

      for (final table in tables) {
        try {
          await _supabase.from(table).select('id').limit(1);
          Logger.debug('Table exists: $table');
        } catch (e) {
          Logger.error('Table missing or inaccessible: $table');
          return false;
        }
      }

      Logger.info('All required tables exist');
      return true;
    } catch (e) {
      Logger.error('Error checking tables: $e');
      return false;
    }
  }

  /// Verify database connection
  static Future<bool> verifyConnection() async {
    try {
      Logger.info('Verifying database connection');
      
      await _supabase.from('users_extended').select('id').limit(1);
      
      Logger.info('Database connection verified');
      return true;
    } catch (e) {
      Logger.error('Database connection failed: $e');
      return false;
    }
  }

  /// Initialize database (run migrations if needed)
  static Future<bool> initialize() async {
    try {
      Logger.info('Initializing database');

      // Verify connection
      if (!await verifyConnection()) {
        Logger.error('Cannot initialize: connection failed');
        return false;
      }

      // Check tables
      if (!await checkTablesExist()) {
        Logger.warning('Some tables are missing. Please run migrations.');
        return false;
      }

      // Verify company settings exist
      await _ensureCompanySettings();

      Logger.info('Database initialized successfully');
      return true;
    } catch (e) {
      Logger.error('Error initializing database: $e');
      return false;
    }
  }

  /// Ensure company settings record exists
  static Future<void> _ensureCompanySettings() async {
    try {
      final settings = await _supabase
          .from('company_settings')
          .select()
          .limit(1)
          .maybeSingle();

      if (settings == null) {
        Logger.info('Creating default company settings');
        
        await _supabase.from('company_settings').insert({
          'company_name': 'Camera Protection Services',
          'company_email': 'info@cprotections.co.za',
          'company_phone': '+27 11 123 4567',
          'company_address': 'Johannesburg, South Africa',
          'vat_rate': 0.15,
          'currency': 'ZAR',
          'currency_symbol': 'R',
          'quote_prefix': 'QT',
          'invoice_prefix': 'INV',
          'created_at': DateTime.now().toIso8601String(),
        });
        
        Logger.info('Default company settings created');
      }
    } catch (e) {
      Logger.warning('Could not ensure company settings: $e');
    }
  }

  /// Get database status
  static Future<Map<String, dynamic>> getStatus() async {
    try {
      final status = <String, dynamic>{
        'connected': false,
        'tables_exist': false,
        'user_count': 0,
        'client_count': 0,
        'quote_count': 0,
        'item_count': 0,
      };

      // Check connection
      status['connected'] = await verifyConnection();
      
      if (!status['connected']) {
        return status;
      }

      // Check tables
      status['tables_exist'] = await checkTablesExist();

      if (!status['tables_exist']) {
        return status;
      }

      // Get counts
      try {
        final users = await _supabase.from('users_extended').select('id');
        status['user_count'] = users.length;
      } catch (e) {
        Logger.warning('Could not get user count: $e');
      }

      try {
        final clients = await _supabase.from('clients').select('id');
        status['client_count'] = clients.length;
      } catch (e) {
        Logger.warning('Could not get client count: $e');
      }

      try {
        final quotes = await _supabase.from('quotes').select('id');
        status['quote_count'] = quotes.length;
      } catch (e) {
        Logger.warning('Could not get quote count: $e');
      }

      try {
        final items = await _supabase.from('items').select('id');
        status['item_count'] = items.length;
      } catch (e) {
        Logger.warning('Could not get item count: $e');
      }

      return status;
    } catch (e) {
      Logger.error('Error getting database status: $e');
      return {'error': e.toString()};
    }
  }

  /// Test database operations
  static Future<bool> testOperations() async {
    try {
      Logger.info('Testing database operations');

      // Test read
      await _supabase.from('users_extended').select('id').limit(1);
      Logger.debug('Read operation successful');

      // Test write (if we have permissions)
      try {
        final testData = {
          'test_field': 'test_value',
          'created_at': DateTime.now().toIso8601String(),
        };
        
        // Try to insert into a test table (if it exists)
        // This is just a test, we don't expect it to always work
        await _supabase.from('test_table').insert(testData);
        Logger.debug('Write operation successful');
      } catch (e) {
        Logger.debug('Write operation not tested (expected if no test table)');
      }

      Logger.info('Database operations test completed');
      return true;
    } catch (e) {
      Logger.error('Database operations test failed: $e');
      return false;
    }
  }

  /// Clear all data (DANGEROUS - use only for testing)
  static Future<bool> clearAllData() async {
    try {
      Logger.warning('CLEARING ALL DATABASE DATA');

      final tables = [
        'quote_items',
        'quotes',
        'invoice_items',
        'invoices',
        'items',
        'clients',
        'permissions',
        'user_requests',
        // Don't clear users_extended or company_settings
      ];

      for (final table in tables) {
        try {
          await _supabase.from(table).delete().neq('id', '00000000-0000-0000-0000-000000000000');
          Logger.debug('Cleared table: $table');
        } catch (e) {
          Logger.error('Error clearing table $table: $e');
        }
      }

      Logger.warning('All data cleared');
      return true;
    } catch (e) {
      Logger.error('Error clearing data: $e');
      return false;
    }
  }

  /// Get table row count
  static Future<int> getTableRowCount(String table) async {
    try {
      final response = await _supabase.from(table).select('id');
      return response.length;
    } catch (e) {
      Logger.error('Error getting row count for $table: $e');
      return 0;
    }
  }

  /// Check if table is empty
  static Future<bool> isTableEmpty(String table) async {
    final count = await getTableRowCount(table);
    return count == 0;
  }

  /// Get database version info
  static Future<Map<String, dynamic>> getVersionInfo() async {
    try {
      // Try to get version from a settings table or similar
      final settings = await _supabase
          .from('company_settings')
          .select('created_at')
          .limit(1)
          .maybeSingle();

      return {
        'database_initialized': settings != null,
        'initialized_at': settings?['created_at'],
        'supabase_version': 'v2.0.0', // This would come from Supabase
      };
    } catch (e) {
      Logger.error('Error getting version info: $e');
      return {'error': e.toString()};
    }
  }

  /// Ping database
  static Future<Duration> ping() async {
    final stopwatch = Stopwatch()..start();
    
    try {
      await _supabase.from('users_extended').select('id').limit(1);
      stopwatch.stop();
      
      Logger.debug('Database ping: ${stopwatch.elapsedMilliseconds}ms');
      return stopwatch.elapsed;
    } catch (e) {
      stopwatch.stop();
      Logger.error('Database ping failed: $e');
      return Duration.zero;
    }
  }

  /// Check database health
  static Future<Map<String, dynamic>> checkHealth() async {
    final health = <String, dynamic>{
      'healthy': false,
      'connected': false,
      'tables_exist': false,
      'response_time_ms': 0,
      'issues': <String>[],
    };

    try {
      // Check connection
      health['connected'] = await verifyConnection();
      if (!health['connected']) {
        health['issues'].add('Database connection failed');
        return health;
      }

      // Check response time
      final ping = await DbSetup.ping();
      health['response_time_ms'] = ping.inMilliseconds;
      
      if (ping.inMilliseconds > 1000) {
        health['issues'].add('Slow response time: ${ping.inMilliseconds}ms');
      }

      // Check tables
      health['tables_exist'] = await checkTablesExist();
      if (!health['tables_exist']) {
        health['issues'].add('Some required tables are missing');
        return health;
      }

      // All checks passed
      health['healthy'] = health['issues'].isEmpty;
      
      return health;
    } catch (e) {
      health['issues'].add('Health check error: $e');
      return health;
    }
  }
}
