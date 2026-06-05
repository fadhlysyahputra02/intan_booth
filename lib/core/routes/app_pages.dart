import 'package:get/get.dart';
import 'package:intanbooth/modules/frame_preview/frame_preview_page.dart';

import '../../modules/camera/camera_page.dart';
import '../../modules/camera/preview_foto_page.dart';
import '../../modules/frame_editor/frame_editor_binding.dart';
import '../../modules/frame_editor/frame_editor_page.dart';
import '../../modules/home/home_binding.dart';
import '../../modules/home/home_page.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.home;

  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => const HomePage(),
      binding: HomeBinding(),
    ),

    GetPage(
      name: AppRoutes.frameeditor,
      page: () => FrameEditorPage(),
      binding: FrameEditorBinding(),
    ),
    GetPage(name: AppRoutes.camera, page: () => CameraPage()),
    GetPage(name: AppRoutes.framepreview, page: () => FramePreviewPage()),
  ];
}
