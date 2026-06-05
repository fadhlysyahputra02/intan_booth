import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../common/snackbar_helper.dart';
import '../../data/db/database_helper.dart';
import '../../data/models/edit_frame_model.dart';
import '../../data/models/project_model.dart';
import 'frame_preview_controller.dart';

class FramePreviewPage extends StatefulWidget {
  const FramePreviewPage({super.key});

  @override
  State<FramePreviewPage> createState() => _FramePreviewPageState();
}

class _FramePreviewPageState extends State<FramePreviewPage> {
  final FramePreviewController _frameController = Get.put(
    FramePreviewController(),
  );
  EditFrameModel? data;
  late int projectId;
  late List<String> photos;
  int repeatPerPhoto = 1;

  final GlobalKey _previewKey = GlobalKey();

  // Ukuran canvas fix (sama dengan editor)
  static const double canvasWidthCm = 10.2;
  static const double canvasHeightCm = 15.2;
  static const double cmToPixel = 37.8;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments;

    if (args is Map<String, dynamic>) {
      projectId = args["projectId"] as int;
      photos = List<String>.from(args["photos"] ?? []);
      repeatPerPhoto = args["repeatPerPhoto"] is int
          ? args["repeatPerPhoto"]
          : 1;
      if (repeatPerPhoto <= 0) repeatPerPhoto = 1;
    } else if (args is ProjectModel) {
      projectId = args.id!;
      photos = List<String>.from(args.finalPhotos ?? []);
      repeatPerPhoto = 2;
    } else {
      projectId = 0;
      photos = [];
      repeatPerPhoto = 1;
    }

    _loadPreview();
  }

  Future<void> _loadPreview() async {
    final loaded = await DatabaseHelper.instance.getEditFrameByProject(
      projectId,
    );
    setState(() {
      data = loaded;

      if (data != null && photos.isNotEmpty) {
        final slotCount = data!.slots.length;
        final inferred = slotCount ~/ photos.length;
        if (inferred > 0 && slotCount % photos.length == 0) {
          repeatPerPhoto = inferred;
        }
      }
    });
  }

  Future<void> _saveFinalToProject() async {
    final project = await DatabaseHelper.instance.getProjectById(projectId);
    if (project == null) {
      AppSnackBar.error("Error", "Project tidak ditemukan");
      return;
    }

    final updated = project.copyWith(finalPhotos: photos);
    await DatabaseHelper.instance.updateProject(updated);

    AppSnackBar.success("Tersimpan", "Hasil frame disimpan ke project");
    Get.offAllNamed('/home');
  }

  void _onSharePressed() => _frameController.captureAndShare(_previewKey);
  void _onSaveToGalleryPressed() =>
      _frameController.captureAndSave(_previewKey);
  void _onAirdropPressed() => _frameController.shareFrame(_previewKey, context);
  void _onPrintPressed() =>
      AppSnackBar.error("Print", "Fitur print belum diimplementasikan");

  Widget _buildActionIcon({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white24, width: 1),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (data == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final canvasWidthPx = canvasWidthCm * cmToPixel;
    final canvasHeightPx = canvasHeightCm * cmToPixel;

    final maxWidth = MediaQuery.of(context).size.width;
    final availableHeight = MediaQuery.of(context).size.height * 0.8;
    final scaleX = maxWidth / canvasWidthPx;
    final scaleY = availableHeight / canvasHeightPx;
    final scale = scaleX < scaleY ? scaleX : scaleY;
    final displayedWidth = canvasWidthPx * scale;
    final displayedHeight = canvasHeightPx * scale;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Preview Frame"),
        backgroundColor: Colors.black,
      ),
      backgroundColor: Colors.black,
      body: Center(
        child: RepaintBoundary(
          key: _previewKey,
          child: SizedBox(
            width: displayedWidth,
            height: displayedHeight,
            child: Stack(
              children: [
                if (data!.framePath != null)
                  Positioned.fill(
                    child: Image.file(
                      File(data!.framePath!),
                      fit: BoxFit.cover,
                    ),
                  ),
                ...data!.slots.asMap().entries.map((entry) {
                  final index = entry.key;
                  final slot = entry.value;

                  final left = slot.position.dx * scale;
                  final top = slot.position.dy * scale;
                  final w = slot.size.width * scale;
                  final h = slot.size.height * scale;

                  final int photoIndex = index ~/ repeatPerPhoto;

                  return Positioned(
                    left: left,
                    top: top,
                    width: w,
                    height: h,
                    child: (photoIndex >= 0 && photoIndex < photos.length)
                        ? ClipRRect(
                            child: Image.file(
                              File(photos[photoIndex]),
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(color: Colors.white.withOpacity(0.2)),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        color: Colors.black,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildActionIcon(
                  icon: Icons.airplanemode_active,
                  label: "Bagikan",
                  onTap: _onAirdropPressed,
                ),
                _buildActionIcon(
                  icon: Icons.photo_library_outlined,
                  label: "Simpan",
                  onTap: _onSaveToGalleryPressed,
                ),
                _buildActionIcon(
                  icon: Icons.print,
                  label: "Print",
                  onTap: _onPrintPressed,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Get.offNamed(
                        '/camera',
                        arguments: {
                          'projectId': projectId,
                          'totalSlots': data?.slots.length ?? 0,
                          'repeatPerPhoto': repeatPerPhoto,
                        },
                      );
                    },
                    child: const Text("Ulangi Foto"),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: _saveFinalToProject,
                    child: const Text("Simpan Project"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
