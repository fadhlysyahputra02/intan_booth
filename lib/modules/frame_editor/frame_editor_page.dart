import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'package:intanbooth/modules/setting_camera/setting_camera_page.dart';
import 'frame_editor_controller.dart';

class FrameEditorPage extends StatefulWidget {
  const FrameEditorPage({super.key});

  @override
  State<FrameEditorPage> createState() => _FrameEditorPageState();
}

class _FrameEditorPageState extends State<FrameEditorPage> {
  final FrameEditorController controller = Get.find<FrameEditorController>();

  static const double canvasWidthCm = 10.2;
  static const double canvasHeightCm = 15.2;

  // batas zoom (dalam faktor dari baseScale)
  static const double minZoomFactor = 0.4; // bisa di-zoom out 40% dari portrait
  static const double maxZoomFactor = 1.0; // zoom-in maksimum = ukuran portrait

  @override
  @override
  void initState() {
    super.initState();
    // SystemChrome.setPreferredOrientations([
    //   DeviceOrientation.portraitUp,
    //   DeviceOrientation.portraitDown,
    // ]);
  }

  @override
  void dispose() {
    // SystemChrome.setPreferredOrientations([
    //   DeviceOrientation.portraitUp,
    //   DeviceOrientation.landscapeLeft,
    //   DeviceOrientation.landscapeRight,
    //   DeviceOrientation.portraitDown,
    // ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.6,
        centerTitle: false,
        titleSpacing: 16,
        title: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.projectName.value,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(0xFF111827),
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              const Text(
                "Canvas 10.2 × 15.2 cm",
                style: TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: const Color(0xFF1D4ED8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              onPressed: () async {
                await controller.saveProjectLayout();

                final totalSlots = controller.slots.length;
                final repeatPerPhoto = controller.repeatPerPhoto;
                final layout = controller.selectedLayout.value;

                Get.to(
                  SettingCameraPage(projectId: controller.projectId),
                  arguments: {
                    'projectId': controller.projectId,
                    'totalSlots': totalSlots,
                    'repeatPerPhoto': repeatPerPhoto,
                    'layout': layout,
                  },
                );
              },
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text(
                "Lanjut",
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 12),

          // Judul kecil di atas canvas
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: const [
                Icon(Icons.layers_outlined, size: 18, color: Color(0xFF6B7280)),
                SizedBox(width: 6),
                Text(
                  "Editor Frame",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // =========================
          // FIXED CANVAS WRAPPER
          // =========================
          Expanded(
            child: Center(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _fixedCanvasArea(orientation),
              ),
            ),
          ),

          // ======= SLIDER ZOOM: hanya muncul saat BUKAN portrait =======
          if (orientation == Orientation.landscape)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 8),
              child: Obx(() {
                // pastikan selalu di-clamp ke 0.4–0.7
                final zoomFactor = controller.zoom.value.clamp(0.4, 0.7);
                if (zoomFactor != controller.zoom.value) {
                  controller.zoom.value = zoomFactor;
                }

                return Row(
                  children: [
                    const Icon(
                      Icons.zoom_out,
                      size: 18,
                      color: Color(0xFF6B7280),
                    ),
                    Expanded(
                      child: Slider(
                        value: zoomFactor,
                        min: 0.4,
                        max: 0.7, // ⬅️ mentok 0.7
                        divisions: 6,
                        label: "${(zoomFactor * 100).toStringAsFixed(0)}%",
                        onChanged: (v) {
                          controller.zoom.value = v;
                        },
                      ),
                    ),
                    const Icon(
                      Icons.zoom_in,
                      size: 18,
                      color: Color(0xFF6B7280),
                    ),
                  ],
                );
              }),
            ),

          // ============================
          // BOTTOM TOOL BAR (2 tombol)
          // ============================
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _toolButton(
                  icon: Icons.photo_library_rounded,
                  label: "Import Frame",
                  onTap: () => controller.importFrameImage(),
                ),
                _toolButton(
                  icon: Icons.grid_view_rounded,
                  label: "Pilih Layout",
                  onTap: () => _openLayoutModal(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // FIXED CANVAS (konstan 10.2 x 15.2 cm + zoom dari controller)
  // ==========================================================
  Widget _fixedCanvasArea(Orientation orientation) {
    const double cmToPixel = 37.8;
    final double canvasWidthPx = canvasWidthCm * cmToPixel;
    final double canvasHeightPx = canvasHeightCm * cmToPixel;

    // hitung baseScale (supaya tinggi canvas muat ±50% layar)
    final media = MediaQuery.of(context);
    final double availableHeight = media.size.height * 0.7;
    final double baseScale = availableHeight / canvasHeightPx;

    // simpan baseScale ke controller sekali
    if (controller.baseScale.value == 0) {
      controller.baseScale.value = baseScale;
      controller.zoom.value = 0.7; // nilai awal untuk landscape
    }

    return Obx(() {
      // kalau PORTRAIT → zoomFactor = 1 (full baseScale)
      // kalau LANDSCAPE → zoom dari slider (0.4–1.0)
      final zoomFactor = orientation == Orientation.portrait
          ? 1
          : controller.zoom.value.clamp(0.4, 0.7);

      final double scale = controller.baseScale.value * zoomFactor;

      final double finalWidth = canvasWidthPx * scale;
      final double finalHeight = canvasHeightPx * scale;

      return SizedBox(
        width: finalWidth,
        height: finalHeight,
        child: Stack(
          children: [
            // FRAME IMAGE
            Obx(() {
              final img = controller.importedFrame.value;
              if (img == null) {
                return Container(color: controller.canvasColor.value);
              }
              return Positioned.fill(
                child: Image.file(File(img.path), fit: BoxFit.cover),
              );
            }),

            // SLOTS
            Obx(() {
              return Stack(
                children: controller.slots.asMap().entries.map((entry) {
                  final index = entry.key;
                  final slot = entry.value;
                  final color =
                      FrameEditorController.slotColors[(index ~/ 2) %
                          FrameEditorController.slotColors.length];

                  final scaledLeft = slot.position.dx * scale;
                  final scaledTop = slot.position.dy * scale;
                  final scaledWidth = slot.size.width * scale;
                  final scaledHeight = slot.size.height * scale;

                  const edgeHitSize = 32.0;

                  return Positioned(
                    left: scaledLeft,
                    top: scaledTop,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onPanUpdate: (d) {
                            slot.position += d.delta / scale;
                            controller.slots.refresh();
                          },
                          child: Container(
                            width: scaledWidth,
                            height: scaledHeight,
                            decoration: BoxDecoration(
                              border: Border.all(color: color, width: 2),
                              color: color.withOpacity(1),
                            ),
                            child: Center(
                              child: Image.asset(
                                'assets/vector.png',
                                fit: BoxFit.contain,
                                width: scaledWidth * 0.5,
                                height: scaledHeight * 0.5,
                              ),
                            ),
                          ),
                        ),
                        // ========= LEFT EDGE =========
                        Positioned(
                          left: -edgeHitSize / 2,
                          top: edgeHitSize,
                          bottom: edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta.dx / scale;
                              final newWidth = (slot.size.width - delta)
                                  .clamp(20, 3000)
                                  .toDouble();
                              final usedDx = slot.size.width - newWidth;

                              slot.size = Size(newWidth, slot.size.height);
                              slot.position += Offset(usedDx, 0);

                              controller.slots.refresh();
                            },
                            child: const SizedBox(width: edgeHitSize),
                          ),
                        ),

                        // ========= RIGHT EDGE =========
                        Positioned(
                          right: -edgeHitSize / 2,
                          top: edgeHitSize,
                          bottom: edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta.dx / scale;
                              final newWidth = (slot.size.width + delta)
                                  .clamp(20, 3000)
                                  .toDouble();

                              slot.size = Size(newWidth, slot.size.height);
                              controller.slots.refresh();
                            },
                            child: const SizedBox(width: edgeHitSize),
                          ),
                        ),

                        // ========= TOP EDGE =========
                        Positioned(
                          top: -edgeHitSize / 2,
                          left: edgeHitSize,
                          right: edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta.dy / scale;
                              final newHeight = (slot.size.height - delta)
                                  .clamp(20, 3000)
                                  .toDouble();
                              final usedDy = slot.size.height - newHeight;

                              slot.size = Size(slot.size.width, newHeight);
                              slot.position += Offset(0, usedDy);

                              controller.slots.refresh();
                            },
                            child: const SizedBox(height: edgeHitSize),
                          ),
                        ),

                        // ========= BOTTOM EDGE =========
                        Positioned(
                          bottom: -edgeHitSize / 2,
                          left: edgeHitSize,
                          right: edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta.dy / scale;
                              final newHeight = (slot.size.height + delta)
                                  .clamp(20, 3000)
                                  .toDouble();

                              slot.size = Size(slot.size.width, newHeight);
                              controller.slots.refresh();
                            },
                            child: const SizedBox(height: edgeHitSize),
                          ),
                        ),

                        // ========= CORNER: TOP-LEFT =========
                        Positioned(
                          left: -edgeHitSize,
                          top: -edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta / scale;

                              final newWidth = (slot.size.width - delta.dx)
                                  .clamp(20, 3000)
                                  .toDouble();
                              final newHeight = (slot.size.height - delta.dy)
                                  .clamp(20, 3000)
                                  .toDouble();

                              final usedDx = slot.size.width - newWidth;
                              final usedDy = slot.size.height - newHeight;

                              slot.size = Size(newWidth, newHeight);
                              slot.position += Offset(usedDx, usedDy);

                              controller.slots.refresh();
                            },
                            child: const SizedBox(
                              width: edgeHitSize * 2,
                              height: edgeHitSize * 2,
                            ),
                          ),
                        ),

                        // ========= CORNER: TOP-RIGHT =========
                        Positioned(
                          right: -edgeHitSize,
                          top: -edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta / scale;

                              final newWidth = (slot.size.width + delta.dx)
                                  .clamp(20, 3000)
                                  .toDouble();
                              final newHeight = (slot.size.height - delta.dy)
                                  .clamp(20, 3000)
                                  .toDouble();

                              final usedDy = slot.size.height - newHeight;

                              slot.size = Size(newWidth, newHeight);
                              slot.position += Offset(0, usedDy);

                              controller.slots.refresh();
                            },
                            child: const SizedBox(
                              width: edgeHitSize * 2,
                              height: edgeHitSize * 2,
                            ),
                          ),
                        ),

                        // ========= CORNER: BOTTOM-LEFT =========
                        Positioned(
                          left: -edgeHitSize,
                          bottom: -edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta / scale;

                              final newWidth = (slot.size.width - delta.dx)
                                  .clamp(20, 3000)
                                  .toDouble();
                              final newHeight = (slot.size.height + delta.dy)
                                  .clamp(20, 3000)
                                  .toDouble();

                              final usedDx = slot.size.width - newWidth;

                              slot.size = Size(newWidth, newHeight);
                              slot.position += Offset(usedDx, 0);

                              controller.slots.refresh();
                            },
                            child: const SizedBox(
                              width: edgeHitSize * 2,
                              height: edgeHitSize * 2,
                            ),
                          ),
                        ),

                        // ========= CORNER: BOTTOM-RIGHT =========
                        Positioned(
                          right: -edgeHitSize,
                          bottom: -edgeHitSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.translucent,
                            onPanUpdate: (details) {
                              final delta = details.delta / scale;

                              final newWidth = (slot.size.width + delta.dx)
                                  .clamp(20, 3000)
                                  .toDouble();
                              final newHeight = (slot.size.height + delta.dy)
                                  .clamp(20, 3000)
                                  .toDouble();

                              slot.size = Size(newWidth, newHeight);
                              controller.slots.refresh();
                            },
                            child: const SizedBox(
                              width: edgeHitSize * 2,
                              height: edgeHitSize * 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      );
    });
  }

  // ================================
  // BUTTON
  // ================================
  Widget _toolButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 120,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: const Color(0xFF1D4ED8)),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2933),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // MODAL LAYOUT
  // ==========================================================
  void _openLayoutModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF1F5F9),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.4,
          minChildSize: 0.25,
          maxChildSize: 0.85,
          expand: false,
          builder: (context, scroll) {
            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  "Pilih Layout",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Pilih pola slot foto yang ingin digunakan.",
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    controller: scroll,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    children: [
                      ...controller.layouts.map((layout) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Obx(() {
                            final isSelected =
                                controller.selectedLayout.value == layout;
                            return ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: CircleAvatar(
                                radius: 18,
                                backgroundColor: isSelected
                                    ? const Color(0xFF1D4ED8)
                                    : const Color(0xFFE5E7EB),
                                child: Icon(
                                  Icons.grid_view_rounded,
                                  size: 18,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF4B5563),
                                ),
                              ),
                              title: Text(
                                layout,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: Radio<String>(
                                value: layout,
                                groupValue: controller.selectedLayout.value,
                                onChanged: (v) {
                                  if (v == null) return;
                                  controller.selectedLayout.value = v;
                                  controller.generateSlots(v);
                                  Get.back();
                                },
                              ),
                              onTap: () {
                                controller.selectedLayout.value = layout;
                                controller.generateSlots(layout);
                                Get.back();
                              },
                            );
                          }),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
