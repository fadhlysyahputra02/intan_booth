import 'package:camera/camera.dart';
import 'package:get/get.dart';
import '../../data/db/database_helper.dart';
import '../../data/models/project_model.dart';

class CameraPageController extends GetxController {
  final int projectId;

  CameraPageController(this.projectId);

  CameraController? cameraController;
  RxBool isInitialized = false.obs;

  List<CameraDescription> cameras = [];
  RxInt currentCameraIndex = 0.obs;

  int shots = 1;
  int timer = 3;
  int delay = 1;

  // info dari layout (opsional)
  int totalSlots = 0;
  int repeatPerPhoto = 1;

  RxInt countdownValue = 0.obs;
  RxList<String> capturedImages = <String>[].obs;

  RxBool isFlashing = false.obs;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    print("🎯 CameraPageController.onInit, args = $args");

    if (args is ProjectModel) {
      print("   👉 dari Home (ProjectModel)");
      totalSlots = 0;
      repeatPerPhoto = 1;
    } else if (args is Map<String, dynamic>) {
      print("   👉 dari Map");
      print("   arg.projectId = ${args['projectId']}");
      print("   arg.totalSlots = ${args['totalSlots']}");
      print("   arg.repeatPerPhoto = ${args['repeatPerPhoto']}");

      totalSlots = args['totalSlots'] ?? 0;
      repeatPerPhoto = args['repeatPerPhoto'] ?? 1;
      if (repeatPerPhoto <= 0) repeatPerPhoto = 1;

      print("   ➜ totalSlots = $totalSlots, repeatPerPhoto = $repeatPerPhoto");

      if (totalSlots > 0) {
        final neededShots = (totalSlots / repeatPerPhoto).ceil();
        shots = neededShots;
        print("   ➜ shots dari layout = $shots");
      }
    }

    loadProjectSettings();
  }

  Future<void> loadProjectSettings() async {
    try {
      final project = await DatabaseHelper.instance.getProjectById(projectId);
      if (project != null) {
        timer = project.cameraTimer;
        delay = project.cameraDelay;

        // PENTING: jangan override shots kalau ada layout (totalSlots > 0)
        if (totalSlots == 0) {
          shots = project.cameraShots;
        }
      }
      await initCamera();
    } catch (e) {
      print("❌ Error load settings: $e");
    }
  }

  Future<void> initCamera() async {
    try {
      cameras = await availableCameras();

      if (cameras.isEmpty) {
        print("❌ Tidak ada kamera tersedia");
        isInitialized.value = false;
        return;
      }

      int defaultIndex = 0;
      for (int i = 0; i < cameras.length; i++) {
        if (cameras[i].lensDirection == CameraLensDirection.back) {
          defaultIndex = i;
          break;
        }
      }

      currentCameraIndex.value = defaultIndex;
      await _initCameraWithIndex(currentCameraIndex.value);
    } catch (e) {
      print("❌ Camera init error: $e");
      isInitialized.value = false;
    }
  }

  Future<void> _initCameraWithIndex(int index) async {
    try {
      if (cameraController != null) {
        await cameraController!.dispose();
      }

      final selectedCamera = cameras[index];

      cameraController = CameraController(
        selectedCamera,
        ResolutionPreset.max,
        enableAudio: false,
      );

      await cameraController!.initialize();
      isInitialized.value = true;

      print("✅ Kamera aktif: ${selectedCamera.lensDirection} index:$index");
    } catch (e) {
      print("❌ Gagal init camera index $index: $e");
      isInitialized.value = false;
    }
  }

  Future<void> toggleCamera() async {
    if (cameras.isEmpty) return;

    int nextIndex = (currentCameraIndex.value + 1) % cameras.length;

    isInitialized.value = false;
    currentCameraIndex.value = nextIndex;
    await _initCameraWithIndex(nextIndex);
  }

  Future<void> triggerFlash() async {
    isFlashing.value = true;
    await Future.delayed(const Duration(milliseconds: 120));
    isFlashing.value = false;
  }

  Future<XFile?> takePicture() async {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      return null;
    }

    try {
      final file = await cameraController!.takePicture();
      triggerFlash();
      return file;
    } catch (e) {
      print("❌ Camera error: $e");
      return null;
    }
  }

  Future<void> runCountdown(int seconds) async {
    for (int i = seconds; i > 0; i--) {
      countdownValue.value = i;
      await Future.delayed(const Duration(seconds: 1));
    }
    countdownValue.value = 0;
  }

  Future<void> takeMultipleShots() async {
    capturedImages.clear();

    print(
      "📸 takeMultipleShots() dipanggil. shots=$shots, repeatPerPhoto=$repeatPerPhoto, totalSlots=$totalSlots",
    );

    for (int i = 0; i < shots; i++) {
      if (timer > 0) await runCountdown(timer);

      final image = await takePicture();
      if (image != null) {
        capturedImages.add(image.path);
        print("📸 Foto tersimpan: ${image.path}");
      } else {
        print("❌ Gagal ambil foto ke-${i + 1}");
      }

      if (delay > 0 && i < shots - 1) {
        await Future.delayed(Duration(seconds: delay));
      }
    }

    if (capturedImages.isNotEmpty) {
      print(
        "➡️ Pergi ke /frame-preview "
        "projectId=$projectId, repeatPerPhoto=$repeatPerPhoto, totalFoto=${capturedImages.length}",
      );

      Get.offAndToNamed(
        "/frame-preview",
        arguments: {
          "projectId": projectId,
          "photos": capturedImages,
          "repeatPerPhoto": repeatPerPhoto,
        },
      );
    } else {
      Get.snackbar("Error", "Tidak ada foto yang berhasil diambil");
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }
}
