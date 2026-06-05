import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/db/database_helper.dart';
import '../../data/models/edit_frame_model.dart';
import 'models/frame_slot.dart';
import '../setting_camera/setting_camera_page.dart';

class FrameEditorController extends GetxController {
  final int projectId;
  FrameEditorController(this.projectId);

  RxString projectName = "".obs;
  Rx<File?> importedFrame = Rx<File?>(null);
  RxString selectedLayout = "2x2".obs;
  RxList<FrameSlot> slots = <FrameSlot>[].obs;
  var canvasWidth = 600.0.obs;
  var canvasHeight = 800.0.obs;
  var canvasColor = Colors.white.obs;
  var selectedTool = "".obs;
  int? editFrameId;
  int repeatPerPhoto = 1;
  // zoom state
  final RxDouble zoom = 0.9.obs; // faktor 0.4 - 1.0
  final RxDouble baseScale = 0.0.obs; // diisi sekali dari page

  final layouts = ["2x1", "2x2", "2x3", "2x4"];

  @override
  void onInit() {
    super.onInit();
    loadEditorData();
  }

  static const List<Color> slotColors = [
    Color(0xFF4E7FFF),
    Color(0xFF3CBFAF),
    Color(0xFFF97373),
    Color(0xFFFFA726),
    Color.fromARGB(255, 255, 28, 194),
  ];

  void setZoom(double value) {
    zoom.value = value;
  }

  // ======================
  // LOAD EDIT FRAME
  // ======================
  Future<void> loadEditorData() async {
    final data = await DatabaseHelper.instance.getEditFrameByProject(projectId);

    if (data == null) {
      print("🟡 Tidak ada data frame editor untuk projectId: $projectId");
      return;
    }

    editFrameId = data.id;
    canvasWidth.value = data.canvasWidth;
    canvasHeight.value = data.canvasHeight;
    canvasColor.value = Color(data.canvasColorValue);

    if (data.framePath != null) importedFrame.value = File(data.framePath!);

    slots.value = data.slots;
    selectedLayout.value = "${slots.length} slots";
    print("🟢 Slots loaded: ${slots.length}");
  }

  // ======================
  // IMPORT FRAME IMAGE
  // ======================
  Future<void> importFrameImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      importedFrame.value = File(picked.path);

      final existing = await DatabaseHelper.instance.getEditFrameByProject(
        projectId,
      );

      if (existing == null) {
        final newModel = EditFrameModel(
          id: null,
          projectId: projectId,
          canvasWidth: canvasWidth.value,
          canvasHeight: canvasHeight.value,
          canvasColorValue: canvasColor.value.value,
          framePath: picked.path,
          slots: slots,
        );
        editFrameId = await DatabaseHelper.instance.saveEditFrame(newModel);
      } else {
        final updated = EditFrameModel(
          id: existing.id,
          projectId: projectId,
          canvasWidth: canvasWidth.value,
          canvasHeight: canvasHeight.value,
          canvasColorValue: canvasColor.value.value,
          framePath: picked.path,
          slots: slots,
        );
        await DatabaseHelper.instance.saveEditFrame(updated);
        editFrameId = existing.id;
      }
    }
  }

  // ======================
  // GENERATE SLOT LAYOUT
  // ======================
  void generateSlots(String layout) {
    slots.clear();

    final parts = layout.split("x");
    int cols = int.parse(parts[0]); // 2
    int rows = int.parse(parts[1]); // 1,2,3,4

    // total slot = rows * cols

    // 1 foto untuk 2 slot
    repeatPerPhoto = 2;

    double startX = 50;
    double startY = 60;
    double gapX = 120;
    double gapY = 160;

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        slots.add(
          FrameSlot(
            position: Offset(startX + (c * gapX), startY + (r * gapY)),
            size: const Size(100, 140),
          ),
        );
      }
    }

    selectedLayout.value = layout;
  }

  // ======================
  // SAVE EDIT FRAME
  // ======================
  Future<void> saveProjectLayout() async {
    final model = EditFrameModel(
      id: editFrameId,
      projectId: projectId,
      canvasWidth: canvasWidth.value,
      canvasHeight: canvasHeight.value,
      canvasColorValue: canvasColor.value.value,
      framePath: importedFrame.value?.path,
      slots: slots,
    );

    editFrameId = await DatabaseHelper.instance.saveEditFrame(model);
    Future.delayed(const Duration(milliseconds: 800), () {
      Get.to(() => SettingCameraPage(projectId: projectId));
    });
  }
}
