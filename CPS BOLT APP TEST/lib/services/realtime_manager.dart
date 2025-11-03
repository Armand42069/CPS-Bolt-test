import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/logger.dart';

/// Manager for real-time data synchronization
class RealtimeManager {
  static final RealtimeManager _instance = RealtimeManager._internal();
  factory RealtimeManager() => _instance;
  RealtimeManager._internal();

  final SupabaseClient _supabase = Supabase.instance.client;
  final Map<String, RealtimeChannel> _channels = {};
  final Map<String, List<Function(Map<String, dynamic>)>> _listeners = {};
  bool _initialized = false;

  /// Initialize realtime manager
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      Logger.info('Initializing realtime manager');
      _initialized = true;
      Logger.info('Realtime manager initialized');
    } catch (e) {
      Logger.error('Error initializing realtime manager: $e');
      rethrow;
    }
  }

  /// Subscribe to table changes
  Future<void> subscribeToTable(
    String table, {
    String? filter,
    Function(Map<String, dynamic>)? onInsert,
    Function(Map<String, dynamic>)? onUpdate,
    Function(Map<String, dynamic>)? onDelete,
  }) async {
    try {
      Logger.info('Subscribing to table: $table');

      final channelName = filter != null ? '$table:$filter' : table;

      // Remove existing channel if any
      if (_channels.containsKey(channelName)) {
        await unsubscribeFromTable(table, filter: filter);
      }

      // Create new channel
      final channel = _supabase.channel(channelName);

      // Set up listeners
      channel.onPostgresChanges(
        event: PostgresChangeEvent.insert,
        schema: 'public',
        table: table,
        filter: filter != null ? PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: filter.split('=')[0],
          value: filter.split('=')[1],
        ) : null,
        callback: (payload) {
          Logger.debug('Insert event on $table: ${payload.newRecord}');
          if (onInsert != null) {
            onInsert(payload.newRecord);
          }
          _notifyListeners(table, payload.newRecord);
        },
      );

      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: table,
        filter: filter != null ? PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: filter.split('=')[0],
          value: filter.split('=')[1],
        ) : null,
        callback: (payload) {
          Logger.debug('Update event on $table: ${payload.newRecord}');
          if (onUpdate != null) {
            onUpdate(payload.newRecord);
          }
          _notifyListeners(table, payload.newRecord);
        },
      );

      channel.onPostgresChanges(
        event: PostgresChangeEvent.delete,
        schema: 'public',
        table: table,
        filter: filter != null ? PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: filter.split('=')[0],
          value: filter.split('=')[1],
        ) : null,
        callback: (payload) {
          Logger.debug('Delete event on $table: ${payload.oldRecord}');
          if (onDelete != null) {
            onDelete(payload.oldRecord);
          }
          _notifyListeners(table, payload.oldRecord);
        },
      );

      // Subscribe to channel
      await channel.subscribe();

      _channels[channelName] = channel;
      Logger.info('Subscribed to $table successfully');
    } catch (e) {
      Logger.error('Error subscribing to $table: $e');
      rethrow;
    }
  }

  /// Unsubscribe from table changes
  Future<void> unsubscribeFromTable(String table, {String? filter}) async {
    try {
      final channelName = filter != null ? '$table:$filter' : table;

      if (_channels.containsKey(channelName)) {
        Logger.info('Unsubscribing from: $channelName');
        
        await _supabase.removeChannel(_channels[channelName]!);
        _channels.remove(channelName);
        
        Logger.info('Unsubscribed from $channelName');
      }
    } catch (e) {
      Logger.error('Error unsubscribing from $table: $e');
    }
  }

  /// Add a listener for table changes
  void addListener(String table, Function(Map<String, dynamic>) callback) {
    if (!_listeners.containsKey(table)) {
      _listeners[table] = [];
    }
    _listeners[table]!.add(callback);
    Logger.debug('Added listener for $table');
  }

  /// Remove a listener
  void removeListener(String table, Function(Map<String, dynamic>) callback) {
    if (_listeners.containsKey(table)) {
      _listeners[table]!.remove(callback);
      Logger.debug('Removed listener for $table');
    }
  }

  /// Remove all listeners for a table
  void removeAllListeners(String table) {
    _listeners.remove(table);
    Logger.debug('Removed all listeners for $table');
  }

  /// Notify all listeners for a table
  void _notifyListeners(String table, Map<String, dynamic> data) {
    if (_listeners.containsKey(table)) {
      for (final listener in _listeners[table]!) {
        try {
          listener(data);
        } catch (e) {
          Logger.error('Error in listener for $table: $e');
        }
      }
    }
  }

  /// Subscribe to multiple tables
  Future<void> subscribeToTables(List<String> tables) async {
    for (final table in tables) {
      await subscribeToTable(table);
    }
  }

  /// Unsubscribe from all tables
  Future<void> unsubscribeAll() async {
    Logger.info('Unsubscribing from all channels');
    
    final channelNames = _channels.keys.toList();
    for (final channelName in channelNames) {
      try {
        await _supabase.removeChannel(_channels[channelName]!);
      } catch (e) {
        Logger.error('Error removing channel $channelName: $e');
      }
    }
    
    _channels.clear();
    _listeners.clear();
    
    Logger.info('Unsubscribed from all channels');
  }

  /// Get active subscriptions
  List<String> getActiveSubscriptions() {
    return _channels.keys.toList();
  }

  /// Check if subscribed to table
  bool isSubscribedTo(String table) {
    return _channels.containsKey(table);
  }

  /// Get subscription count
  int get subscriptionCount => _channels.length;

  /// Get listener count for table
  int getListenerCount(String table) {
    return _listeners[table]?.length ?? 0;
  }

  /// Dispose realtime manager
  Future<void> dispose() async {
    await unsubscribeAll();
    _initialized = false;
    Logger.info('Realtime manager disposed');
  }

  /// Reconnect all subscriptions
  Future<void> reconnect() async {
    Logger.info('Reconnecting all subscriptions');
    
    final tables = _channels.keys.toList();
    await unsubscribeAll();
    
    for (final table in tables) {
      await subscribeToTable(table);
    }
    
    Logger.info('Reconnected all subscriptions');
  }

  /// Get connection status
  bool get isConnected => _initialized && _channels.isNotEmpty;

  /// Subscribe to specific record changes
  Future<void> subscribeToRecord(
    String table,
    String idColumn,
    String id,
    Function(Map<String, dynamic>) callback,
  ) async {
    await subscribeToTable(
      table,
      filter: '$idColumn=eq.$id',
      onInsert: callback,
      onUpdate: callback,
      onDelete: callback,
    );
  }

  /// Broadcast a message to a channel
  Future<void> broadcast(String channel, Map<String, dynamic> message) async {
    try {
      if (!_channels.containsKey(channel)) {
        Logger.warning('Channel $channel not found');
        return;
      }

      await _channels[channel]!.sendBroadcastMessage(
        event: 'message',
        payload: message,
      );

      Logger.debug('Broadcast message to $channel');
    } catch (e) {
      Logger.error('Error broadcasting to $channel: $e');
    }
  }

  /// Subscribe to presence in a channel
  Future<void> subscribeToPresence(
    String channel,
    Map<String, dynamic> presenceData,
  ) async {
    try {
      Logger.info('Subscribing to presence in: $channel');

      if (!_channels.containsKey(channel)) {
        final newChannel = _supabase.channel(channel);
        await newChannel.subscribe();
        _channels[channel] = newChannel;
      }

      await _channels[channel]!.track(presenceData);

      Logger.info('Subscribed to presence in $channel');
    } catch (e) {
      Logger.error('Error subscribing to presence: $e');
    }
  }

  /// Untrack presence
  Future<void> untrackPresence(String channel) async {
    try {
      if (_channels.containsKey(channel)) {
        await _channels[channel]!.untrack();
        Logger.debug('Untracked presence in $channel');
      }
    } catch (e) {
      Logger.error('Error untracking presence: $e');
    }
  }
}
