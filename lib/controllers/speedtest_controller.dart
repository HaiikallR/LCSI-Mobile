import 'package:get/get.dart';
import 'package:flutter_http/services/speedtest_service.dart';

class SpeedTestController extends GetxController {
  final speedTestService = SpeedTestService();

  var isRunning = false.obs;
  var statusMessage = ''.obs;
  var downloadSpeed = 0.0.obs;
  var uploadSpeed = 0.0.obs;
  var latency = 0.0.obs;
  var connectionType = ''.obs;

  // Full speed test
  Future<void> runSpeedTest() async {
    try {
      isRunning.value = true;
      statusMessage.value = 'Starting speed test...';
      downloadSpeed.value = 0;
      uploadSpeed.value = 0;
      latency.value = 0;

      final result = await speedTestService.runSpeedTest(
        onProgress: (message) {
          statusMessage.value = message;
          update();
        },
      );

      downloadSpeed.value = result.downloadSpeed;
      uploadSpeed.value = result.uploadSpeed;
      latency.value = result.latency;
      connectionType.value = result.connectionType;
      statusMessage.value = 'Speed test completed!';

      print('Speed Test Result:\n$result');
    } catch (e) {
      statusMessage.value = 'Error: $e';
      print('Speed test error: $e');
    } finally {
      isRunning.value = false;
    }
  }

  // Quick/Basic speed test (concurrent - faster)
  Future<void> runBasicSpeedTest() async {
    try {
      isRunning.value = true;
      statusMessage.value = 'Starting quick speed test...';
      downloadSpeed.value = 0;
      uploadSpeed.value = 0;
      latency.value = 0;

      final result = await speedTestService.runBasicSpeedTest(
        onProgress: (message) {
          statusMessage.value = message;
          update();
        },
      );

      downloadSpeed.value = result.downloadSpeed;
      uploadSpeed.value = result.uploadSpeed;
      latency.value = result.latency;
      connectionType.value = result.connectionType;
      statusMessage.value = 'Quick speed test completed!';

      print('Quick Speed Test Result:\n$result');
    } catch (e) {
      statusMessage.value = 'Error: $e';
      print('Speed test error: $e');
    } finally {
      isRunning.value = false;
    }
  }

  void reset() {
    statusMessage.value = '';
    downloadSpeed.value = 0;
    uploadSpeed.value = 0;
    latency.value = 0;
    connectionType.value = '';
  }
}
