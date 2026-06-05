import 'package:get/get.dart';
import '../../common/snackbar_helper.dart';
import '../../data/db/database_helper.dart';
import '../../data/models/project_model.dart';

class SettingCameraController extends GetxController {
  final int projectId;

  SettingCameraController(this.projectId);

  ProjectModel? project;

  RxInt shots = 1.obs;
  RxInt timer = 3.obs;
  RxInt delay = 1.obs;

  int repeatPerPhoto = 1;

  @override
  void onInit() {
    super.onInit();
    loadProject();
  }

  // kalau masih mau load timer & delay dari DB, boleh
  Future<void> loadProject() async {
    project = await DatabaseHelper.instance.getProjectById(projectId);

    if (project != null) {
      // ❗ shots TIDAK kita ambil dari DB, biar tetap pakai dari layout
      timer.value = project!.cameraTimer;
      delay.value = project!.cameraDelay;

      print("📸 Load Camera Settings (tanpa override shots):");
      print("Shots (current) : ${shots.value}");
      print("Timer           : ${timer.value}");
      print("Delay           : ${delay.value}");
    }
  }

  // dipanggil dari SettingCameraPage untuk set nilai awal dari layout
  void setInitialShots(int value) {
    shots.value = value;
  }

  Future<void> saveSettings() async {
    if (project == null) return;

    final updated = project!.copyWith(
      cameraShots: shots.value,
      cameraTimer: timer.value,
      cameraDelay: delay.value,
    );

    await DatabaseHelper.instance.updateProject(updated);

    AppSnackBar.success("Saved", "Pengaturan kamera disimpan!");
    Future.delayed(const Duration(milliseconds: 800), () {
      Get.offAllNamed('/home');
    });
  }
}
