import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../frame_editor/frame_editor_controller.dart';
import 'setting_camera_controller.dart';

class SettingCameraPage extends StatelessWidget {
  final int projectId;

  const SettingCameraPage({super.key, required this.projectId});

  Color get primaryColor => const Color(0xFF1D4ED8);

  @override
  Widget build(BuildContext context) {
    // ambil argumen dari route
    final args = Get.arguments as Map<String, dynamic>? ?? {};

    final int argProjectId = args['projectId'] ?? projectId;
    final int totalSlots = args['totalSlots'] ?? 0; // misal 2,4,6,8
    final int repeatPerPhoto =
        args['repeatPerPhoto'] ?? 1; // dari controller, default 2
    final String layout = args['layout'] ?? "2x1"; // "2x1", "2x2", dst

    // hitung default shots dari layout:
    //  - kalau kamu mau 100% dari string layout:
    //    "2x1" -> 1, "2x2" -> 2, "2x3" -> 3, "2x4" -> 4
    int defaultShots;
    try {
      final parts = layout.split("x");
      final rows = int.parse(parts[1]); // 1,2,3,4
      defaultShots = rows;
    } catch (_) {
      // fallback kalau parse gagal: pakai totalSlots / repeatPerPhoto
      if (totalSlots > 0 && repeatPerPhoto > 0) {
        defaultShots = (totalSlots / repeatPerPhoto).ceil();
      } else {
        defaultShots = 1;
      }
    }

    final controller = Get.put(SettingCameraController(argProjectId));

    // set nilai awal SHOTS dari layout (BUKAN dari DB)
    controller.setInitialShots(defaultShots);
    controller.repeatPerPhoto = repeatPerPhoto;

    print(
      "🔧 Layout: $layout, totalSlots: $totalSlots, repeatPerPhoto: $repeatPerPhoto",
    );
    print("➡️ Default shots: $defaultShots");

    // ... lanjut kode Scaffold mu seperti semula

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.6,
        centerTitle: true,
        title: const Text(
          "Pengaturan Kamera",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF111827),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card info singkat
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0ECFF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: Color(0xFF1D4ED8),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Atur jumlah foto, timer sebelum foto, dan jeda antar foto "
                        "untuk sesi photobooth.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1F2933),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ====== KARTU SLIDER ======
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _settingCard(
                        title: "Jumlah Shots",
                        subtitle:
                            "Berapa kali foto diambil dalam satu sesi.\n(Disesuaikan otomatis dari layout: $totalSlots slot / $repeatPerPhoto slot per foto = $defaultShots foto)",
                        icon: Icons.camera_alt_rounded,
                        child: Obx(
                          () => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "${controller.shots.value}x",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    "1 - 10",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                              Slider(
                                min: 1,
                                max: 10,
                                divisions: 9,
                                activeColor: primaryColor,
                                inactiveColor: primaryColor.withOpacity(0.2),
                                label: controller.shots.value.toString(),
                                value: controller.shots.value.toDouble(),
                                onChanged: (v) =>
                                    controller.shots.value = v.toInt(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      _settingCard(
                        title: "Timer",
                        subtitle: "Waktu hitung mundur sebelum foto pertama.",
                        icon: Icons.timer_rounded,
                        child: Obx(
                          () => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "${controller.timer.value} detik",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    "1 - 10 detik",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                              Slider(
                                min: 1,
                                max: 10,
                                divisions: 9,
                                activeColor: primaryColor,
                                inactiveColor: primaryColor.withOpacity(0.2),
                                label: controller.timer.value.toString(),
                                value: controller.timer.value.toDouble(),
                                onChanged: (v) =>
                                    controller.timer.value = v.toInt(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      _settingCard(
                        title: "Delay antar Foto",
                        subtitle: "Jeda waktu antara foto satu dan berikutnya.",
                        icon: Icons.hourglass_bottom_rounded,
                        child: Obx(
                          () => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    "${controller.delay.value} detik",
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: primaryColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  const Text(
                                    "1 - 10 detik",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                              Slider(
                                min: 1,
                                max: 10,
                                divisions: 9,
                                activeColor: primaryColor,
                                inactiveColor: primaryColor.withOpacity(0.2),
                                label: controller.delay.value.toString(),
                                value: controller.delay.value.toDouble(),
                                onChanged: (v) =>
                                    controller.delay.value = v.toInt(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // ====== BOTTOM BUTTONS ======
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: primaryColor.withOpacity(0.5)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        await controller.saveSettings();
                      },
                      child: const Text(
                        "Simpan",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==== CARD WIDGET UNTUK MASING-MASING SETTING ====
  Widget _settingCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EDFF),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(icon, size: 16, color: const Color(0xFF1D4ED8)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 8),
          child,
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
