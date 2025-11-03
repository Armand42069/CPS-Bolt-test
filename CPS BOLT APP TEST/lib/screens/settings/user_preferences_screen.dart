import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/cache_service.dart';
import '../../services/storage_config_service.dart';
import '../../utils/constants.dart';
import '../../utils/logger.dart';
import '../../widgets/global_base_scaffold.dart';

/// User preferences screen
class UserPreferencesScreen extends StatefulWidget {
  final UserModel currentUser;

  const UserPreferencesScreen({
    super.key,
    required this.currentUser,
  });

  @override
  State<UserPreferencesScreen> createState() => _UserPreferencesScreenState();
}

class _UserPreferencesScreenState extends State<UserPreferencesScreen> {
  final StorageConfigService _storageConfig = StorageConfigService();
  final CacheService _cacheService = CacheService();

  // Theme preferences
  bool _isDarkMode = true;
  bool _useSystemTheme = false;

  // Notification preferences
  bool _enableNotifications = true;
  bool _enableEmailNotifications = true;
  bool _enableSoundNotifications = true;

  // Display preferences
  bool _showProductImages = true;
  bool _compactView = false;
  String _dateFormat = 'dd/MM/yyyy';
  String _timeFormat = '24h';

  // Storage preferences
  bool _autoSync = true;
  int _syncInterval = 15;
  bool _useLocalFallback = true;
  int _cacheSize = 50;

  // Performance preferences
  bool _enableAnimations = true;
  bool _lazyLoadImages = true;
  int _imageQuality = 85;

  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    setState(() => _isLoading = true);

