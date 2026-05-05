import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_http/controllers/speedtest_controller.dart';

class SpeedTestWidget extends GetView<SpeedTestController> {
  const SpeedTestWidget({Key? key}) : super(key: key);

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
                  Text(
                    'Internet Speed Test',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 16),

                  // Connection Type
                  if (controller.connectionType.value.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Connection Type:'),
                          Text(
                            controller.connectionType.value,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),

                  // Download Speed
                  if (controller.downloadSpeed.value > 0)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Download Speed:'),
                              Text(
                                '${controller.downloadSpeed.value.toStringAsFixed(2)} Mbps',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // Upload Speed
                  if (controller.uploadSpeed.value > 0)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Upload Speed:'),
                          Text(
                            '${controller.uploadSpeed.value.toStringAsFixed(2)} Mbps',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Latency
                  if (controller.latency.value > 0)
                    Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Latency (Ping):'),
                          Text(
                            '${controller.latency.value.toStringAsFixed(2)} ms',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Status Message
                  if (controller.statusMessage.value.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Row(
                        children: [
                          if (controller.isRunning.value)
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            Icon(
                              controller.downloadSpeed.value > 0
                                  ? Icons.check_circle
                                  : Icons.info,
                              color: controller.downloadSpeed.value > 0
                                  ? Colors.green
                                  : Colors.grey,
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

                  SizedBox(height: 16),

                  // Test Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: controller.isRunning.value
                          ? null
                          : () => controller.runSpeedTest(),
                      icon: Icon(Icons.speed),
                      label: Text(
                        controller.isRunning.value
                            ? 'Testing...'
                            : 'Start Speed Test',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),

                  if (controller.downloadSpeed.value > 0) ...[
                    SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: controller.reset,
                        icon: Icon(Icons.refresh),
                        label: Text('Reset'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
