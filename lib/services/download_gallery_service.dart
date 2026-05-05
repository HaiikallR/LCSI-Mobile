import 'package:dio/dio.dart';
import 'package:gal/gal.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class DownloadGalleryService {
  final Dio _dio = Dio();

  DownloadGalleryService() {
    _dio.options.connectTimeout = Duration(seconds: 30);
    _dio.options.receiveTimeout = Duration(seconds: 30);
  }

  // Request storage permissions
  Future<bool> _requestStoragePermissions() async {
    try {
      var status = await Permission.photos.request();

      if (Platform.isAndroid) {
        // For Android 13+
        if (status.isGranted) {
          return true;
        } else if (status.isDenied) {
          status = await Permission.photos.request();
          return status.isGranted;
        } else if (status.isPermanentlyDenied) {
          openAppSettings();
          return false;
        }
      } else if (Platform.isIOS) {
        if (status.isGranted) {
          return true;
        } else if (status.isDenied) {
          status = await Permission.photos.request();
          return status.isGranted;
        } else if (status.isPermanentlyDenied) {
          openAppSettings();
          return false;
        }
      }

      return status.isGranted;
    } catch (e) {
      print('Permission error: $e');
      return false;
    }
  }

  // Download dan save image ke gallery
  Future<bool> downloadAndSaveImage(
    String imageUrl, {
    Function(int, int)? onReceiveProgress,
    Function(String)? onStatus,
  }) async {
    try {
      onStatus?.call('Requesting permissions...');
      final hasPermission = await _requestStoragePermissions();

      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      onStatus?.call('Downloading image...');

      // Get temporary directory
      final tempDir = await getTemporaryDirectory();
      final fileName =
          DateTime.now().millisecondsSinceEpoch.toString() + '.jpg';
      final filePath = '${tempDir.path}/$fileName';

      // Download file
      await _dio.download(
        imageUrl,
        filePath,
        onReceiveProgress: onReceiveProgress,
      );

      onStatus?.call('Saving to gallery...');

      // Save to gallery using gal package
      await Gal.putImage(filePath);

      onStatus?.call('Image saved successfully!');

      // Delete temporary file
      File(filePath).deleteSync();

      return true;
    } on DioException catch (e) {
      print('Download error: ${e.message}');
      onStatus?.call('Download failed: ${e.message}');
      return false;
    } catch (e) {
      print('Save error: $e');
      onStatus?.call('Error: $e');
      return false;
    }
  }

  // Download multiple images
  Future<bool> downloadMultipleImages(
    List<String> imageUrls, {
    Function(int, int)? onProgress,
    Function(String)? onStatus,
  }) async {
    try {
      onStatus?.call('Requesting permissions...');
      final hasPermission = await _requestStoragePermissions();

      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      int completed = 0;

      for (String url in imageUrls) {
        try {
          onStatus?.call(
            'Downloading image ${completed + 1}/${imageUrls.length}...',
          );

          final tempDir = await getTemporaryDirectory();
          final fileName =
              DateTime.now().millisecondsSinceEpoch.toString() + '.jpg';
          final filePath = '${tempDir.path}/$fileName';

          await _dio.download(url, filePath, onReceiveProgress: onProgress);

          await Gal.putImage(filePath);
          File(filePath).deleteSync();

          completed++;
        } catch (e) {
          print('Error downloading $url: $e');
        }
      }

      onStatus?.call('All images saved! ($completed/${imageUrls.length})');
      return true;
    } catch (e) {
      print('Batch download error: $e');
      onStatus?.call('Error: $e');
      return false;
    }
  }

  // Download file to app cache
  Future<String?> downloadFile(
    String fileUrl, {
    String? fileName,
    Function(int, int)? onReceiveProgress,
  }) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final name = fileName ?? DateTime.now().millisecondsSinceEpoch.toString();
      final filePath = '${appDir.path}/$name';

      await _dio.download(
        fileUrl,
        filePath,
        onReceiveProgress: onReceiveProgress,
      );

      return filePath;
    } on DioException catch (e) {
      print('Download error: ${e.message}');
      return null;
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }
}