    try {
      await _storageConfig.initialize();

      // Load storage preferences
      _autoSync = await _storageConfig.getAutoSync();
      _syncInterval = await _storageConfig.getSyncInterval();
      _useLocalFallback = await _storageConfig.getUseLocalFallback();
      _cacheSize = await _storageConfig.getMaxCacheSize();
      _imageQuality = await _storageConfig.getImageQuality();

      setState(() => _isLoading = false);
    } catch (e) {
      Logger.error('Error loading preferences: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading preferences: $e')),
        );
      }
      setState(() => _isLoading = false);
    }
  }

  Future<void> _savePreferences() async {
    setState(() => _isSaving = true);

    try {
      // Save storage preferences
      await _storageConfig.setAutoSync(_autoSync);
      await _storageConfig.setSyncInterval(_syncInterval);
      await _storageConfig.setUseLocalFallback(_useLocalFallback);
      await _storageConfig.setMaxCacheSize(_cacheSize);
      await _storageConfig.setImageQuality(_imageQuality);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preferences saved successfully')),
        );
      }
    } catch (e) {
      Logger.error('Error saving preferences: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving preferences: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _clearCache() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('Are you sure you want to clear all cached data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _cacheService.clearAll();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cache cleared successfully')),
        );
      }
    } catch (e) {
      Logger.error('Error clearing cache: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error clearing cache: $e')),
        );
      }
    }
  }

  Future<void> _resetToDefaults() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to Defaults'),
        content: const Text('Are you sure you want to reset all preferences to default values?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.errorColor,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _storageConfig.resetToDefaults();
      await _loadPreferences();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Preferences reset to defaults')),
        );
      }
    } catch (e) {
      Logger.error('Error resetting preferences: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error resetting preferences: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBaseScaffold(
      title: 'User Preferences',
      currentUser: widget.currentUser,
      currentScreen: 'user_preferences',
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppConstants.defaultPadding),
              children: [
                _buildThemeSection(),
                const SizedBox(height: 16),
                _buildNotificationSection(),
                const SizedBox(height: 16),
                _buildDisplaySection(),
                const SizedBox(height: 16),
                _buildStorageSection(),
                const SizedBox(height: 16),
                _buildPerformanceSection(),
                const SizedBox(height: 24),
                _buildActions(),
              ],
            ),
    );
  }

  Widget _buildThemeSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Theme',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Use dark theme'),
              value: _isDarkMode,
              onChanged: (value) {
                setState(() => _isDarkMode = value);
              },
            ),
            SwitchListTile(
              title: const Text('Use System Theme'),
              subtitle: const Text('Follow system theme settings'),
              value: _useSystemTheme,
              onChanged: (value) {
                setState(() => _useSystemTheme = value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Notifications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Enable Notifications'),
              subtitle: const Text('Show in-app notifications'),
              value: _enableNotifications,
              onChanged: (value) {
                setState(() => _enableNotifications = value);
              },
            ),
            SwitchListTile(
              title: const Text('Email Notifications'),
              subtitle: const Text('Receive email notifications'),
              value: _enableEmailNotifications,
              onChanged: _enableNotifications
                  ? (value) {
                      setState(() => _enableEmailNotifications = value);
                    }
                  : null,
            ),
            SwitchListTile(
              title: const Text('Sound Notifications'),
              subtitle: const Text('Play sound for notifications'),
              value: _enableSoundNotifications,
              onChanged: _enableNotifications
                  ? (value) {
                      setState(() => _enableSoundNotifications = value);
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplaySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Display',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Show Product Images'),
              subtitle: const Text('Display images in product lists'),
              value: _showProductImages,
              onChanged: (value) {
                setState(() => _showProductImages = value);
              },
            ),
            SwitchListTile(
              title: const Text('Compact View'),
              subtitle: const Text('Use compact list view'),
              value: _compactView,
              onChanged: (value) {
                setState(() => _compactView = value);
              },
            ),
            ListTile(
              title: const Text('Date Format'),
              subtitle: Text(_dateFormat),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showDateFormatDialog(),
            ),
            ListTile(
              title: const Text('Time Format'),
              subtitle: Text(_timeFormat),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _showTimeFormatDialog(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStorageSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Storage & Sync',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Auto Sync'),
              subtitle: const Text('Automatically sync data'),
              value: _autoSync,
              onChanged: (value) {
                setState(() => _autoSync = value);
              },
            ),
            ListTile(
              title: const Text('Sync Interval'),
              subtitle: Text('$_syncInterval minutes'),
              trailing: SizedBox(
                width: 100,
                child: Slider(
                  value: _syncInterval.toDouble(),
                  min: 5,
                  max: 60,
                  divisions: 11,
                  label: '$_syncInterval min',
                  onChanged: _autoSync
                      ? (value) {
                          setState(() => _syncInterval = value.toInt());
                        }
                      : null,
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Use Local Fallback'),
              subtitle: const Text('Store data locally when offline'),
              value: _useLocalFallback,
              onChanged: (value) {
                setState(() => _useLocalFallback = value);
              },
            ),
            ListTile(
              title: const Text('Cache Size'),
              subtitle: Text('$_cacheSize MB'),
              trailing: SizedBox(
                width: 100,
                child: Slider(
                  value: _cacheSize.toDouble(),
                  min: 10,
                  max: 200,
                  divisions: 19,
                  label: '$_cacheSize MB',
                  onChanged: (value) {
                    setState(() => _cacheSize = value.toInt());
                  },
                ),
              ),
            ),
            ListTile(
              title: const Text('Clear Cache'),
              subtitle: const Text('Remove all cached data'),
              trailing: const Icon(Icons.delete_outline),
              onTap: _clearCache,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Performance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Enable Animations'),
              subtitle: const Text('Show UI animations'),
              value: _enableAnimations,
              onChanged: (value) {
                setState(() => _enableAnimations = value);
              },
            ),
            SwitchListTile(
              title: const Text('Lazy Load Images'),
              subtitle: const Text('Load images on demand'),
              value: _lazyLoadImages,
              onChanged: (value) {
                setState(() => _lazyLoadImages = value);
              },
            ),
            ListTile(
              title: const Text('Image Quality'),
              subtitle: Text('$_imageQuality%'),
              trailing: SizedBox(
                width: 100,
                child: Slider(
                  value: _imageQuality.toDouble(),
                  min: 50,
                  max: 100,
                  divisions: 10,
                  label: '$_imageQuality%',
                  onChanged: (value) {
                    setState(() => _imageQuality = value.toInt());
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _savePreferences,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save Preferences'),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _isSaving ? null : _resetToDefaults,
            child: const Text('Reset to Defaults'),
          ),
        ),
      ],
    );
  }

  void _showDateFormatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Date Format'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('DD/MM/YYYY'),
              value: 'dd/MM/yyyy',
              groupValue: _dateFormat,
              onChanged: (value) {
                setState(() => _dateFormat = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('MM/DD/YYYY'),
              value: 'MM/dd/yyyy',
              groupValue: _dateFormat,
              onChanged: (value) {
                setState(() => _dateFormat = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('YYYY-MM-DD'),
              value: 'yyyy-MM-dd',
              groupValue: _dateFormat,
              onChanged: (value) {
                setState(() => _dateFormat = value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTimeFormatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Time Format'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('24 Hour'),
              value: '24h',
              groupValue: _timeFormat,
              onChanged: (value) {
                setState(() => _timeFormat = value!);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('12 Hour (AM/PM)'),
              value: '12h',
              groupValue: _timeFormat,
              onChanged: (value) {
                setState(() => _timeFormat = value!);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
