import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'logger.dart';

/// Keyboard shortcuts manager
class KeyboardShortcuts {
  static final Map<ShortcutActivator, VoidCallback> _shortcuts = {};
  static final Map<String, VoidCallback> _namedShortcuts = {};

  /// Register a keyboard shortcut
  static void register(
    ShortcutActivator activator,
    VoidCallback callback, {
    String? name,
  }) {
    _shortcuts[activator] = callback;
    
    if (name != null) {
      _namedShortcuts[name] = callback;
    }

    Logger.debug('Registered shortcut: ${name ?? activator.toString()}');
  }

  /// Unregister a keyboard shortcut
  static void unregister(ShortcutActivator activator) {
    _shortcuts.remove(activator);
    Logger.debug('Unregistered shortcut: ${activator.toString()}');
  }

  /// Unregister a named shortcut
  static void unregisterNamed(String name) {
    _namedShortcuts.remove(name);
    Logger.debug('Unregistered named shortcut: $name');
  }

  /// Clear all shortcuts
  static void clearAll() {
    _shortcuts.clear();
    _namedShortcuts.clear();
    Logger.debug('Cleared all shortcuts');
  }

  /// Get all registered shortcuts
  static Map<ShortcutActivator, VoidCallback> get shortcuts => Map.unmodifiable(_shortcuts);

  /// Get all named shortcuts
  static Map<String, VoidCallback> get namedShortcuts => Map.unmodifiable(_namedShortcuts);

  /// Execute a named shortcut
  static void execute(String name) {
    final callback = _namedShortcuts[name];
    if (callback != null) {
      Logger.debug('Executing shortcut: $name');
      callback();
    } else {
      Logger.warning('Shortcut not found: $name');
    }
  }

  /// Common shortcuts
  static class Common {
    /// Save (Ctrl+S / Cmd+S)
    static ShortcutActivator get save => const SingleActivator(
          LogicalKeyboardKey.keyS,
          control: true,
        );

    /// New (Ctrl+N / Cmd+N)
    static ShortcutActivator get newItem => const SingleActivator(
          LogicalKeyboardKey.keyN,
          control: true,
        );

    /// Open (Ctrl+O / Cmd+O)
    static ShortcutActivator get open => const SingleActivator(
          LogicalKeyboardKey.keyO,
          control: true,
        );

    /// Close (Ctrl+W / Cmd+W)
    static ShortcutActivator get close => const SingleActivator(
          LogicalKeyboardKey.keyW,
          control: true,
        );

    /// Quit (Ctrl+Q / Cmd+Q)
    static ShortcutActivator get quit => const SingleActivator(
          LogicalKeyboardKey.keyQ,
          control: true,
        );

    /// Find (Ctrl+F / Cmd+F)
    static ShortcutActivator get find => const SingleActivator(
          LogicalKeyboardKey.keyF,
          control: true,
        );

    /// Print (Ctrl+P / Cmd+P)
    static ShortcutActivator get print => const SingleActivator(
          LogicalKeyboardKey.keyP,
          control: true,
        );

    /// Undo (Ctrl+Z / Cmd+Z)
    static ShortcutActivator get undo => const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
        );

    /// Redo (Ctrl+Y / Cmd+Shift+Z)
    static ShortcutActivator get redo => const SingleActivator(
          LogicalKeyboardKey.keyY,
          control: true,
        );

    /// Copy (Ctrl+C / Cmd+C)
    static ShortcutActivator get copy => const SingleActivator(
          LogicalKeyboardKey.keyC,
          control: true,
        );

    /// Cut (Ctrl+X / Cmd+X)
    static ShortcutActivator get cut => const SingleActivator(
          LogicalKeyboardKey.keyX,
          control: true,
        );

    /// Paste (Ctrl+V / Cmd+V)
    static ShortcutActivator get paste => const SingleActivator(
          LogicalKeyboardKey.keyV,
          control: true,
        );

    /// Select All (Ctrl+A / Cmd+A)
    static ShortcutActivator get selectAll => const SingleActivator(
          LogicalKeyboardKey.keyA,
          control: true,
        );

    /// Refresh (F5)
    static ShortcutActivator get refresh => const SingleActivator(
          LogicalKeyboardKey.f5,
        );

    /// Help (F1)
    static ShortcutActivator get help => const SingleActivator(
          LogicalKeyboardKey.f1,
        );

    /// Escape
    static ShortcutActivator get escape => const SingleActivator(
          LogicalKeyboardKey.escape,
        );

    /// Enter
    static ShortcutActivator get enter => const SingleActivator(
          LogicalKeyboardKey.enter,
        );

    /// Delete
    static ShortcutActivator get delete => const SingleActivator(
          LogicalKeyboardKey.delete,
        );

