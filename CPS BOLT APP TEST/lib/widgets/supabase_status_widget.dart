import 'package:flutter/material.dart';
import '../utils/db_setup.dart';
import '../utils/constants.dart';

/// Supabase connection status widget
class SupabaseStatusWidget extends StatefulWidget {
  const SupabaseStatusWidget({super.key});

  @override
  State<SupabaseStatusWidget> createState() => _SupabaseStatusWidgetState();
}

class _SupabaseStatusWidgetState extends State<SupabaseStatusWidget> {
  bool _isConnected = false;
  bool _isChecking = true;
  int _responseTime = 0;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    setState(() => _isChecking = true);

    final connected = await DbSetup.verifyConnection();
    final ping = await DbSetup.ping();

    setState(() {
      _isConnected = connected;
      _responseTime = ping.inMilliseconds;
      _isChecking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    return Tooltip(
      message: _isConnected
          ? 'Connected (${_responseTime}ms)'
          : 'Disconnected',
      child: Icon(
        _isConnected ? Icons.cloud_done : Icons.cloud_off,
        color: _isConnected ? AppConstants.successColor : AppConstants.errorColor,
        size: 20,
      ),
    );
  }
}
