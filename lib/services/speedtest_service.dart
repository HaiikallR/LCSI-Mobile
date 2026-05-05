import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

// Speed test result model
class SpeedTestResult {
  final double downloadSpeed; // Mbps
  final double uploadSpeed; // Mbps
  final double latency; // ms
  final String connectionType;
  final DateTime timestamp;

  SpeedTestResult({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.latency,
    required this.connectionType,
    required this.timestamp,
  });

  @override
  String toString() =>
      'Download: ${downloadSpeed.toStringAsFixed(2)} Mbps\n'
      'Upload: ${uploadSpeed.toStringAsFixed(2)} Mbps\n'
      'Latency: ${latency.toStringAsFixed(2)} ms\n'
      'Connection: $connectionType\n'
      'Time: ${timestamp.toString()}';
}

class SpeedTestService {
  // Test URLs - multiple servers untuk fallback & accuracy
  final List<String> testUrls = [
    'https://speedtest.ftp.otenet.gr/files/test10Mb.db',
    'https://www.google.com',
    'https://speed.cloudflare.com/__down?bytes=10000000',
  ];

  final String testFileSize = '5000000'; // 5 MB for better accuracy
  final Duration timeout = Duration(seconds: 30);

  // Get connection type
  Future<String> _getConnectionType() async {
    final result = await Connectivity().checkConnectivity();

    switch (result) {
      case ConnectivityResult.mobile:
        return 'Mobile (LTE/4G/5G)';
      case ConnectivityResult.wifi:
        return 'WiFi';
      case ConnectivityResult.ethernet:
        return 'Ethernet';
      case ConnectivityResult.vpn:
        return 'VPN';
      case ConnectivityResult.bluetooth:
        return 'Bluetooth';
      case ConnectivityResult.none:
        return 'No Connection';
      default:
        return 'Unknown';
    }
  }

  // Test latency (ping)
  Future<double> _testLatency() async {
    try {
      final stopwatch = Stopwatch()..start();

      await http
          .head(
            Uri.parse('https://www.google.com'),
            headers: {'Connection': 'close'},
          )
          .timeout(Duration(seconds: 10));

      stopwatch.stop();
      return stopwatch.elapsedMilliseconds.toDouble();
    } catch (e) {
      print('Latency test error: $e');
      return 0;
    }
  }

  // Test download speed
  Future<double> _testDownloadSpeed() async {
    try {
      final stopwatch = Stopwatch()..start();

      final response = await http
          .get(
            Uri.parse(
              'https://speed.cloudflare.com/__down?bytes=$testFileSize',
            ),
            headers: {'Connection': 'close'},
          )
          .timeout(timeout);

      stopwatch.stop();

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes.length;
        final seconds = stopwatch.elapsedMilliseconds / 1000;
        if (seconds > 0) {
          final megabytes = bytes / (1024 * 1024);
          final mbps = (megabytes / seconds) * 8; // Convert to Mbps
          return mbps.clamp(0, double.infinity);
        }
      }
      return 0;
    } catch (e) {
      print('Download speed test error: $e');
      return 0;
    }
  }

  // Test upload speed
  Future<double> _testUploadSpeed() async {
    try {
      final stopwatch = Stopwatch()..start();

      // Create test data (~1 MB)
      final testData = List<int>.generate(1024 * 1024, (i) => i % 256);

      final response = await http
          .post(
            Uri.parse('https://httpbin.org/post'),
            body: testData,
            headers: {'Connection': 'close'},
          )
          .timeout(timeout);

      stopwatch.stop();

      if (response.statusCode == 200 || response.statusCode == 500) {
        final bytes = testData.length;
        final seconds = stopwatch.elapsedMilliseconds / 1000;
        if (seconds > 0) {
          final megabytes = bytes / (1024 * 1024);
          final mbps = (megabytes / seconds) * 8; // Convert to Mbps
          return mbps.clamp(0, double.infinity);
        }
      }
      return 0;
    } catch (e) {
      print('Upload speed test error: $e');
      return 0;
    }
  }

  // Main speed test function - Full test
  Future<SpeedTestResult> runSpeedTest({Function(String)? onProgress}) async {
    try {
      onProgress?.call('Checking connection...');
      final connectionType = await _getConnectionType();

      onProgress?.call('Testing latency...');
      final latency = await _testLatency();

      onProgress?.call('Testing download speed...');
      final downloadSpeed = await _testDownloadSpeed();

      onProgress?.call('Testing upload speed...');
      final uploadSpeed = await _testUploadSpeed();

      onProgress?.call('Test complete!');

      return SpeedTestResult(
        downloadSpeed: downloadSpeed,
        uploadSpeed: uploadSpeed,
        latency: latency,
        connectionType: connectionType,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      print('Speed test error: $e');
      onProgress?.call('Error: $e');
      rethrow;
    }
  }

  // Quick/Basic speed test - concurrent for faster results
  Future<SpeedTestResult> runBasicSpeedTest({
    Function(String)? onProgress,
  }) async {
    try {
      onProgress?.call('Checking connection...');
      final connectionType = await _getConnectionType();

      onProgress?.call('Running quick speed test...');

      // Run tests concurrently
      final results = await Future.wait<double>([
        _testLatency(),
        _testDownloadSpeed(),
        _testUploadSpeed(),
      ]);

      onProgress?.call('Test complete!');

      return SpeedTestResult(
        downloadSpeed: results[1],
        uploadSpeed: results[2],
        latency: results[0],
        connectionType: connectionType,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      print('Speed test error: $e');
      onProgress?.call('Error: $e');
      rethrow;
    }
  }
}
