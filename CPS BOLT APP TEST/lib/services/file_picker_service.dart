import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/logger.dart';
import '../utils/platform_helper.dart';
import '../utils/constants.dart';

/// Service for picking files across platforms
class FilePickerService {
  final ImagePicker _imagePicker = ImagePicker();

  /// Pick a single image
  Future<PickedFileResult?> pickImage({
    ImageSource source = ImageSource.gallery,
    int maxWidth = 1920,
    int maxHeight = 1080,
    int imageQuality = 85,
  }) async {
    try {
      Logger.info('Picking image from ${source.name}');

      final XFile? image = await _imagePicker.pickImage(
        source: source,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: imageQuality,
      );

      if (image == null) {
        Logger.info('Image picking cancelled');
        return null;
      }

      final bytes = await image.readAsBytes();
      final extension = image.path.split('.').last.toLowerCase();

      // Validate file size
      if (bytes.length > AppConstants.maxImageSize) {
        throw Exception('Image size exceeds ${AppConstants.maxImageSize ~/ (1024 * 1024)}MB limit');
      }

      // Validate extension
      if (!AppConstants.allowedImageExtensions.contains(extension)) {
        throw Exception('Invalid image format. Allowed: ${AppConstants.allowedImageExtensions.join(", ")}');
      }

      Logger.info('Image picked successfully: ${image.name}');

      return PickedFileResult(
        name: image.name,
        path: image.path,
        bytes: bytes,
        extension: extension,
        mimeType: image.mimeType,
        size: bytes.length,
      );
    } catch (e) {
      Logger.error('Error picking image: $e');
      rethrow;
    }
  }

  /// Pick multiple images
  Future<List<PickedFileResult>> pickMultipleImages({
    int maxWidth = 1920,
    int maxHeight = 1080,
    int imageQuality = 85,
    int? maxImages,
  }) async {
    try {
      Logger.info('Picking multiple images');

      final List<XFile> images = await _imagePicker.pickMultiImage(
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: imageQuality,
      );

      if (images.isEmpty) {
        Logger.info('Image picking cancelled');
        return [];
      }

      // Limit number of images if specified
      final imagesToProcess = maxImages != null && images.length > maxImages
          ? images.take(maxImages).toList()
          : images;

      final results = <PickedFileResult>[];

      for (final image in imagesToProcess) {
        final bytes = await image.readAsBytes();
        final extension = image.path.split('.').last.toLowerCase();

        // Validate file size
        if (bytes.length > AppConstants.maxImageSize) {
          Logger.warning('Skipping ${image.name}: exceeds size limit');
          continue;
        }

        // Validate extension
        if (!AppConstants.allowedImageExtensions.contains(extension)) {
          Logger.warning('Skipping ${image.name}: invalid format');
          continue;
        }

        results.add(PickedFileResult(
          name: image.name,
          path: image.path,
          bytes: bytes,
          extension: extension,
          mimeType: image.mimeType,
          size: bytes.length,
        ));
      }

      Logger.info('Picked ${results.length} images successfully');
      return results;
    } catch (e) {
      Logger.error('Error picking multiple images: $e');
      rethrow;
    }
  }

  /// Pick a single file
  Future<PickedFileResult?> pickFile({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
  }) async {
    try {
      Logger.info('Picking file');

      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        Logger.info('File picking cancelled');
        return null;
      }

      final file = result.files.first;
      final bytes = file.bytes;

      if (bytes == null) {
        throw Exception('Could not read file bytes');
      }

      // Validate file size
      if (bytes.length > AppConstants.maxFileSize) {
        throw Exception('File size exceeds ${AppConstants.maxFileSize ~/ (1024 * 1024)}MB limit');
      }

      Logger.info('File picked successfully: ${file.name}');

      return PickedFileResult(
        name: file.name,
        path: file.path,
        bytes: bytes,
        extension: file.extension ?? '',
        mimeType: _getMimeType(file.extension ?? ''),
        size: bytes.length,
      );
    } catch (e) {
      Logger.error('Error picking file: $e');
      rethrow;
    }
  }

  /// Pick multiple files
  Future<List<PickedFileResult>> pickMultipleFiles({
    List<String>? allowedExtensions,
    FileType type = FileType.any,
    int? maxFiles,
  }) async {
    try {
      Logger.info('Picking multiple files');

      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: allowedExtensions,
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        Logger.info('File picking cancelled');
        return [];
      }

      // Limit number of files if specified
      final filesToProcess = maxFiles != null && result.files.length > maxFiles
          ? result.files.take(maxFiles).toList()
          : result.files;

      final results = <PickedFileResult>[];

      for (final file in filesToProcess) {
        final bytes = file.bytes;

        if (bytes == null) {
          Logger.warning('Skipping ${file.name}: could not read bytes');
          continue;
        }

        // Validate file size
        if (bytes.length > AppConstants.maxFileSize) {
          Logger.warning('Skipping ${file.name}: exceeds size limit');
          continue;
        }

        results.add(PickedFileResult(
          name: file.name,
          path: file.path,
          bytes: bytes,
          extension: file.extension ?? '',
          mimeType: _getMimeType(file.extension ?? ''),
          size: bytes.length,
        ));
      }

      Logger.info('Picked ${results.length} files successfully');
      return results;
    } catch (e) {
      Logger.error('Error picking multiple files: $e');
      rethrow;
    }
  }

  /// Pick image from camera (mobile only)
  Future<PickedFileResult?> pickImageFromCamera({
    int maxWidth = 1920,
    int maxHeight = 1080,
    int imageQuality = 85,
  }) async {
    if (!PlatformHelper.isMobile) {
      throw UnsupportedError('Camera is only available on mobile devices');
    }

    return pickImage(
      source: ImageSource.camera,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
    );
  }

  /// Get MIME type from extension
  String _getMimeType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'xls':
        return 'application/vnd.ms-excel';
      case 'xlsx':
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      default:
        return 'application/octet-stream';
    }
  }
}

/// Result of a file picking operation
class PickedFileResult {
  final String name;
  final String? path;
  final Uint8List bytes;
  final String extension;
  final String? mimeType;
  final int size;

  PickedFileResult({
    required this.name,
    this.path,
    required this.bytes,
    required this.extension,
    this.mimeType,
    required this.size,
  });

  /// Get human-readable file size
  String get sizeFormatted {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(2)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  /// Check if file is an image
  bool get isImage {
    return AppConstants.allowedImageExtensions.contains(extension.toLowerCase());
  }

  /// Check if file is a document
  bool get isDocument {
    return AppConstants.allowedDocumentExtensions.contains(extension.toLowerCase());
  }
}
