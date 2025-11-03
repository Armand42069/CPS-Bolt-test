import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/storage/storage_provider_factory.dart';
import '../../utils/constants.dart';
import '../../utils/logger.dart';
import '../../widgets/global_base_scaffold.dart';
import '../../widgets/image_upload_widget.dart';

/// Image upload screen for products
class ImageUploadScreen extends StatefulWidget {
  final UserModel currentUser;
  final String? itemId;

  const ImageUploadScreen({
    super.key,
    required this.currentUser,
    this.itemId,
  });

  @override
  State<ImageUploadScreen> createState() => _ImageUploadScreenState();
}

class _ImageUploadScreenState extends State<ImageUploadScreen> {
  List<String> _uploadedUrls = [];
  bool _isUploading = false;

  Future<void> _handleImageUpload(List<int> bytes, List<String> extensions) async {
    setState(() => _isUploading = true);

    try {
      final provider = await StorageProviderFactory.getProvider();
      final urls = <String>[];

      for (int i = 0; i < bytes.length; i++) {
        final fileName = 'product_${DateTime.now().millisecondsSinceEpoch}_$i.${extensions[i]}';
        final url = await provider.uploadFile(
          'product-images',
          fileName,
          bytes,
          contentType: 'image/${extensions[i]}',
        );
        urls.add(url);
      }

      setState(() {
        _uploadedUrls.addAll(urls);
        _isUploading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${urls.length} image(s) uploaded successfully')),
        );
      }
    } catch (e) {
      Logger.error('Error uploading images: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading images: $e')),
        );
      }
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GlobalBaseScaffold(
      title: 'Upload Images',
      currentUser: widget.currentUser,
      currentScreen: 'image_upload',
      body: ListView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Upload Product Images',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Upload up to 5 images for this product',
                    style: TextStyle(
                      color: AppConstants.textSecondaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  MultipleImageUploadWidget(
                    initialImageUrls: _uploadedUrls,
                    maxImages: 5,
                    onImagesSelected: (bytesList, extensions) {
                      _handleImageUpload(bytesList[0], extensions);
                    },
                  ),
                ],
              ),
            ),
          ),
          if (_uploadedUrls.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Uploaded Images',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._uploadedUrls.map((url) => _buildImageRow(url)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildImageRow(String url) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              url,
              width: 60,
              height: 60,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              url,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: AppConstants.errorColor),
            onPressed: () {
              setState(() {
                _uploadedUrls.remove(url);
              });
            },
          ),
        ],
      ),
    );
  }
}
