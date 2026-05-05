import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_http/controllers/download_gallery_controller.dart';

class DownloadGalleryWidget extends GetView<DownloadGalleryController> {
  final String imageUrl;
  final String? title;
  final VoidCallback? onDownloadComplete;

  const DownloadGalleryWidget({
    Key? key,
    required this.imageUrl,
    this.title,
    this.onDownloadComplete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(
          () => Card(
            elevation: 4,
            margin: EdgeInsets.all(16),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        title!,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                  // Preview Image
                  if (imageUrl.isNotEmpty)
                    Container(
                      width: double.infinity,
                      height: 200,
                      margin: EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.image_not_supported, size: 48),
                                SizedBox(height: 8),
                                Text('Failed to load image'),
                              ],
                            ),
                          );
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                      ),
                    ),

                  // Download Progress
                  if (controller.isDownloading.value)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Downloading...'),
                              Text(
                                '${(controller.downloadProgress.value * 100).toStringAsFixed(0)}%',
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: controller.downloadProgress.value,
                              minHeight: 6,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Status Message
                  if (controller.statusMessage.value.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Row(
                          children: [
                            if (controller.isDownloading.value)
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            else
                              Icon(
                                controller.statusMessage.value.contains(
                                      'successfully',
                                    )
                                    ? Icons.check_circle
                                    : controller.statusMessage.value.contains(
                                        'Error',
                                      )
                                    ? Icons.error
                                    : Icons.info,
                                color:
                                    controller.statusMessage.value.contains(
                                      'successfully',
                                    )
                                    ? Colors.green
                                    : controller.statusMessage.value.contains(
                                        'Error',
                                      )
                                    ? Colors.red
                                    : Colors.blue,
                              ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                controller.statusMessage.value,
                                style: TextStyle(fontSize: 12),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // Download Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: controller.isDownloading.value
                          ? null
                          : () async {
                              final success = await controller
                                  .downloadAndSaveImage(imageUrl);
                              if (success) {
                                onDownloadComplete?.call();
                              }
                            },
                      icon: Icon(Icons.download),
                      label: Text(
                        controller.isDownloading.value
                            ? 'Downloading...'
                            : 'Save to Gallery',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
