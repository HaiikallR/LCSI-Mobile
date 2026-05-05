import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:screenshot/screenshot.dart';
import 'package:flutter_http/controllers/speedtest_controller.dart';

class SpeedTestScreen extends StatelessWidget {
  SpeedTestScreen({super.key});

  final screenshotController = ScreenshotController();
  final GlobalKey _screenshotKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SpeedTestController>();

    return Screenshot(
      controller: screenshotController,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FA),
        appBar: AppBar(
          title: const Text("Speedtest Real-time"),
          backgroundColor: const Color(0xFF0046A0),
          elevation: 0,
        ),
        body: RepaintBoundary(
          key: _screenshotKey,
          child: Container(
            color: Colors.white,
            child: Obx(
              () => Column(
                children: [
                  // GAUGE METER SECTION
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF0046A0),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 250,
                          child: SfRadialGauge(
                            axes: <RadialAxis>[
                              RadialAxis(
                                minimum: 0,
                                maximum: 100,
                                showLabels: false,
                                showTicks: false,
                                axisLineStyle: const AxisLineStyle(
                                  thickness: 0.2,
                                  cornerStyle: CornerStyle.bothCurve,
                                  color: Colors.white24,
                                  thicknessUnit: GaugeSizeUnit.factor,
                                ),
                                pointers: <GaugePointer>[
                                  RangePointer(
                                    value: controller.downloadSpeed.value > 100
                                        ? 100
                                        : controller.downloadSpeed.value,
                                    width: 0.2,
                                    sizeUnit: GaugeSizeUnit.factor,
                                    cornerStyle: CornerStyle.bothCurve,
                                    gradient: const SweepGradient(
                                      colors: [Colors.cyan, Colors.white],
                                      stops: [0.25, 0.75],
                                    ),
                                  ),
                                  MarkerPointer(
                                    value: controller.downloadSpeed.value > 100
                                        ? 100
                                        : controller.downloadSpeed.value,
                                    markerType: MarkerType.circle,
                                    color: Colors.white,
                                  ),
                                ],
                                annotations: <GaugeAnnotation>[
                                  GaugeAnnotation(
                                    positionFactor: 0.1,
                                    widget: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          controller.downloadSpeed.value >= 0
                                              ? controller.downloadSpeed.value
                                                    .toStringAsFixed(1)
                                              : '0.0',
                                          style: const TextStyle(
                                            fontSize: 40,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const Text(
                                          'Mbps',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white70,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          controller.statusMessage.value.isNotEmpty
                              ? controller.statusMessage.value
                              : 'Siap Uji',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // STATS SECTION
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          "DOWNLOAD",
                          controller.downloadSpeed.value >= 0
                              ? "${controller.downloadSpeed.value.toStringAsFixed(1)}"
                              : "0.0",
                          Icons.download,
                          Colors.blue,
                        ),
                        _buildStatItem(
                          "UPLOAD",
                          controller.uploadSpeed.value >= 0
                              ? "${controller.uploadSpeed.value.toStringAsFixed(1)}"
                              : "0.0",
                          Icons.upload,
                          Colors.orange,
                        ),
                        _buildStatItem(
                          "PING",
                          controller.latency.value >= 0
                              ? "${controller.latency.value.toStringAsFixed(1)} ms"
                              : "0 ms",
                          Icons.router,
                          Colors.green,
                        ),
                      ],
                    ),
                  ),

                  // CONNECTION TYPE
                  if (controller.connectionType.value.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: 10,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue[200]!),
                        ),
                        child: Text(
                          'Connection: ${controller.connectionType.value}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),

                  // START BUTTONS (Full & Quick Test)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Full Speed Test Button
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: controller.isRunning.value
                                ? null
                                : () {
                                    controller.runSpeedTest();
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0046A0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              controller.isRunning.value
                                  ? "MENGUJI..."
                                  : "MULAI TES LENGKAP",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Quick Speed Test Button
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: OutlinedButton(
                            onPressed: controller.isRunning.value
                                ? null
                                : () {
                                    controller.runBasicSpeedTest();
                                  },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: const Color(0xFF0046A0),
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: Text(
                              controller.isRunning.value
                                  ? "MENGUJI..."
                                  : "MULAI TES CEPAT",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0046A0),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // NOTE SECTION
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      "Catatan : Hasil Speedtest ini dapat dijadikan bahan laporan.",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
