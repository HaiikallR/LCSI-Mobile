import 'package:get/get.dart';
import 'package:flutter_http/services/download_gallery_service.dart';

class DownloadGalleryController extends GetxController {
  final downloadGalleryService = DownloadGalleryService();

  var isDownloading = false.obs;
  var downloadProgress = 0.0.obs;
  var statusMessage = ''.obs;
  var downloadedCount = 0.obs;
  var totalCount = 0.obs;

  Future<bool> downloadAndSaveImage(
    String imageUrl, {
    String? customFileName,
  }) async {
    try {
      isDownloading.value = true;
      statusMessage.value = 'Preparing download...';
      downloadProgress.value = 0;

      final success = await downloadGalleryService.downloadAndSaveImage(
        imageUrl,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            downloadProgress.value = received / total;
          }
        },
        onStatus: (status) {
          statusMessage.value = status;
          update();
        },
      );

      if (success) {
        statusMessage.value = 'Image saved to gallery!';
        downloadedCount.value++;
      } else {
        statusMessage.value = 'Failed to save image';
      }

      return success;
    } catch (e) {
      statusMessage.value = 'Error: $e';
      print('Download error: $e');
      return false;
    } finally {
      isDownloading.value = false;
    }
  }

  Future<bool> downloadMultipleImages(List<String> imageUrls) async {
    try {
      isDownloading.value = true;
      downloadedCount.value = 0;
      totalCount.value = imageUrls.length;
      statusMessage.value = 'Starting batch download...';
      downloadProgress.value = 0;

      final success = await downloadGalleryService.downloadMultipleImages(
        imageUrls,
        onProgress: (received, total) {
          if (total != -1) {
            downloadProgress.value = received / total;
          }
        },
        onStatus: (status) {
          statusMessage.value = status;
          update();
        },
      );

      return success;
    } catch (e) {
      statusMessage.value = 'Error: $e';
      print('Batch download error: $e');
      return false;
    } finally {
      isDownloading.value = false;
    }
  }

  Future<String?> downloadFile(
    String fileUrl, {
    String? fileName,
  }) async {
    try {
      isDownloading.value = true;
      statusMessage.value = 'Downloading file...';
      downloadProgress.value = 0;

      final filePath = await downloadGalleryService.downloadFile(
        fileUrl,
        fileName: fileName,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            downloadProgress.value = received / total;
          }
        },
      );

      if (filePath != null) {
        statusMessage.value = 'File saved: $filePath';
      } else {
        statusMessage.value = 'Failed to download file';
      }

      return filePath;
    } catch (e) {
      statusMessage.value = 'Error: $e';
      print('File download error: $e');
      return null;
    } finally {
      isDownloading.value = false;
    }
  }

  void resetProgress() {
    downloadProgress.value = 0;
    statusMessage.value = '';
    downloadedCount.value = 0;
    totalCount.value = 0;
  }
}
