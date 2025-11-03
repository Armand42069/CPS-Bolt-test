import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../services/file_picker_service.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/helpers.dart';

/// Image upload widget
class ImageUploadWidget extends StatefulWidget {
  final String? initialImageUrl;
  final Function(Uint8List, String)? onImageSelected;
  final Function()? onImageRemoved;
  final double width;
  final double height;
  final bool allowMultiple;
  final int maxImages;

  const ImageUploadWidget({
    super.key,
    this.initialImageUrl,
    this.onImageSelected,
    this.onImageRemoved,
    this.width = 200,
    this.height = 200,
    this.allowMultiple = false,
    this.maxImages = 5,
  });

  @override
  State<ImageUploadWidget> createState() => _ImageUploadWidgetState();
}

class _ImageUploadWidgetState extends State<ImageUploadWidget> {
  final FilePickerService _filePickerService = FilePickerService();
  String? _imageUrl;
  Uint8List? _imageBytes;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _imageUrl = widget.initialImageUrl;
  }

  Future<void> _pickImage() async {
    try {
      setState(() => _isUploading = true);

      final result = await _filePickerService.pickImage();

      if (result != null) {
        setState(() {
          _imageBytes = result.bytes;
          _imageUrl = null;
        });

        if (widget.onImageSelected != null) {
          widget.onImageSelected!(result.bytes, result.extension);
        }

        Logger.info('Image selected: ${result.name}');
      }
    } catch (e) {
      Logger.error('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _removeImage() {
    setState(() {
      _imageUrl = null;
      _imageBytes = null;
    });

    if (widget.onImageRemoved != null) {
      widget.onImageRemoved!();
    }

    Logger.info('Image removed');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(
          color: Colors.grey.shade700,
          width: 2,
        ),
      ),
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    if (_isUploading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_imageBytes != null) {
      return _buildImagePreview(Image.memory(_imageBytes!, fit: BoxFit.cover));
    }

    if (_imageUrl != null) {
      return _buildImagePreview(
        Image.network(_imageUrl!, fit: BoxFit.cover),
      );
    }

    return _buildUploadPrompt();
  }

  Widget _buildImagePreview(Widget image) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius - 2),
          child: SizedBox(
            width: widget.width,
            height: widget.height,
            child: image,
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.white),
                onPressed: _pickImage,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.white),
                onPressed: _removeImage,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildUploadPrompt() {
    return InkWell(
      onTap: _pickImage,
      borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_upload,
              size: 48,
              color: AppConstants.textSecondaryColor,
            ),
            const SizedBox(height: 8),
            Text(
              'Upload Image',
              style: TextStyle(
                color: AppConstants.textSecondaryColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Click to browse',
              style: TextStyle(
                fontSize: 12,
                color: AppConstants.textDisabledColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Multiple image upload widget
class MultipleImageUploadWidget extends StatefulWidget {
  final List<String>? initialImageUrls;
  final Function(List<Uint8List>, List<String>)? onImagesSelected;
  final int maxImages;
  final double imageSize;

  const MultipleImageUploadWidget({
    super.key,
    this.initialImageUrls,
    this.onImagesSelected,
    this.maxImages = 5,
    this.imageSize = 120,
  });

  @override
  State<MultipleImageUploadWidget> createState() => _MultipleImageUploadWidgetState();
}

class _MultipleImageUploadWidgetState extends State<MultipleImageUploadWidget> {
  final FilePickerService _filePickerService = FilePickerService();
  final List<String> _imageUrls = [];
  final List<Uint8List> _imageBytes = [];
  final List<String> _extensions = [];
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialImageUrls != null) {
      _imageUrls.addAll(widget.initialImageUrls!);
    }
  }

  Future<void> _pickImages() async {
    if (_imageUrls.length + _imageBytes.length >= widget.maxImages) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Maximum ${widget.maxImages} images allowed')),
      );
      return;
    }

    try {
      setState(() => _isUploading = true);

      final results = await _filePickerService.pickMultipleImages(
        maxImages: widget.maxImages - (_imageUrls.length + _imageBytes.length),
      );

      if (results.isNotEmpty) {
        setState(() {
          for (final result in results) {
            _imageBytes.add(result.bytes);
            _extensions.add(result.extension);
          }
        });

        if (widget.onImagesSelected != null) {
          widget.onImagesSelected!(_imageBytes, _extensions);
        }

        Logger.info('${results.length} images selected');
      }
    } catch (e) {
      Logger.error('Error picking images: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking images: $e')),
        );
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  void _removeImage(int index) {
    setState(() {
      if (index < _imageUrls.length) {
        _imageUrls.removeAt(index);
      } else {
        final bytesIndex = index - _imageUrls.length;
        _imageBytes.removeAt(bytesIndex);
        _extensions.removeAt(bytesIndex);
      }
    });

    if (widget.onImagesSelected != null) {
      widget.onImagesSelected!(_imageBytes, _extensions);
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalImages = _imageUrls.length + _imageBytes.length;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        // Existing images
        for (int i = 0; i < _imageUrls.length; i++)
          _buildImageTile(
            Image.network(_imageUrls[i], fit: BoxFit.cover),
            i,
          ),
        
        // New images
        for (int i = 0; i < _imageBytes.length; i++)
          _buildImageTile(
            Image.memory(_imageBytes[i], fit: BoxFit.cover),
            _imageUrls.length + i,
          ),
        
        // Add button
        if (totalImages < widget.maxImages)
          _buildAddButton(),
      ],
    );
  }

  Widget _buildImageTile(Widget image, int index) {
    return Container(
      width: widget.imageSize,
      height: widget.imageSize,
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(color: Colors.grey.shade700),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius - 1),
            child: SizedBox(
              width: widget.imageSize,
              height: widget.imageSize,
              child: image,
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: IconButton(
              icon: const Icon(Icons.close, size: 18, color: Colors.white),
              onPressed: () => _removeImage(index),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
                padding: const EdgeInsets.all(4),
                minimumSize: const Size(24, 24),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton() {
    return Container(
      width: widget.imageSize,
      height: widget.imageSize,
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(
          color: Colors.grey.shade700,
          style: BorderStyle.solid,
        ),
      ),
      child: InkWell(
        onTap: _isUploading ? null : _pickImages,
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        child: _isUploading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate,
                    size: 32,
                    color: AppConstants.textSecondaryColor,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Add Image',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