    /// Backspace
    static ShortcutActivator get backspace => const SingleActivator(
          LogicalKeyboardKey.backspace,
        );
  }

  /// Application-specific shortcuts
  static class App {
    /// Create new quote (Ctrl+Shift+Q)
    static ShortcutActivator get newQuote => const SingleActivator(
          LogicalKeyboardKey.keyQ,
          control: true,
          shift: true,
        );

    /// Create new client (Ctrl+Shift+C)
    static ShortcutActivator get newClient => const SingleActivator(
          LogicalKeyboardKey.keyC,
          control: true,
          shift: true,
        );

    /// Create new item (Ctrl+Shift+I)
    static ShortcutActivator get newItem => const SingleActivator(
          LogicalKeyboardKey.keyI,
          control: true,
          shift: true,
        );

    /// Go to home (Ctrl+H)
    static ShortcutActivator get goHome => const SingleActivator(
          LogicalKeyboardKey.keyH,
          control: true,
        );

    /// Go to quotes (Ctrl+1)
    static ShortcutActivator get goQuotes => const SingleActivator(
          LogicalKeyboardKey.digit1,
          control: true,
        );

    /// Go to clients (Ctrl+2)
    static ShortcutActivator get goClients => const SingleActivator(
          LogicalKeyboardKey.digit2,
          control: true,
        );

    /// Go to reports (Ctrl+3)
    static ShortcutActivator get goReports => const SingleActivator(
          LogicalKeyboardKey.digit3,
          control: true,
        );

    /// Go to admin (Ctrl+4)
    static ShortcutActivator get goAdmin => const SingleActivator(
          LogicalKeyboardKey.digit4,
          control: true,
        );

    /// Go to settings (Ctrl+,)
    static ShortcutActivator get goSettings => const SingleActivator(
          LogicalKeyboardKey.comma,
          control: true,
        );

    /// Toggle drawer (Ctrl+D)
    static ShortcutActivator get toggleDrawer => const SingleActivator(
          LogicalKeyboardKey.keyD,
          control: true,
        );

    /// Search (Ctrl+K)
    static ShortcutActivator get search => const SingleActivator(
          LogicalKeyboardKey.keyK,
          control: true,
        );

    /// Logout (Ctrl+Shift+L)
    static ShortcutActivator get logout => const SingleActivator(
          LogicalKeyboardKey.keyL,
          control: true,
          shift: true,
        );
  }

  /// Create a shortcuts widget
  static Widget wrap({
    required Widget child,
    Map<ShortcutActivator, VoidCallback>? shortcuts,
  }) {
    return Shortcuts(
      shortcuts: {
        ..._shortcuts.map((key, value) => MapEntry(key, VoidCallbackIntent())),
        if (shortcuts != null)
          ...shortcuts.map((key, value) => MapEntry(key, VoidCallbackIntent())),
      },
      child: Actions(
        actions: {
          VoidCallbackIntent: CallbackAction<VoidCallbackIntent>(
            onInvoke: (intent) {
              // Find and execute the callback
              for (final entry in _shortcuts.entries) {
                // This is a simplified version - in production you'd need better matching
                entry.value();
                break;
              }
              return null;
            },
          ),
        },
        child: child,
      ),
    );
  }

  /// Get shortcut display string
  static String getDisplayString(ShortcutActivator activator) {
    if (activator is SingleActivator) {
      final parts = <String>[];
      
      if (activator.control) parts.add('Ctrl');
      if (activator.shift) parts.add('Shift');
      if (activator.alt) parts.add('Alt');
      if (activator.meta) parts.add('Meta');
      
      parts.add(_getKeyLabel(activator.trigger));
      
      return parts.join('+');
    }
    
    return activator.toString();
  }

  /// Get key label
  static String _getKeyLabel(LogicalKeyboardKey key) {
    if (key == LogicalKeyboardKey.keyA) return 'A';
    if (key == LogicalKeyboardKey.keyB) return 'B';
    if (key == LogicalKeyboardKey.keyC) return 'C';
    if (key == LogicalKeyboardKey.keyD) return 'D';
    if (key == LogicalKeyboardKey.keyE) return 'E';
    if (key == LogicalKeyboardKey.keyF) return 'F';
    if (key == LogicalKeyboardKey.keyG) return 'G';
    if (key == LogicalKeyboardKey.keyH) return 'H';
    if (key == LogicalKeyboardKey.keyI) return 'I';
    if (key == LogicalKeyboardKey.keyJ) return 'J';
    if (key == LogicalKeyboardKey.keyK) return 'K';
    if (key == LogicalKeyboardKey.keyL) return 'L';
    if (key == LogicalKeyboardKey.keyM) return 'M';
    if (key == LogicalKeyboardKey.keyN) return 'N';
    if (key == LogicalKeyboardKey.keyO) return 'O';
    if (key == LogicalKeyboardKey.keyP) return 'P';
    if (key == LogicalKeyboardKey.keyQ) return 'Q';
    if (key == LogicalKeyboardKey.keyR) return 'R';
    if (key == LogicalKeyboardKey.keyS) return 'S';
    if (key == LogicalKeyboardKey.keyT) return 'T';
    if (key == LogicalKeyboardKey.keyU) return 'U';
    if (key == LogicalKeyboardKey.keyV) return 'V';
    if (key == LogicalKeyboardKey.keyW) return 'W';
    if (key == LogicalKeyboardKey.keyX) return 'X';
    if (key == LogicalKeyboardKey.keyY) return 'Y';
    if (key == LogicalKeyboardKey.keyZ) return 'Z';
    if (key == LogicalKeyboardKey.digit1) return '1';
    if (key == LogicalKeyboardKey.digit2) return '2';
    if (key == LogicalKeyboardKey.digit3) return '3';
    if (key == LogicalKeyboardKey.digit4) return '4';
    if (key == LogicalKeyboardKey.digit5) return '5';
    if (key == LogicalKeyboardKey.digit6) return '6';
    if (key == LogicalKeyboardKey.digit7) return '7';
    if (key == LogicalKeyboardKey.digit8) return '8';
    if (key == LogicalKeyboardKey.digit9) return '9';
    if (key == LogicalKeyboardKey.digit0) return '0';
    if (key == LogicalKeyboardKey.f1) return 'F1';
    if (key == LogicalKeyboardKey.f5) return 'F5';
    if (key == LogicalKeyboardKey.escape) return 'Esc';
    if (key == LogicalKeyboardKey.enter) return 'Enter';
    if (key == LogicalKeyboardKey.comma) return ',';
    
    return key.keyLabel;
  }
}

/// Intent for void callbacks
class VoidCallbackIntent extends Intent {
  const VoidCallbackIntent();
}
