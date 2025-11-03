import 'dart:io' as io;
import 'package:flutter/foundation.dart';

/// IO platform helper implementation
class PlatformHelperIO {
  /// Register IO platform implementation
  static void register() {
    // This method is called from main.dart to register IO-specific implementations
    debugPrint('IO Platform Helper registered');
  }

  /// Get the current platform
  static io.Platform get platform => io.Platform;

  /// Check if running on Android
  static bool get isAndroid => io.Platform.isAndroid;

  /// Check if running on iOS
  static bool get isIOS => io.Platform.isIOS;

  /// Check if running on Windows
  static bool get isWindows => io.Platform.isWindows;

  /// Check if running on macOS
  static bool get isMacOS => io.Platform.isMacOS;

  /// Check if running on Linux
  static bool get isLinux => io.Platform.isLinux;

  /// Check if running on Fuchsia
  static bool get isFuchsia => io.Platform.isFuchsia;

  /// Get the operating system name
  static String get operatingSystem => io.Platform.operatingSystem;

  /// Get the operating system version
  static String get operatingSystemVersion => io.Platform.operatingSystemVersion;

  /// Get the number of processors
  static int get numberOfProcessors => io.Platform.numberOfProcessors;

  /// Get the path separator
  static String get pathSeparator => io.Platform.pathSeparator;

  /// Get the local hostname
  static String get localHostname => io.Platform.localHostname;

  /// Get environment variables
  static Map<String, String> get environment => io.Platform.environment;

  /// Get executable path
  static String get executable => io.Platform.executable;

  /// Get resolved executable path
  static String get resolvedExecutable => io.Platform.resolvedExecutable;

  /// Get script path
  static Uri get script => io.Platform.script;

  /// Get executable arguments
  static List<String> get executableArguments => io.Platform.executableArguments;

  /// Get package config
  static String? get packageConfig => io.Platform.packageConfig;

  /// Get version
  static String get version => io.Platform.version;

  /// Get locale name
  static String get localeName => io.Platform.localeName;

  /// Check if running in debug mode
  static bool get isDebugMode => kDebugMode;

  /// Check if running in release mode
  static bool get isReleaseMode => kReleaseMode;

  /// Check if running in profile mode
  static bool get isProfileMode => kProfileMode;

  /// Get platform-specific temporary directory
  static Future<io.Directory> getTemporaryDirectory() async {
    return io.Directory.systemTemp;
  }

  /// Get platform-specific application support directory
  static Future<io.Directory> getApplicationSupportDirectory() async {
    if (isWindows) {
      final appData = environment['APPDATA'];
      if (appData != null) {
        return io.Directory(appData);
      }
    } else if (isMacOS) {
      final home = environment['HOME'];
      if (home != null) {
        return io.Directory('$home/Library/Application Support');
      }
    } else if (isLinux) {
      final home = environment['HOME'];
      if (home != null) {
        return io.Directory('$home/.local/share');
      }
    }
    return io.Directory.systemTemp;
  }

  /// Check if file exists
  static Future<bool> fileExists(String path) async {
    return await io.File(path).exists();
  }

  /// Check if directory exists
  static Future<bool> directoryExists(String path) async {
    return await io.Directory(path).exists();
  }

  /// Create directory
  static Future<io.Directory> createDirectory(String path, {bool recursive = false}) async {
    return await io.Directory(path).create(recursive: recursive);
  }

  /// Delete file
  static Future<void> deleteFile(String path) async {
    await io.File(path).delete();
  }

  /// Delete directory
  static Future<void> deleteDirectory(String path, {bool recursive = false}) async {
    await io.Directory(path).delete(recursive: recursive);
  }

  /// Read file as string
  static Future<String> readFileAsString(String path) async {
    return await io.File(path).readAsString();
  }

  /// Read file as bytes
  static Future<List<int>> readFileAsBytes(String path) async {
    return await io.File(path).readAsBytes();
  }

  /// Write file as string
  static Future<void> writeFileAsString(String path, String contents) async {
    await io.File(path).writeAsString(contents);
  }

  /// Write file as bytes
  static Future<void> writeFileAsBytes(String path, List<int> bytes) async {
    await io.File(path).writeAsBytes(bytes);
  }

  /// List directory contents
  static Future<List<io.FileSystemEntity>> listDirectory(String path) async {
    return await io.Directory(path).list().toList();
  }

  /// Get file size
  static Future<int> getFileSize(String path) async {
    return await io.File(path).length();
  }

  /// Get file last modified time
  static Future<DateTime> getFileLastModified(String path) async {
    return await io.File(path).lastModified();
  }

  /// Copy file
  static Future<io.File> copyFile(String source, String destination) async {
    return await io.File(source).copy(destination);
  }

  /// Move file
  static Future<io.File> moveFile(String source, String destination) async {
    return await io.File(source).rename(destination);
  }

  /// Check if path is absolute
  static bool isAbsolutePath(String path) {
    return io.Platform.isWindows
        ? path.length > 2 && path[1] == ':'
        : path.startsWith('/');
  }

  /// Join paths
  static String joinPaths(String path1, String path2) {
    if (path1.endsWith(pathSeparator)) {
      return '$path1$path2';
    }
    return '$path1$pathSeparator$path2';
  }

  /// Get directory name from path
  static String getDirectoryName(String path) {
    final lastSeparator = path.lastIndexOf(pathSeparator);
    if (lastSeparator == -1) return '';
    return path.substring(0, lastSeparator);
  }

  /// Get file name from path
  static String getFileName(String path) {
    final lastSeparator = path.lastIndexOf(pathSeparator);
    if (lastSeparator == -1) return path;
    return path.substring(lastSeparator + 1);
  }

  /// Get file extension
  static String getFileExtension(String path) {
    final fileName = getFileName(path);
    final lastDot = fileName.lastIndexOf('.');
    if (lastDot == -1) return '';
    return fileName.substring(lastDot + 1);
  }

  /// Get file name without extension
  static String getFileNameWithoutExtension(String path) {
    final fileName = getFileName(path);
    final lastDot = fileName.lastIndexOf('.');
    if (lastDot == -1) return fileName;
    return fileName.substring(0, lastDot);
  }
}
