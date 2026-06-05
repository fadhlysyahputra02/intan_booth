import 'package:get/get.dart';
import 'frame_editor_controller.dart';

class FrameEditorBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;

    if (args == null || args['projectId'] == null) {
      throw Exception("projectId tidak dikirim ke FrameEditor");
    }

    Get.put(FrameEditorController(args['projectId']));
  }
}
