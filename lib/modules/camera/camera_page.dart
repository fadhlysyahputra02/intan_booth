import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';

import '../../data/models/project_model.dart';
import 'camera_controller.dart';

class CameraPage extends StatelessWidget {
  CameraPage({super.key});

  final Color primaryColor = const Color(0xFF1D5BFF);

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;
    late int projectId;

    // 1️⃣ Dari FramePreviewPage: arguments: int projectId
    if (args is int) {
      projectId = args;
      print("📥 CameraPage: args is int, projectId=$projectId");
    }
    // 2️⃣ Dari SettingCameraPage / FrameEditor: Map
    else if (args is Map<String, dynamic>) {
      projectId = args['projectId'] as int;
      print("📥 CameraPage: args is Map, projectId=$projectId");
    }
    // 3️⃣ Dari HomePage: ProjectModel
    else if (args is ProjectModel) {
      projectId = args.id as int;
      print("📥 CameraPage: args is ProjectModel, projectId=$projectId");
    } else {
      projectId = 0;
      print("⚠️ CameraPage: args tipe tidak dikenal: $args");
    }

    final controller = Get.put(CameraPageController(projectId));

    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (!controller.isInitialized.value ||
            controller.cameraController == null ||
            !controller.cameraController!.value.isInitialized) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        final camValue = controller.cameraController!.value;
        final previewSize = camValue.previewSize;

        return Stack(
          children: [
            // ====== CAMERA PREVIEW FULL COVER ======
            Positioned.fill(
              child: (previewSize == null)
                  ? CameraPreview(controller.cameraController!)
                  : FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: previewSize.height,
                        height: previewSize.width,
                        child: CameraPreview(controller.cameraController!),
                      ),
                    ),
            ),

            // ====== FLASH OVERLAY ======
            Obx(() {
              if (!controller.isFlashing.value) return const SizedBox();
              return Positioned.fill(
                child: Container(color: Colors.white.withOpacity(0.85)),
              );
            }),

            // ====== COUNTDOWN ======
            Obx(() {
              if (controller.countdownValue.value == 0) {
                return const SizedBox();
              }
              return Center(
                child: Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.6),
                      width: 1.2,
                    ),
                  ),
                  child: Text(
                    "${controller.countdownValue.value}",
                    style: const TextStyle(
                      fontSize: 80,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),

            // ====== OVERLAY ATAS & BAWAH ======
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // ---------- TOP BAR ----------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // BACK
                        InkWell(
                          onTap: () => Get.back(),
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white24,
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ),

                        // INFO BADGE
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white24,
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _smallChip(
                                icon: Icons.photo_camera_rounded,
                                label: "Shots",
                                value: "${controller.shots}",
                              ),
                              const SizedBox(width: 8),
                              _smallChip(
                                icon: Icons.timer_outlined,
                                label: "Timer",
                                value: "${controller.timer}s",
                              ),
                              const SizedBox(width: 8),
                              _smallChip(
                                icon: Icons.hourglass_empty_rounded,
                                label: "Delay",
                                value: "${controller.delay}s",
                              ),
                            ],
                          ),
                        ),

                        // SWITCH CAMERA
                        InkWell(
                          onTap: () => controller.toggleCamera(),
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white24,
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.cameraswitch_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // ---------- BOTTOM AREA ----------
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "Ketuk tombol untuk memulai sesi foto",
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () async {
                            await controller.takeMultipleShots();
                            Get.snackbar(
                              "Selesai",
                              "Semua foto berhasil diambil",
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: Colors.black87,
                              colorText: Colors.white,
                              margin: const EdgeInsets.all(12),
                              borderRadius: 12,
                            );
                          },
                          child: Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withOpacity(0.9),
                                width: 5,
                              ),
                            ),
                            child: Center(
                              child: Container(
                                width: 68,
                                height: 68,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: primaryColor.withOpacity(0.35),
                                      blurRadius: 16,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _smallChip({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 14),
        const SizedBox(width: 4),
        Text(
          "$label ",
          style: const TextStyle(color: Colors.white70, fontSize: 11),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
